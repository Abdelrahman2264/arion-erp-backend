namespace Arion.SharedKernel.Pagination;

public sealed record PageRequest
{
    public const int MaxPageSize = 100;

    public int Page { get; init; } = 1;
    public int PageSize { get; init; } = 20;

    public int NormalizedPage => Page < 1 ? 1 : Page;
    public int NormalizedPageSize => Math.Clamp(PageSize, 1, MaxPageSize);
    public int Skip => (NormalizedPage - 1) * NormalizedPageSize;
}