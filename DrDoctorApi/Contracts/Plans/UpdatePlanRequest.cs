namespace DrDoctorApi.Contracts.Plans;

public sealed record UpdatePlanRequest
{
    public string? Title { get; init; }

    public string? Description { get; init; }

    public string? VideoUrl { get; init; }

    public PlanDocumentDto? Content { get; init; }
}
