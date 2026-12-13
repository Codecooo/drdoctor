using System.Text.Json;

namespace DrDoctorApi.Models;

public sealed class Stage
{
    public required string StageId { get; set; }

    public string? Code { get; set; }

    public string? Name { get; set; }

    public string? Category { get; set; }

    public required string Status { get; set; }

    public required JsonDocument Data { get; set; }

    public required string ContentHash { get; set; }

    public int SchemaVersion { get; set; }

    public required string SourceRevision { get; set; }

    public DateTimeOffset UpdatedAt { get; set; }

    public ICollection<Plan> Plans { get; } = new List<Plan>();
}
