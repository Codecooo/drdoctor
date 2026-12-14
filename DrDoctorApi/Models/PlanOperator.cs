namespace DrDoctorApi.Models;

public sealed class PlanOperator
{
    public Guid PlanId { get; set; }

    public required string OperatorId { get; set; }

    public int FirstDeploymentOrder { get; set; }

    public Plan Plan { get; set; } = null!;

    public Operator Operator { get; set; } = null!;
}
