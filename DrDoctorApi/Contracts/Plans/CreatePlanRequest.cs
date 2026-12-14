namespace DrDoctorApi.Contracts.Plans;

public sealed record CreatePlanRequest
{
    public string? StageId { get; init; }

    public string? Title { get; init; }

    public string? Description { get; init; }

    public string? VideoUrl { get; init; }

    public PlanDocumentDto? Content { get; init; }

    public IReadOnlyList<Guid>? TagIds { get; init; }
}
