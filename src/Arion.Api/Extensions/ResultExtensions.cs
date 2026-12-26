using Arion.SharedKernel.Results;
using Microsoft.AspNetCore.Mvc;

namespace Arion.Api.Extensions;

public static class ResultExtensions
{
    public static IActionResult ToActionResult(this ControllerBase controller, Result result)
    {
        if (result.IsSuccess)
        {
            return controller.NoContent();
        }

        return controller.ToProblemDetails(result.Error!);
    }

    public static IActionResult ToActionResult<T>(
        this ControllerBase controller,
        Result<T> result,
        Func<T, IActionResult> onSuccess)
    {
        if (result.IsSuccess)
        {
            return onSuccess(result.Value);
        }

        return controller.ToProblemDetails(result.Error!);
    }

    private static ObjectResult ToProblemDetails(this ControllerBase controller, ResultError error)
    {
        var (statusCode, title) = error.Type switch
        {
            ErrorType.Validation => (StatusCodes.Status400BadRequest, "Validation failed."),
            ErrorType.Unauthorized => (StatusCodes.Status401Unauthorized, "Unauthorized."),
            ErrorType.Forbidden => (StatusCodes.Status403Forbidden, "Forbidden."),
            ErrorType.NotFound => (StatusCodes.Status404NotFound, "Resource not found."),
            ErrorType.Conflict => (StatusCodes.Status409Conflict, "Conflict."),
            _ => (StatusCodes.Status500InternalServerError, "Server error.")
        };

        var problem = new ProblemDetails
        {
            Status = statusCode,
            Title = title,
            Detail = error.Message,
            Instance = controller.HttpContext.Request.Path
        };
        problem.Extensions["errorCode"] = error.Code;

        return new ObjectResult(problem)
        {
            StatusCode = statusCode,
            ContentTypes = { "application/problem+json" }
        };
    }
}
