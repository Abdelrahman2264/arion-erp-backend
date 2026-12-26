using Arion.Domain.Identity.Enums;
using Arion.SharedKernel.Entities;
using Arion.SharedKernel.Exceptions;

namespace Arion.Domain.Identity.Entities;

public sealed class UserAccount : AuditedEntity
{
    public string Username { get; private set; } = null!;
    public string Email { get; private set; } = null!;
    public string DisplayName { get; private set; } = null!;
    public AccountType AccountType { get; private set; }
    public long? EmployeeId { get; private set; }
    public long? CustomerContactId { get; private set; }
    public bool IsLocked { get; private set; }
    public DateTime? LockedUntil { get; private set; }
    public int FailedLoginCount { get; private set; }
    public DateTime? LastLoginAt { get; private set; }
    public bool MustChangePassword { get; private set; } = true;
    public bool IsActive { get; private set; } = true;
    public bool IsSimulated { get; private set; }

    private UserAccount() { }

    public static UserAccount CreateForEmployee(string username, string email, string displayName, long employeeId)
    {
        if (employeeId <= 0)
        {
            throw new InvariantViolationException("Employee user account requires a valid EmployeeId.");
        }

        return new UserAccount
        {
            Username = username.Trim(),
            Email = email.Trim(),
            DisplayName = displayName.Trim(),
            AccountType = AccountType.Employee,
            EmployeeId = employeeId,
            CustomerContactId = null
        };
    }

    public static UserAccount CreateForCustomer(string username, string email, string displayName, long customerContactId)
    {
        if (customerContactId <= 0)
        {
            throw new InvariantViolationException("Customer user account requires a valid CustomerContactId.");
        }

        return new UserAccount
        {
            Username = username.Trim(),
            Email = email.Trim(),
            DisplayName = displayName.Trim(),
            AccountType = AccountType.Customer,
            EmployeeId = null,
            CustomerContactId = customerContactId
        };
    }

    public static UserAccount CreateSystem(string email, string displayName)
    {
        var trimmedEmail = email.Trim();
        return new UserAccount
        {
            Username = trimmedEmail,
            Email = trimmedEmail,
            DisplayName = displayName.Trim(),
            AccountType = AccountType.System,
            EmployeeId = null,
            CustomerContactId = null
        };
    }

    public bool IsCurrentlyLocked(DateTime utcNow) =>
        IsLocked && (LockedUntil is null || LockedUntil > utcNow);

    public void RegisterFailedLogin(int maxAttempts, TimeSpan lockDuration, DateTime utcNow)
    {
        FailedLoginCount++;
        if (FailedLoginCount >= maxAttempts)
        {
            IsLocked = true;
            LockedUntil = utcNow.Add(lockDuration);
        }
    }

    public void RegisterSuccessfulLogin(DateTime utcNow)
    {
        FailedLoginCount = 0;
        IsLocked = false;
        LockedUntil = null;
        LastLoginAt = utcNow;
    }

    public void Unlock()
    {
        IsLocked = false;
        LockedUntil = null;
        FailedLoginCount = 0;
    }

    public void Activate() => IsActive = true;

    public void Deactivate() => IsActive = false;

    public void MarkPasswordChanged() => MustChangePassword = false;

    public void RequirePasswordChange() => MustChangePassword = true;

    public void UpdateProfile(string displayName) => DisplayName = displayName.Trim();
}
