namespace DrDoctorApi.Contracts.Plans;

public sealed record PlanListResponseDto(
    IReadOnlyList<PlanListItemDto> Items,
    int Page,
    int PageSize,
    int TotalCount,
    int TotalPages);
