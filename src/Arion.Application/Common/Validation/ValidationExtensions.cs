using Arion.SharedKernel.Results;
using FluentValidation.Results;

namespace Arion.Application.Common.Validation;

public static class ValidationExtensions
{
    public static ResultError ToError(this ValidationResult result)
    {
        var message = string.Join("; ", result.Errors.Select(e => e.ErrorMessage));
        return ResultError.Validation("validation.failed", message);
    }
}
