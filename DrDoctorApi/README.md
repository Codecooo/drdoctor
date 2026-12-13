# DrDoctor API

The API uses .NET 11, PostgreSQL, Entity Framework Core, and ASP.NET Core Identity. It authenticates the Flutter client with Identity bearer tokens.

## Prerequisites

- .NET 11 SDK
- PostgreSQL

## Configure PostgreSQL

Set the connection string through configuration or an environment variable. Do not commit credentials.

```sh
export ConnectionStrings__DefaultConnection='Host=localhost;Database=drdoctor;Username=<user>;Password=<password>'
```

The API fails at startup with a clear configuration error if this connection string is missing.

## Restore, migrate, and run

Run these commands from this directory:

```sh
dotnet restore
dotnet tool restore
dotnet dotnet-ef database update --project DrDoctorApi.csproj
dotnet run --project DrDoctorApi.csproj
```

Generate a migration after changing the EF model with:

```sh
dotnet dotnet-ef migrations add <MigrationName> --project DrDoctorApi.csproj
```

The database connection string must be set for EF commands that build the API host. `database update` also requires a reachable PostgreSQL database.

## Identity bearer flow

Identity endpoints are mapped under `/api/auth`. Register with `POST /api/auth/register`, then authenticate with `POST /api/auth/login?useCookies=false`. Use the returned bearer access token in the `Authorization: Bearer <token>` header. Identity's built-in bearer token endpoint also provides `/api/auth/refresh`.

Access tokens expire after one hour and refresh tokens after 14 days. These are framework-protected tokens, not JWTs; clients should store them using platform-secure storage and send only the access token as a bearer credential.

## Tests

Run the model and persistence-configuration tests with:

```sh
dotnet test ../DrDoctorApi.Tests/DrDoctorApi.Tests.csproj
```
