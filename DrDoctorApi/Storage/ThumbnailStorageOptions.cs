namespace DrDoctorApi.Storage;

public sealed class ThumbnailStorageOptions
{
    public const string SectionName = "ThumbnailStorage";

    public string RootPath { get; set; } = string.Empty;
}
