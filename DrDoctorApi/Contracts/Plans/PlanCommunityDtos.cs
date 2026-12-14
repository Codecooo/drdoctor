namespace DrDoctorApi.Contracts.Plans;

public sealed record PlanAuthorDto(
    Guid Id,
    string? UserName);

public sealed record PlanOperatorSummaryDto(
    string OperatorId,
    string Name,
    short Rarity,
    string? AvatarUrl);

public sealed record PlanTagSummaryDto(
    Guid Id,
    string Name,
    string Slug);

public sealed record PlanStarStatusDto(
    bool IsStarred,
    int StarCount);

public sealed record PlanCommentAuthorDto(
    Guid Id,
    string? UserName);

public sealed record PlanCommentDto(
    Guid Id,
    Guid PlanId,
    PlanCommentAuthorDto Author,
    string Content,
    DateTimeOffset CreatedAt,
    DateTimeOffset? UpdatedAt);

public sealed record CreatePlanCommentRequest
{
    public string? Content { get; init; }
}

public sealed record UpdatePlanCommentRequest
{
    public string? Content { get; init; }
}

public sealed record PlanThumbnailDto(
    Guid PlanId,
    string ThumbnailUrl,
    string ContentType,
    DateTimeOffset UpdatedAt);
