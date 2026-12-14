namespace DrDoctorApi.Contracts.Plans;

public sealed record PlanDocumentValidationError(string Field, string Message);
