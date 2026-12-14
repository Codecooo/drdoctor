namespace DrDoctorApi.Models;

public sealed class PlanStar
{
    public Guid PlanId { get; set; }

    public Guid UserId { get; set; }

    public DateTimeOffset CreatedAt { get; set; }

    public Plan Plan { get; set; } = null!;

    public ApplicationUser User { get; set; } = null!;
}
