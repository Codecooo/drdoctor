using Microsoft.Extensions.Options;

namespace DrDoctorApi.Storage;

public sealed class LocalPlanThumbnailStorage : IPlanThumbnailStorage
{
    private readonly string _rootPath;

    public LocalPlanThumbnailStorage(
        IOptions<ThumbnailStorageOptions> options,
        IHostEnvironment environment)
    {
        var configuredRoot = options.Value.RootPath;
        _rootPath = string.IsNullOrWhiteSpace(configuredRoot)
            ? Path.GetFullPath(Path.Combine(environment.ContentRootPath, "App_Data", "thumbnails"))
            : Path.GetFullPath(configuredRoot);
    }

    public async Task<string> SaveAsync(
        Stream content,
        string contentType,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(content);

        Directory.CreateDirectory(_rootPath);

        var extension = contentType switch
        {
            "image/jpeg" => ".jpg",
            "image/png" => ".png",
            "image/webp" => ".webp",
            _ => throw new ArgumentException($"Unsupported thumbnail content type '{contentType}'.", nameof(contentType))
        };

        var key = $"{Guid.NewGuid():N}{extension}";
        var targetPath = ResolveKeyPath(key);
        var tempPath = ResolveKeyPath($"{Guid.NewGuid():N}.tmp");

        try
        {
            await using (var fileStream = new FileStream(
                tempPath,
                FileMode.CreateNew,
                FileAccess.Write,
                FileShare.None,
                bufferSize: 81920,
                useAsync: true))
            {
                await content.CopyToAsync(fileStream, cancellationToken);
                await fileStream.FlushAsync(cancellationToken);
            }

            File.Move(tempPath, targetPath, overwrite: false);
            return key;
        }
        catch
        {
            TryDeleteFile(tempPath);
            throw;
        }
    }

    public Task<Stream?> OpenReadAsync(
        string key,
        CancellationToken cancellationToken = default)
    {
        cancellationToken.ThrowIfCancellationRequested();

        if (!TryResolveKeyPath(key, out var filePath) || !File.Exists(filePath))
        {
            return Task.FromResult<Stream?>(null);
        }

        Stream stream = new FileStream(
            filePath,
            FileMode.Open,
            FileAccess.Read,
            FileShare.Read,
            bufferSize: 81920,
            useAsync: true);
        return Task.FromResult<Stream?>(stream);
    }

    public Task DeleteAsync(
        string key,
        CancellationToken cancellationToken = default)
    {
        cancellationToken.ThrowIfCancellationRequested();

        var filePath = ResolveKeyPath(key);
        if (File.Exists(filePath))
        {
            File.Delete(filePath);
        }

        return Task.CompletedTask;
    }

    private bool TryResolveKeyPath(string key, out string fullPath)
    {
        fullPath = string.Empty;
        if (string.IsNullOrWhiteSpace(key) ||
            key.Contains('/') ||
            key.Contains('\\') ||
            key.Contains("..", StringComparison.Ordinal) ||
            Path.IsPathRooted(key))
        {
            return false;
        }

        var candidate = Path.GetFullPath(Path.Combine(_rootPath, key));
        var rootPrefix = Path.EndsInDirectorySeparator(_rootPath)
            ? _rootPath
            : _rootPath + Path.DirectorySeparatorChar;
        var comparison = OperatingSystem.IsWindows()
            ? StringComparison.OrdinalIgnoreCase
            : StringComparison.Ordinal;

        if (!candidate.StartsWith(rootPrefix, comparison))
        {
            return false;
        }

        fullPath = candidate;
        return true;
    }

    private string ResolveKeyPath(string key)
    {
        if (!TryResolveKeyPath(key, out var fullPath))
        {
            throw new InvalidOperationException("Invalid thumbnail storage key.");
        }

        return fullPath;
    }

    private static void TryDeleteFile(string path)
    {
        try
        {
            if (File.Exists(path))
            {
                File.Delete(path);
            }
        }
        catch
        {
            // Best-effort cleanup of incomplete temporary upload file.
        }
    }
}
