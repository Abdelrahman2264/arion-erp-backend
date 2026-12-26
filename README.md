# Arion ERP Backend API

ASP.NET Core (.NET 10) layered backend API for the Arion ERP system, using SQL Server (database-first), EF Core, Dapper, FluentValidation, JWT authentication, and automatic permission synchronization.

For detailed endpoint documentation, request/response payloads, status codes, and error codes, see [docs/api-reference.md](docs/api-reference.md).

## Solution Structure

```text
Arion.Erp/
├── Arion.Erp.slnx
├── Directory.Build.props          # Shared build settings (net10.0, nullable, analyzers)
├── Directory.Packages.props       # Central NuGet package versions
├── global.json                    # Pinned .NET SDK version
├── database/                      # SQL Server source of truth (schema, seeds, views, SPs, triggers)
│   ├── 00_Deploy_All.sql
│   ├── build-db.ps1               # Drops, recreates, and deploys ArionDb (dev/test only)
│   └── ...
├── docs/
│   ├── api-reference.md           # Full API documentation
│   └── module-map.md              # Table-to-module mapping (244 tables across 14 modules)
├── src/
│   ├── Arion.SharedKernel         # Result, ResultError, base entities, Money, DateRange, pagination, abstractions
│   ├── Arion.Domain               # Entities, enums, invariants (no EF Core, no ASP.NET Core)
│   ├── Arion.Application          # Services, DTOs, validators, interfaces, security constants
│   ├── Arion.Infrastructure       # ArionDbContext, EF configs, interceptors, repositories, auth, seeders
│   └── Arion.Api                  # Controllers, middleware, JWT/permission auth, Swagger, Program.cs
└── tests/
    ├── Arion.UnitTests            # Domain/service unit tests (xUnit, Shouldly, NSubstitute)
    ├── Arion.IntegrationTests     # API & DB integration tests (WebApplicationFactory, xUnit)
    └── Arion.ArchitectureTests    # Layer, reference, entity, controller, and naming rules (NetArchTest)
```

### Layer Dependencies
Dependencies point **inward only**:
- `SharedKernel` → *(none)*
- `Domain` → `SharedKernel`
- `Application` → `Domain`, `SharedKernel`
- `Infrastructure` → `Application`, `Domain`, `SharedKernel`
- `Api` → `Application`, `Infrastructure`, `SharedKernel`

## Prerequisites

- [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0)
- SQL Server (local or reachable dev instance) + `sqlcmd` on `PATH`

## Setup

### 1. Build the Database (Dev / Test Only)

Run from the repository root. This **drops and recreates `ArionDb`** on the target server:

```powershell
powershell -ExecutionPolicy Bypass -File database\build-db.ps1 -Server "<SERVER_NAME>" -User "sa"
```

### 2. Configure Secrets (Required)

Secrets are **never** stored in `appsettings*.json`. Configure them using `dotnet user-secrets` from `src/Arion.Api`:

```powershell
cd src/Arion.Api

dotnet user-secrets init

dotnet user-secrets set "ConnectionStrings:ArionDb" "Server=<SERVER_NAME>;Database=ArionDb;User Id=sa;Password=<PASSWORD>;TrustServerCertificate=True"
dotnet user-secrets set "Jwt:Key" "<AT_LEAST_32_CHARACTER_SECRET_KEY>"

# Optional: Development bootstrap admin account (seeded automatically on startup in Development)
dotnet user-secrets set "Seed:AdminEmail" "admin@arion.local"
dotnet user-secrets set "Seed:AdminPassword" "<STRONG_DEV_PASSWORD>"
```

The API **fails fast** on startup if `ConnectionStrings:ArionDb` is missing or `Jwt:Key` is shorter than 32 characters.

### 3. Run the API

```powershell
dotnet run --project src/Arion.Api
```

In `Development`, the browser opens Swagger UI automatically:
- HTTPS: `https://localhost:7222/swagger`
- HTTP: `http://localhost:5196/swagger`

On startup in `Development`:
1. If `Seed:AdminEmail` and `Seed:AdminPassword` are set, `DevelopmentSeeder` ensures the `SUPER_ADMIN` role and bootstrap admin user exist (idempotent).
2. `PermissionSyncHostedService` scans all `[HasPermission]` attributes on controllers, inserts any missing permissions into `dbo.Permission`, and grants every active permission to `SUPER_ADMIN` (insert-only, locked via `sp_getapplock`).

### 4. Run Tests

Unit, architecture, and non-DB integration tests:

```powershell
dotnet test
```

To also run the database-backed integration tests (`ModelMappingTests`, `AuthFlowTests`, `PermissionSyncTests`):

```powershell
$env:ARION_TEST_CONNECTION = "Server=<SERVER_NAME>;Database=ArionDb;User Id=sa;Password=<PASSWORD>;TrustServerCertificate=True"
dotnet test
```

When `ARION_TEST_CONNECTION` is not set, DB-backed tests return early and pass silently.

## Configuration Sections

| Section | Keys & Defaults | Notes |
|---|---|---|
| `ConnectionStrings` | `ArionDb` | Required (use `user-secrets` or env var) |
| `Jwt` | `Issuer` (`Arion.Api`), `Audience` (`Arion.Clients`), `Key` (secret, >= 32 chars), `AccessTokenMinutes` (`15`) | `Key` via `user-secrets` or env var |
| `Auth` | `MaxFailedLogins` (`5`), `LockMinutes` (`15`), `SessionHours` (`12`), `InactivityMinutes` (`60`), `RefreshTokenDays` (`7`) | Optional; defaults apply if omitted |
| `PermissionSync` | `Enabled` (`true`), `AdminRoleCode` (`SUPER_ADMIN`), `FailOnError` (`true`) | Syncs `[HasPermission]` metadata at startup |
| `Cors` | `AllowedOrigins` (`[]`) | Allowed origins for policy `Web` |
| `Seed` | `AdminEmail`, `AdminPassword` | Optional; Development only |

## Module Status

See [docs/module-map.md](docs/module-map.md) for the full list of 244 tables across 14 modules:
- **Identity**: Entities, EF configs, auth flow, permission service, automatic permission sync, tests
- **MasterData**: 22 Domain entities, 7 enums, 22 EF configs, `DbSet`s, unit & mapping tests
- Remaining modules will be added one by one as needed.
