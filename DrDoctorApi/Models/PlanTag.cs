namespace DrDoctorApi.Models;

public sealed class PlanTag
{
    public Guid PlanId { get; set; }

    public Guid TagId { get; set; }

    public Plan Plan { get; set; } = null!;

    public Tag Tag { get; set; } = null!;
}
