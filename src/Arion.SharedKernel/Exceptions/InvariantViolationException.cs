namespace Arion.SharedKernel.Exceptions;

/// <summary>For real bugs only (broken invariants). Never use for business failures; use Result instead.</summary>
public sealed class InvariantViolationException(string message) : Exception(message);