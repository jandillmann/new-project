# Services

Optional topics for an app or a service. Each one is a choice of the project card, none is required. A topic that the project card names gets its file under `docs/`, a row in the table Topics of `CLAUDE.md`, and the rules of its section below, adapted to the stack.

## Operations

For a service that runs somewhere. File: `docs/operations.md`, with where it runs, the module or the compose file, the data directory, the backup, the upgrades, the retention, the shutdown and the releases.

- The service has a health route (`/healthz`) that answers `ok` without a session. The VM test calls it.
- Shutdown: on SIGTERM the server stops to take requests and drains, then each background task stops, then the database closes. A new background task gets its stop in that order. A task works in steps and checks its stop signal between them, so one task does not delay the others.
- Backup: never copy the open files of a database (`.db`, `-wal`, `-shm`). Back up a copy that the service or a timer writes (`VACUUM INTO`, `pg_dump`), and exclude the open files.
- Retention: a daily job deletes old data. It takes the clock as an argument, so a test can move the time.
- NixOS module (`templates/nix/`): few options and a freeform `settings`, a hardened unit, a VM test in `checks`. A change of the hardening needs a run of the VM test. The module evaluates on the NixOS release of the host.

## Metrics

For a service that a monitoring system scrapes. File: `docs/metrics.md`, with each metric and its labels, the access rule and the dashboard.

- Prometheus format at `/metrics`.
- Labels have a bounded set of values, with `other` for the rest. Never an ID, a user name, a path or free text as a label. A test checks the labels after unusual requests.
- Access: decide by the TCP peer address and a bearer token, never by `X-Forwarded-For`: behind a reverse proxy on the same host every request comes from the loopback address.
- The dashboard lies in the repository as JSON (`grafana/<name>.json`). A test checks that each query names a metric that the service exports.

## Paid APIs and LLMs

For a project that calls a paid API, for example an LLM. File: `docs/costs.md`, with the services, the prices, the limits and the rules that save requests.

- Every paid request writes a usage row: service, model, units (tokens, minutes), time. A new paid call writes one too, or the costs miss it.
- The prices are one table in the code, with the date of their last check. A model without a price shows "price unknown", never 0.
- A monthly limit per service comes from the configuration. A background job checks it before it takes work, and stops when the limit is reached.
- Tests never call the paid API (`CLAUDE.md`, section Code). Look up model IDs and prices in the current documentation of the provider.

## API and MCP endpoint

For a service that other programs or agents call. File: `docs/api.md` or `docs/mcp.md`.

- An endpoint for programs has its own bearer token from the configuration, checked in one guard, outside the login of the browser. When the reverse proxy asks for a login (Access of the project card), the proxy lets the path of the endpoint pass.
- An MCP endpoint checks the `Origin` header against the base URL of the service.
- Each tool exists once, with a schema of its input, a description for the model, and a test.
- Links in answers are absolute, from the base URL of the configuration.
- Look up the current MCP specification and SDK before you build the endpoint.
