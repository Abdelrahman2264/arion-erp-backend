using Microsoft.AspNetCore.Mvc;

namespace Arion.Api.Middleware;

public sealed partial class ExceptionHandlingMiddleware(RequestDelegate next, ILogger<ExceptionHandlingMiddleware> logger)
{
    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await next(context);
        }
        catch (Exception ex)
        {
            var correlationId = context.Items.TryGetValue(CorrelationIdMiddleware.HeaderName, out var value)
                ? value?.ToString()
                : context.TraceIdentifier;

            LogUnhandledException(logger, ex, context.Request.Method, context.Request.Path, correlationId);

            // TODO: write ErrorLogEntry once Platform.Audit exists.

            if (context.Response.HasStarted)
            {
                throw;
            }

            context.Response.Clear();
            context.Response.StatusCode = StatusCodes.Status500InternalServerError;

            var problem = new ProblemDetails
            {
                Status = StatusCodes.Status500InternalServerError,
                Title = "An unexpected error occurred.",
                Instance = context.Request.Path
            };
            problem.Extensions["errorCode"] = "server.unexpected";

            await context.Response.WriteAsJsonAsync(problem, options: null, contentType: "application/problem+json");
        }
    }

    [LoggerMessage(
        Level = LogLevel.Error,
        Message = "Unhandled exception for request {Method} {Path}. CorrelationId: {CorrelationId}")]
    private static partial void LogUnhandledException(
        ILogger logger,
        Exception ex,
        string method,
        PathString path,
        string? correlationId);
}
