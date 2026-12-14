using System.Text.Json;

namespace DrDoctorApi.Models;

public sealed class Operator
{
    public required string Id { get; set; }

    public required string Name { get; set; }

    public required string Appellation { get; set; }

    public short Rarity { get; set; }

    public required string Profession { get; set; }

    public required string SubProfessionId { get; set; }

    public required string Position { get; set; }

    public string[] Tags { get; set; } = [];

    public string? AvatarUrl { get; set; }

    public required JsonElement Data { get; set; }

    public required string Status { get; set; }

    public required string ContentHash { get; set; }

    public int SchemaVersion { get; set; }

    public string? SourceRevision { get; set; }

    public DateTimeOffset UpdatedAt { get; set; }

    public ICollection<PlanOperator> PlanOperators { get; } = new List<PlanOperator>();
}
