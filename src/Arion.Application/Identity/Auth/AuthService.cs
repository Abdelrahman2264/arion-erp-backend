using Arion.Application.Common.Interfaces;
using Arion.Application.Common.Security;
using Arion.Application.Common.Validation;
using Arion.Application.Identity.Auth.Requests;
using Arion.Application.Identity.Auth.Responses;
using Arion.Application.Identity.Users;
using Arion.Domain.Identity.Entities;
using Arion.Domain.Identity.Enums;
using Arion.SharedKernel.Abstractions;
using Arion.SharedKernel.Results;
using FluentValidation;

namespace Arion.Application.Identity.Auth;

public sealed class AuthService(
    IUserRepository users,
    ICredentialRepository credentials,
    ISessionRepository sessions,
    IRefreshTokenRepository refreshTokens,
    IAccessResolver accessResolver,
    IPasswordHasher passwordHasher,
    ITokenService tokenService,
    IPermissionService permissionService,
    IUnitOfWork unitOfWork,
    IClock clock,
    ICurrentUser currentUser,
    AuthSettings settings,
    IValidator<LoginRequest> loginValidator,
    IValidator<RefreshRequest> refreshValidator,
    IValidator<SwitchFactoryRequest> switchFactoryValidator) : IAuthService
{
    private const long BuiltInSystemUserId = 1;

    // Dummy BCrypt hash (cost 12) for timing equalization when an account is missing or ineligible.
    private const string DummyHash = "$2a$12$CwTycUXWue0Thq9StjUM0uJ8pV0g9S7G5r5H5J5K5L5M5N5O5P5Q2";

    public async Task<Result<AuthTokensResponse>> LoginAsync(
        LoginRequest request,
        string? deviceInfo,
        CancellationToken ct = default)
    {
        var validation = await loginValidator.ValidateAsync(request, ct);
        if (!validation.IsValid)
        {
            return Result<AuthTokensResponse>.Failure(validation.ToError());
        }

        var platform = Enum.Parse<SessionPlatform>(request.Platform, ignoreCase: true);
        var now = clock.UtcNow;
        var email = request.Email.Trim();

        var user = await users.GetByEmailAsync(email, ct);
        if (user is null || user.IsDeleted || !user.IsActive || user.Id == BuiltInSystemUserId)
        {
            passwordHasher.Verify(DummyHash, request.Password);
            // TODO: audit login failure (unknown/inactive/system account)
            return Result<AuthTokensResponse>.Failure(
                ResultError.Unauthorized("identity.invalid_credentials", "Invalid email or password."));
        }

        if (user.IsCurrentlyLocked(now))
        {
            // TODO: audit login attempt on locked account
            return Result<AuthTokensResponse>.Failure(
                ResultError.Unauthorized("identity.account_locked", "Account is temporarily locked."));
        }

        var credential = await credentials.GetCurrentAsync(user.Id, ct);
        if (credential is null)
        {
            passwordHasher.Verify(DummyHash, request.Password);
            // TODO: audit login failure (no current credential)
            return Result<AuthTokensResponse>.Failure(
                ResultError.Unauthorized("identity.invalid_credentials", "Invalid email or password."));
        }

        if (credential.IsExpired(now))
        {
            // TODO: audit login failure (expired credential)
            return Result<AuthTokensResponse>.Failure(
                ResultError.Unauthorized("identity.password_expired", "Password has expired."));
        }

        if (!passwordHasher.Verify(credential.PasswordHash, request.Password))
        {
            user.RegisterFailedLogin(settings.MaxFailedLogins, TimeSpan.FromMinutes(settings.LockMinutes), now);
            await unitOfWork.SaveChangesAsync(ct);
            // TODO: audit login failure / lockout if user.IsLocked
            return Result<AuthTokensResponse>.Failure(
                ResultError.Unauthorized("identity.invalid_credentials", "Invalid email or password."));
        }

        var accessResult = await accessResolver.ResolveAsync(user.Id, null, platform, ct);
        if (accessResult.IsFailure)
        {
            return Result<AuthTokensResponse>.Failure(accessResult.Error!);
        }

        var resolved = accessResult.Value;
        var sessionExpiresAt = now.AddHours(settings.SessionHours);
        var refreshExpiresAt = now.AddDays(settings.RefreshTokenDays);
        var generatedRefresh = tokenService.CreateRefreshToken();

        await unitOfWork.BeginTransactionAsync(ct);
        try
        {
            var session = Session.Start(user.Id, platform, deviceInfo, currentUser.IpAddress, now, sessionExpiresAt);
            sessions.Add(session);
            await unitOfWork.SaveChangesAsync(ct);

            var refreshToken = RefreshToken.Issue(session.Id, generatedRefresh.TokenHash, now, refreshExpiresAt);
            refreshTokens.Add(refreshToken);
            user.RegisterSuccessfulLogin(now);
            await unitOfWork.SaveChangesAsync(ct);

            await unitOfWork.CommitTransactionAsync(ct);

            var accessToken = tokenService.CreateAccessToken(
                new AccessTokenData(user.Id, session.Id, resolved.FactoryId, platform.ToString()));

            // TODO: audit successful login
            return Result<AuthTokensResponse>.Success(new AuthTokensResponse(
                accessToken.Token,
                accessToken.ExpiresAt,
                generatedRefresh.RawToken,
                refreshExpiresAt,
                resolved.FactoryId,
                user.MustChangePassword));
        }
        catch
        {
            await unitOfWork.RollbackTransactionAsync(ct);
            throw;
        }
    }

    public async Task<Result<AuthTokensResponse>> RefreshAsync(RefreshRequest request, CancellationToken ct = default)
    {
        var validation = await refreshValidator.ValidateAsync(request, ct);
        if (!validation.IsValid)
        {
            return Result<AuthTokensResponse>.Failure(validation.ToError());
        }

        var now = clock.UtcNow;
        var hash = tokenService.HashToken(request.RefreshToken);
        var existingToken = await refreshTokens.GetByHashAsync(hash, ct);

        if (existingToken is null)
        {
            return Result<AuthTokensResponse>.Failure(
                ResultError.Unauthorized("identity.invalid_refresh_token", "Invalid refresh token."));
        }

        var session = await sessions.GetByIdAsync(existingToken.SessionId, ct);

        if (existingToken.UsedAt is not null)
        {
            session?.Revoke(SessionRevokeReasons.TokenReuse, now);
            await refreshTokens.RevokeAllForSessionAsync(existingToken.SessionId, now, ct);
            await unitOfWork.SaveChangesAsync(ct);
            // TODO: audit refresh token reuse and session revocation
            return Result<AuthTokensResponse>.Failure(
                ResultError.Unauthorized("identity.token_reuse", "Refresh token has already been used."));
        }

        var inactivityTimeout = TimeSpan.FromMinutes(settings.InactivityMinutes);
        if (existingToken.RevokedAt is not null
            || existingToken.ExpiresAt <= now
            || session is null
            || !session.IsActive(now, inactivityTimeout))
        {
            return Result<AuthTokensResponse>.Failure(
                ResultError.Unauthorized("identity.invalid_refresh_token", "Invalid refresh token."));
        }

        var user = await users.GetByIdAsync(session.UserAccountId, ct);
        if (user is null || user.IsDeleted || !user.IsActive || user.IsCurrentlyLocked(now))
        {
            return Result<AuthTokensResponse>.Failure(
                ResultError.Unauthorized("identity.invalid_refresh_token", "Invalid refresh token."));
        }

        var accessResult = await accessResolver.ResolveAsync(user.Id, request.FactoryId, session.Platform, ct);
        if (accessResult.IsFailure)
        {
            return Result<AuthTokensResponse>.Failure(accessResult.Error!);
        }

        var resolved = accessResult.Value;
        var refreshExpiresAt = now.AddDays(settings.RefreshTokenDays);
        var generatedRefresh = tokenService.CreateRefreshToken();

        await unitOfWork.BeginTransactionAsync(ct);
        try
        {
            var newToken = RefreshToken.Issue(session.Id, generatedRefresh.TokenHash, now, refreshExpiresAt);
            refreshTokens.Add(newToken);
            await unitOfWork.SaveChangesAsync(ct);

            existingToken.MarkUsed(now, newToken.Id);
            session.Touch(now);
            await unitOfWork.SaveChangesAsync(ct);

            await unitOfWork.CommitTransactionAsync(ct);

            var accessToken = tokenService.CreateAccessToken(
                new AccessTokenData(user.Id, session.Id, resolved.FactoryId, session.Platform.ToString()));

            return Result<AuthTokensResponse>.Success(new AuthTokensResponse(
                accessToken.Token,
                accessToken.ExpiresAt,
                generatedRefresh.RawToken,
                refreshExpiresAt,
                resolved.FactoryId,
                user.MustChangePassword));
        }
        catch
        {
            await unitOfWork.RollbackTransactionAsync(ct);
            throw;
        }
    }

    public async Task<Result> LogoutAsync(CancellationToken ct = default)
    {
        if (!currentUser.IsAuthenticated || currentUser.SessionId is null)
        {
            return Result.Failure(ResultError.Unauthorized("identity.unauthorized", "User is not authenticated."));
        }

        var now = clock.UtcNow;
        var session = await sessions.GetByIdAsync(currentUser.SessionId.Value, ct);
        if (session is not null)
        {
            session.Revoke(SessionRevokeReasons.Logout, now, currentUser.UserId);
            await refreshTokens.RevokeAllForSessionAsync(session.Id, now, ct);
            await unitOfWork.SaveChangesAsync(ct);
        }

        // TODO: audit logout
        return Result.Success();
    }

    public async Task<Result<AuthTokensResponse>> SwitchFactoryAsync(
        SwitchFactoryRequest request,
        CancellationToken ct = default)
    {
        var validation = await switchFactoryValidator.ValidateAsync(request, ct);
        if (!validation.IsValid)
        {
            return Result<AuthTokensResponse>.Failure(validation.ToError());
        }

        if (!currentUser.IsAuthenticated || currentUser.SessionId is null || string.IsNullOrWhiteSpace(currentUser.Platform))
        {
            return Result<AuthTokensResponse>.Failure(
                ResultError.Unauthorized("identity.unauthorized", "User is not authenticated."));
        }

        if (!Enum.TryParse<SessionPlatform>(currentUser.Platform, ignoreCase: true, out var platform))
        {
            return Result<AuthTokensResponse>.Failure(
                ResultError.Forbidden("identity.platform_not_allowed", "Platform is not allowed."));
        }

        var user = await users.GetByIdAsync(currentUser.UserId, ct);
        if (user is null || user.IsDeleted || !user.IsActive)
        {
            return Result<AuthTokensResponse>.Failure(
                ResultError.Unauthorized("identity.unauthorized", "User is not authenticated."));
        }

        var accessResult = await accessResolver.ResolveAsync(user.Id, request.FactoryId, platform, ct);
        if (accessResult.IsFailure)
        {
            return Result<AuthTokensResponse>.Failure(accessResult.Error!);
        }

        var resolved = accessResult.Value;
        var accessToken = tokenService.CreateAccessToken(
            new AccessTokenData(user.Id, currentUser.SessionId.Value, resolved.FactoryId, platform.ToString()));

        return Result<AuthTokensResponse>.Success(new AuthTokensResponse(
            accessToken.Token,
            accessToken.ExpiresAt,
            null,
            null,
            resolved.FactoryId,
            user.MustChangePassword));
    }

    public async Task<Result<MeResponse>> GetMeAsync(CancellationToken ct = default)
    {
        if (!currentUser.IsAuthenticated || currentUser.SessionId is null)
        {
            return Result<MeResponse>.Failure(
                ResultError.Unauthorized("identity.unauthorized", "User is not authenticated."));
        }

        var user = await users.GetByIdAsync(currentUser.UserId, ct);
        if (user is null || user.IsDeleted || !user.IsActive)
        {
            return Result<MeResponse>.Failure(
                ResultError.Unauthorized("identity.unauthorized", "User is not authenticated."));
        }

        var platform = currentUser.Platform ?? string.Empty;
        var codes = await permissionService.GetPermissionCodesAsync(user.Id, currentUser.FactoryId, platform, ct);
        var sorted = codes.OrderBy(c => c, StringComparer.Ordinal).ToList();

        return Result<MeResponse>.Success(new MeResponse(
            user.Id,
            user.DisplayName,
            user.Email,
            currentUser.SessionId.Value,
            currentUser.FactoryId,
            platform,
            sorted));
    }
}
