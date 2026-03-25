# Decomplex Demo Environment

This document describes the local demo orchestration setup for the Decomplex platform.

---

## Overview

The demo environment starts a fully containerized platform using prebuilt Docker images published to GitHub Container Registry (GHCR).

The stack is intended for **local demonstration, architectural showcase, and presentation scenarios**.  
It is **not a production deployment configuration**.

The environment is designed to be:

- deterministic
- reproducible
- fast to start
- safe to reset between demos

---

## Included Components

The demo environment runs the following services:

- PostgreSQL (internal database)
- Redis (internal cache / messaging support)
- Backend API
- Web Application
- Admin Panel
- Mobile Web build
- Database migration runner
- Optional seed data runner

---

## Exposed Ports

The following services are accessible from the host machine:

| Service        | URL                       |
|---------------|---------------------------|
| Backend API   | http://localhost:4000     |
| Web App       | http://localhost:3100     |
| Admin Panel   | http://localhost:5173     |
| Mobile Web    | http://localhost:3000     |

PostgreSQL and Redis are intentionally **internal-only** and not exposed.

---

## Scripts

All demo lifecycle scripts are located in:

```
scripts/demo/
```

### Start demo environment

```bash
./scripts/demo/demo.sh
```

Starts the complete demo stack including database migrations and seed data.

---

### Stop demo environment

```bash
./scripts/demo/demo-stop.sh
```

Stops and removes running demo containers and the demo network.

Database volume is preserved.

---

### Reset demo environment

```bash
./scripts/demo/demo-reset.sh
```

Stops the environment and removes:

- containers
- network
- PostgreSQL volume

This returns the demo setup to a **fully clean state**.

---

### Force cleanup (fallback)

```bash
./scripts/demo/demo-clean.sh
```

Performs extended Docker cleanup in case the local Docker state becomes inconsistent.

This script is intended **only as a recovery utility** and is not required for normal usage.

---

## Typical Usage Flow

Standard demo lifecycle:

```bash
./scripts/demo/demo.sh
```

Run the platform and demonstrate functionality.

Then:

```bash
./scripts/demo/demo-stop.sh
```

When the demo session is finished.

Before a new presentation or when database reset is required:

```bash
./scripts/demo/demo-reset.sh
```

If Docker networking or container state becomes unstable:

```bash
./scripts/demo/demo-clean.sh
```

---

## Architecture Notes

- Database migrations always run before backend startup.
- Seed data is enabled via the Docker Compose **seed profile**.
- The environment uses **prebuilt images from GHCR** — no local builds are required.
- Internal service communication happens over an isolated Docker network.
- The setup is optimized for repeatable local demonstrations and system architecture showcase scenarios.

---