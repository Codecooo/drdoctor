namespace DrDoctorApi.Storage;

public interface IPlanThumbnailStorage
{
    Task<string> SaveAsync(
        Stream content,
        string contentType,
        CancellationToken cancellationToken = default);

    Task<Stream?> OpenReadAsync(
        string key,
        CancellationToken cancellationToken = default);

    Task DeleteAsync(
        string key,
        CancellationToken cancellationToken = default);
}
