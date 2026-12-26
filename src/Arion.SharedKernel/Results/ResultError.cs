namespace Arion.SharedKernel.Results;

public sealed record ResultError(string Code, string Message, ErrorType Type)
{
    public static ResultError Validation(string code, string message) => new(code, message, ErrorType.Validation);
    public static ResultError NotFound(string code, string message) => new(code, message, ErrorType.NotFound);
    public static ResultError Conflict(string code, string message) => new(code, message, ErrorType.Conflict);
    public static ResultError Forbidden(string code, string message) => new(code, message, ErrorType.Forbidden);
    public static ResultError Unauthorized(string code, string message) => new(code, message, ErrorType.Unauthorized);
    public static ResultError Failure(string code, string message) => new(code, message, ErrorType.Failure);
}