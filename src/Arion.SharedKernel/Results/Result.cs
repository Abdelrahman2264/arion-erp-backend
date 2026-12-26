using System.Diagnostics.CodeAnalysis;

namespace Arion.SharedKernel.Results;

public class Result
{
    protected Result(bool isSuccess, ResultError? error)
    {
        if (isSuccess && error is not null)
            throw new InvalidOperationException(
                "A successful result cannot have an error.");

        if (!isSuccess && error is null)
            throw new InvalidOperationException(
                "A failed result must have an error.");

        IsSuccess = isSuccess;
        Error = error;
    }

    public bool IsSuccess { get; }

    public bool IsFailure => !IsSuccess;

    public ResultError? Error { get; }

    public static Result Success() => new(true, null);

    public static Result Failure(ResultError error)
        => new(false, error);
}

[SuppressMessage(
    "Design",
    "CA1000:Do not declare static members on generic types",
    Justification = "Static factory methods are intentional in the Result pattern.")]
public class Result<T> : Result
{
    private readonly T? _value;

    private Result(T value)
        : base(true, null) => _value = value;

    private Result(ResultError error)
        : base(false, error) { }

    public T Value => IsSuccess
        ? _value!
        : throw new InvalidOperationException(
            "Cannot read Value of a failed result.");

    public static Result<T> Success(T value)
        => new(value);

    public static new Result<T> Failure(ResultError error)
        => new(error);
}