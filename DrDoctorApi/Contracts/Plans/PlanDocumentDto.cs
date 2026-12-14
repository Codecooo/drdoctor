using System.Text.Json.Serialization;

namespace DrDoctorApi.Contracts.Plans;

public sealed record PlanDocumentDto
{
    [JsonPropertyName("version")]
    public int? Version { get; init; }

    [JsonPropertyName("placements")]
    public IReadOnlyList<PlanPlacementDto?>? Placements { get; init; }

    [JsonPropertyName("notes")]
    public string? Notes { get; init; }
}

public sealed record PlanPlacementDto
{
    [JsonPropertyName("id")]
    public string? Id { get; init; }

    [JsonPropertyName("operatorId")]
    public string? OperatorId { get; init; }

    [JsonPropertyName("position")]
    public PlanPositionDto? Position { get; init; }

    [JsonPropertyName("direction")]
    public CardinalDirection? Direction { get; init; }

    [JsonPropertyName("deploymentOrder")]
    public int? DeploymentOrder { get; init; }

    [JsonPropertyName("recommendation")]
    public OperatorRecommendationDto? Recommendation { get; init; }

    [JsonPropertyName("notes")]
    public string? Notes { get; init; }
}

public sealed record PlanPositionDto
{
    [JsonPropertyName("x")]
    public int? X { get; init; }

    [JsonPropertyName("y")]
    public int? Y { get; init; }
}

public sealed record OperatorRecommendationDto
{
    [JsonPropertyName("promotion")]
    public OperatorPromotion? Promotion { get; init; }

    [JsonPropertyName("level")]
    public int? Level { get; init; }

    [JsonPropertyName("skillIndex")]
    public int? SkillIndex { get; init; }

    [JsonPropertyName("skillLevel")]
    public int? SkillLevel { get; init; }

    [JsonPropertyName("mastery")]
    public int? Mastery { get; init; }
}

public enum CardinalDirection
{
    Up,
    Right,
    Down,
    Left
}

public enum OperatorPromotion
{
    E0,
    E1,
    E2
}
