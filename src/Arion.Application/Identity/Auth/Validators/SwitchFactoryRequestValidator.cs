using Arion.Application.Identity.Auth.Requests;
using FluentValidation;

namespace Arion.Application.Identity.Auth.Validators;

public sealed class SwitchFactoryRequestValidator : AbstractValidator<SwitchFactoryRequest>
{
    public SwitchFactoryRequestValidator()
    {
        RuleFor(x => x.FactoryId)
            .GreaterThan(0);
    }
}
