using System.Text.Json;

namespace DrDoctorApi.Models;

public sealed class Plan
{
    public Guid Id { get; set; }

    public Guid UserId { get; set; }

    public required string StageId { get; set; }

    public Guid? ParentPlanId { get; set; }

    public required string Title { get; set; }

    public string? Description { get; set; }

    public PlanVisibility Visibility { get; set; } = PlanVisibility.Private;

    public required JsonDocument Content { get; set; }

    public int ContentVersion { get; set; } = 1;

    public DateTimeOffset CreatedAt { get; set; }

    public DateTimeOffset UpdatedAt { get; set; }

    public DateTimeOffset? PublishedAt { get; set; }

    public ApplicationUser User { get; set; } = null!;

    public Stage Stage { get; set; } = null!;

    public Plan? ParentPlan { get; set; }

    public ICollection<Plan> Forks { get; } = new List<Plan>();
}
