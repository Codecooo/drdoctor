namespace DrDoctorApi.Contracts.Stages;

public sealed record StageListItemDto(
    string StageId,
    string? Code,
    string? Name,
    string? Category,
    string Status,
    int SchemaVersion,
    string SourceRevision,
    DateTimeOffset UpdatedAt);
