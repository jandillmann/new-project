# Web app

Rules for a project with pages or an API that a browser calls. Step 4 writes them into the section Rules of `docs/architecture.md`, adapted to the framework. An issue of step 5 builds them, with the tests of the section Tests. They hold also when the reverse proxy asks for the login: the browser sends the cookie of the proxy with a request from another site.

## Access

- One layer guards every route: pages, form actions, API routes and the endpoints of the framework that skip the layout of a page (remote functions, server actions). A new route needs no check of its own.
- A path that answers without a session is in one list, with a test.
- Each request with a method other than GET, HEAD and OPTIONS needs an `Origin` equal to the origin of the app, whatever its content type. A request without `Origin` is refused. Read what the CSRF check of the framework covers: some skip JSON or allow no exception for a path, and some have none.
- A path that authenticates without cookies (a signature, a bearer token) is exempt from the `Origin` rule. It is in one list, with a test.
- A GET request changes nothing.
- The session cookie is `HttpOnly`, `SameSite=Lax` and `Path=/`, and `Secure` except on the dev server over http: a browser drops a `Secure` cookie that comes over http from a host other than `localhost`, so the sign-in from another device fails.
- A session or API token has 32 random bytes. The database stores only its SHA-256 hash.
- Code compares a password or a configured token in constant time.

## Tenants

When several groups use the app and their data must stay apart:

- Every record belongs to one organization. A user is a member of one or more organizations.
- With Postgres, row level security keeps the organizations apart. The app connects with a role without `SUPERUSER` and `BYPASSRLS`, and refuses to start with such a role.
- A request sets the organization of the session in its transaction. It never takes the organization from the input.
- A test reads and writes as one organization and finds none of the rows of another, through pages, the API and each endpoint for programs.

## Writes and reads

- Every write goes through one function per use case in one module (`services/`): it validates the input with a schema, writes in one transaction and throws one error type. Routes, API handlers, jobs and endpoints for programs only call these functions.
- Pages read through query functions. A route contains no SQL.
- An API error has one shape, `{ error, details? }`, with the status 400, 401, 403, 404 or 409.

## Responses

- Every response of the server has `X-Content-Type-Options: nosniff`, `Referrer-Policy: same-origin` and a CSP with at least `frame-ancestors 'none'`. Add a script policy only after a test shows that the hydration script of the framework runs under it.
- HTML and JSON for a signed-in user have `Cache-Control: private, no-store`.
- Text of a user renders escaped. Markdown goes through one function that escapes raw HTML or cleans it with an allowlist.
- Secrets come from the environment or the configuration into server modules only. They never reach the client bundle or the log.

## Tests

- A route without a session gets 401 or the redirect to the login.
- A POST with a foreign or a missing `Origin` gets 403. The same POST with the origin of the app passes.
- A page and an API response have the headers of the section Responses.
