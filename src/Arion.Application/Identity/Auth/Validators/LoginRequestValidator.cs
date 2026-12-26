using Arion.Application.Identity.Auth.Requests;
using Arion.Domain.Identity.Enums;
using FluentValidation;

namespace Arion.Application.Identity.Auth.Validators;

public sealed class LoginRequestValidator : AbstractValidator<LoginRequest>
{
    public LoginRequestValidator()
    {
        RuleFor(x => x.Email)
            .NotEmpty()
            .MaximumLength(256)
            .EmailAddress();

        RuleFor(x => x.Password)
            .NotEmpty()
            .MaximumLength(200);

        RuleFor(x => x.Platform)
            .NotEmpty()
            .Must(p => Enum.TryParse<SessionPlatform>(p, ignoreCase: true, out _))
            .WithMessage("Platform must be one of: Web, Mobile, Desktop, Portal.");
    }
}
