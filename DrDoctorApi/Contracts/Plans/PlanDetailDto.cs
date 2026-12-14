using DrDoctorApi.Models;

namespace DrDoctorApi.Contracts.Plans;

public sealed record PlanDetailDto(
    Guid Id,
    string StageId,
    Guid? ParentPlanId,
    string Title,
    string? Description,
    string? VideoUrl,
    PlanVisibility Visibility,
    PlanDocumentDto Content,
    int ContentVersion,
    DateTimeOffset CreatedAt,
    DateTimeOffset UpdatedAt,
    DateTimeOffset? PublishedAt);
