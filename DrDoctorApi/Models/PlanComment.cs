namespace DrDoctorApi.Models;

public sealed class PlanComment
{
    public Guid Id { get; set; }

    public Guid PlanId { get; set; }

    public Guid UserId { get; set; }

    public required string Content { get; set; }

    public DateTimeOffset CreatedAt { get; set; }

    public DateTimeOffset? UpdatedAt { get; set; }

    public DateTimeOffset? DeletedAt { get; set; }

    public Plan Plan { get; set; } = null!;

    public ApplicationUser User { get; set; } = null!;
}
