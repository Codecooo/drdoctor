namespace DrDoctorApi.Contracts.Stages;

public sealed record PaginatedResponseDto<T>(
    IReadOnlyList<T> Items,
    int Page,
    int PageSize,
    int TotalCount,
    int TotalPages);
