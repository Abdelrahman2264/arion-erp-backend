using Arion.Application.Identity.Auth.Requests;
using FluentValidation;

namespace Arion.Application.Identity.Auth.Validators;

public sealed class RefreshRequestValidator : AbstractValidator<RefreshRequest>
{
    public RefreshRequestValidator()
    {
        RuleFor(x => x.RefreshToken)
            .NotEmpty();

        RuleFor(x => x.FactoryId)
            .GreaterThan(0)
            .When(x => x.FactoryId.HasValue);
    }
}
