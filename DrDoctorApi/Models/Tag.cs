namespace DrDoctorApi.Models;

public sealed class Tag
{
    public Guid Id { get; set; }

    public required string Name { get; set; }

    public required string Slug { get; set; }

    public string? Description { get; set; }

    public bool IsActive { get; set; } = true;

    public int DisplayOrder { get; set; }

    public ICollection<PlanTag> PlanTags { get; } = new List<PlanTag>();
}
