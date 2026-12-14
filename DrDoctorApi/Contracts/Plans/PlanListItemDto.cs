using DrDoctorApi.Models;

namespace DrDoctorApi.Contracts.Plans;

public sealed record PlanListItemDto(
    Guid Id,
    string StageId,
    string Title,
    string? Description,
    string? VideoUrl,
    PlanVisibility Visibility,
    int ContentVersion,
    DateTimeOffset CreatedAt,
    DateTimeOffset UpdatedAt,
    DateTimeOffset? PublishedAt);
