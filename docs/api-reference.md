# Arion ERP API Reference

Base URLs (Development):
- HTTPS: `https://localhost:7222`
- HTTP: `http://localhost:5196`
- Swagger UI: `/swagger`

API versioning uses the URL segment (`/api/v1/...`).

---

## Global Conventions

### Authentication
Protected endpoints require a JWT Bearer token in the `Authorization` header:

```http
Authorization: Bearer <accessToken>
```

JWT claims:
| Claim | Name | Description |
|---|---|---|
| User ID | `uid` | Authenticated `UserAccount.Id` |
| Session ID | `sid` | Active `Session.Id` |
| Factory ID | `fid` | Active factory ID (present when resolved to a factory) |
| Platform | `plat` | Session platform (`Web`, `Mobile`, `Desktop`, `Portal`) |

Permissions are **not** embedded in the JWT. They are resolved server-side and cached per `(userId, factoryId, platform)` for 5 minutes.

### Correlation ID
Every request accepts an optional `X-Correlation-Id` header. If omitted, the API generates one and echoes `X-Correlation-Id` on the response.

### Rate Limiting
Anonymous auth endpoints (`login`, `refresh`) enforce the `auth` fixed-window policy:
- **10 requests per minute per remote IP**
- Returns `429 Too Many Requests` when exceeded.

### Error Format (RFC 7807 `ProblemDetails`)
All expected failures and unhandled errors return `application/problem+json` with an `errorCode` extension:

```json
{
  "title": "Unauthorized.",
  "status": 401,
  "detail": "Invalid email or password.",
  "instance": "/api/v1/identity/auth/login",
  "errorCode": "identity.invalid_credentials"
}
```

| `ErrorType` | HTTP Status |
|---|---|
| `Validation` | `400 Bad Request` |
| `Unauthorized` | `401 Unauthorized` |
| `Forbidden` | `403 Forbidden` |
| `NotFound` | `404 Not Found` |
| `Conflict` | `409 Conflict` |
| `Failure` | `500 Internal Server Error` |

Unhandled exceptions return `500` with `errorCode: "server.unexpected"` and no stack trace or internal details.

---

## Endpoints

### System

#### `GET /health`
Basic liveness check.

- **Auth:** Anonymous
- **Rate Limit:** None
- **Response `200 OK`:**
  ```json
  {
    "status": "ok"
  }
  ```

---

### Identity — Authentication (`/api/v1/identity/auth`)

#### `POST /api/v1/identity/auth/login`
Authenticates a user by email and password, creates a `Session`, and issues a short-lived JWT access token plus a rotating refresh token.

- **Auth:** Anonymous
- **Rate Limit:** `auth` (10 req/min/IP)
- **Headers:**
  - `User-Agent` *(optional)* — stored as `Session.DeviceInfo`
- **Request Body:**
  ```json
  {
    "email": "admin@arion.local",
    "password": "YourPassword123!",
    "platform": "Web"
  }
  ```
  - `email`: required, valid email format, max 256 chars
  - `password`: required, max 200 chars
  - `platform`: required, one of `Web`, `Mobile`, `Desktop`, `Portal` (case-insensitive)
- **Response `200 OK`:**
  ```json
  {
    "accessToken": "<jwt>",
    "accessTokenExpiresAt": "2026-12-26T03:15:00.000Z",
    "refreshToken": "<opaque-base64url-token>",
    "refreshTokenExpiresAt": "2027-01-02T03:00:00.000Z",
    "factoryId": 1,
    "mustChangePassword": false
  }
  ```
- **Error Responses:**
  - `400` `validation.failed` — invalid email, password, or platform format
  - `401` `identity.invalid_credentials` — unknown email, deleted/inactive account, built-in system account (`Id = 1`), missing credential, or wrong password
  - `401` `identity.account_locked` — account is locked due to repeated failed logins
  - `401` `identity.password_expired` — current credential has expired
  - `403` `identity.no_access` — user has no factory access / global role
  - `403` `identity.factory_not_allowed` — requested factory is not allowed for the user
  - `403` `identity.platform_not_allowed` — user's role does not permit the requested platform
  - `429` Too Many Requests — rate limit exceeded

---

#### `POST /api/v1/identity/auth/refresh`
Rotates a refresh token and issues a new access + refresh token pair.

- **Auth:** Anonymous
- **Rate Limit:** `auth` (10 req/min/IP)
- **Request Body:**
  ```json
  {
    "refreshToken": "<opaque-base64url-token>",
    "factoryId": null
  }
  ```
  - `refreshToken`: required
  - `factoryId`: optional; when provided must be `> 0`
- **Response `200 OK`:** Same schema as `login` (`AuthTokensResponse`).
- **Error Responses:**
  - `400` `validation.failed` — missing refresh token or invalid `factoryId`
  - `401` `identity.invalid_refresh_token` — unknown, revoked, expired token; inactive/expired session; or inactive/deleted/locked user
  - `401` `identity.token_reuse` — token was already used (**revokes the entire session and all its refresh tokens**)
  - `403` `identity.no_access` / `identity.factory_not_allowed` / `identity.platform_not_allowed`
  - `429` Too Many Requests — rate limit exceeded

---

#### `POST /api/v1/identity/auth/logout`
Revokes the current session (`RevokedReason = "Logout"`) and all of its refresh tokens.

- **Auth:** Bearer token required (`[Authorize]`)
- **Request Body:** None
- **Response `204 No Content`**
- **Error Responses:**
  - `401` — missing/invalid token or `identity.unauthorized`

---

#### `POST /api/v1/identity/auth/switch-factory`
Issues a new access token scoped to a different factory while keeping the current session and refresh token valid.

- **Auth:** Bearer token required (`[Authorize]`)
- **Request Body:**
  ```json
  {
    "factoryId": 2
  }
  ```
  - `factoryId`: required, must be `> 0`
- **Response `200 OK`:**
  ```json
  {
    "accessToken": "<jwt>",
    "accessTokenExpiresAt": "2026-12-26T03:15:00.000Z",
    "refreshToken": null,
    "refreshTokenExpiresAt": null,
    "factoryId": 2,
    "mustChangePassword": false
  }
  ```
- **Error Responses:**
  - `400` `validation.failed` — `factoryId <= 0`
  - `401` `identity.unauthorized` — missing/invalid token or inactive/deleted user
  - `403` `identity.no_access` / `identity.factory_not_allowed` / `identity.platform_not_allowed`

---

#### `GET /api/v1/identity/auth/me`
Returns the authenticated user's profile, active session context, and sorted effective permission codes.

- **Auth:** Bearer token required (`[Authorize]`)
- **Response `200 OK`:**
  ```json
  {
    "userId": 2,
    "displayName": "Development Admin",
    "email": "admin@arion.local",
    "sessionId": 10,
    "factoryId": null,
    "platform": "Web",
    "permissions": [
      "platform.users.view"
    ]
  }
  ```
- **Error Responses:**
  - `401` `identity.unauthorized`

---

#### `GET /api/v1/identity/auth/permission-check`
Diagnostic endpoint to verify the dynamic `[HasPermission]` authorization pipeline end-to-end.

- **Auth:** Bearer token + permission `platform.users.view`
  - Module: `PLATFORM`
  - Area: `Users`
  - Action: `View`
  - Name: `View users`
  - Description: `Lists user accounts`
- **Response `200 OK`:**
  ```json
  {
    "ok": true
  }
  ```
- **Error Responses:**
  - `401` — unauthenticated
  - `403` — authenticated without `platform.users.view`

---

## Quick Test Example (PowerShell)

```powershell
$base = "https://localhost:7222"

# 1. Health check
Invoke-RestMethod "$base/health"

# 2. Login
$login = Invoke-RestMethod "$base/api/v1/identity/auth/login" `
  -Method Post `
  -ContentType "application/json" `
  -Body '{"email":"admin@arion.local","password":"YourPassword123!","platform":"Web"}'

$headers = @{ Authorization = "Bearer $($login.accessToken)" }

# 3. Current user & permissions
Invoke-RestMethod "$base/api/v1/identity/auth/me" -Headers $headers

# 4. Permission check
Invoke-RestMethod "$base/api/v1/identity/auth/permission-check" -Headers $headers

# 5. Refresh token
$refreshed = Invoke-RestMethod "$base/api/v1/identity/auth/refresh" `
  -Method Post `
  -ContentType "application/json" `
  -Body (@{ refreshToken = $login.refreshToken; factoryId = $null } | ConvertTo-Json)

# 6. Logout
Invoke-RestMethod "$base/api/v1/identity/auth/logout" -Method Post -Headers $headers
```
