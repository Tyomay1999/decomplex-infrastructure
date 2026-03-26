# Decomplex Testing Layer

This document describes Phase 2 of the `decomplex-infrastructure` repository.

---

## Overview

The testing layer provides a full end-to-end orchestration flow for validating the Decomplex platform locally.

It allows running:

- backend validation and end-to-end runtime checks
- web application end-to-end validation
- admin panel end-to-end validation
- mobile (web-export runtime) validation

The testing layer is designed to be:

- deterministic
- reproducible
- environment-safe
- CI-ready
- easy to reset between runs

This layer is intended for engineering validation and architectural demonstration, not for production deployment.

---

## Goals of Phase 2

Phase 2 introduces a structured orchestration flow that ensures:

- repositories can be cloned into a controlled workspace
- environment files are generated deterministically
- dependencies are installed in a predictable order
- backend runtime is started and reused across frontend flows
- end-to-end tests validate real platform behavior
- cleanup guarantees no leftover processes or containers

This enables local execution similar to a lightweight CI pipeline.

---

## Implemented Scripts

### Preflight

scripts/testing/00-check-prerequisites.sh

Validates that the local environment is ready to run the testing pipeline.

Checks:

- bash
- git
- docker
- docker compose
- curl
- node
- npm

Also verifies that Node.js is installed inside the active Linux or WSL environment and not resolved from Windows paths.

---

### Workspace and Environment Preparation

scripts/testing/01-clone-repos.sh  
scripts/testing/02-prepare-env.sh

Responsibilities:

- clone platform repositories into workspace/decomplex/repos
- generate .env files required for testing runtime
- prepare deterministic testing configuration

---

### Dependency Installation and Static Validation

scripts/testing/03-install-and-check.sh

Runs:

- dependency installation
- linting
- type checking
- build validation

Ensures each module is in a valid engineering state before runtime orchestration begins.

---

### Backend Runtime and Validation

scripts/testing/04-run-backend-e2e.sh

Starts backend runtime using a dedicated Docker Compose configuration.

Responsibilities:

- start PostgreSQL and Redis
- run backend migrations
- start API runtime
- perform backend end-to-end validation

Backend runtime is intentionally reused by subsequent frontend testing flows.

---

### Web Application End-to-End Flow

scripts/testing/05-run-web-e2e.sh

Responsibilities:

- build web application
- start runtime
- install Playwright browsers if required
- execute end-to-end test suite

---

### Admin Panel End-to-End Flow

scripts/testing/06-run-admin-e2e.sh

Responsibilities:

- build admin panel
- start runtime
- execute admin end-to-end validation

---

### Mobile Runtime Validation

scripts/testing/07-run-mobile-e2e.sh

Responsibilities:

- build mobile project
- export mobile web runtime
- start preview runtime
- validate application startup and availability

This stage validates architectural completeness of the platform.

---

### Cleanup

scripts/testing/08-cleanup.sh

Responsibilities:

- stop backend docker stack
- stop any started web/admin/mobile processes
- remove temporary PID tracking files
- ensure workspace returns to a safe state

Cleanup is automatically executed by the global runner.

---

### Global Orchestration

scripts/testing/full-e2e.sh

Runs the entire testing pipeline in order:

1. prerequisites validation
2. repository cloning
3. environment preparation
4. dependency installation and static checks
5. backend runtime and validation
6. web end-to-end flow
7. admin end-to-end flow
8. mobile runtime validation
9. cleanup

Recommended entry point for full local validation.

---

## Workspace Structure

During execution a deterministic workspace is created:

workspace/
└── decomplex/
    ├── repos/
    │   ├── backend
    │   ├── web-app
    │   ├── admin-panel
    │   └── mobile-app
    ├── env/
    ├── logs/
    ├── reports/
    └── artifacts/

Workspace is recreated on each full pipeline run to guarantee deterministic results.

---

## Running Full Pipeline

Run from repository root:

bash scripts/testing/full-e2e.sh

This will:

- create workspace
- clone repositories
- prepare environment files
- install dependencies
- start backend runtime
- run all end-to-end validations
- perform automatic cleanup

---

## Running Only Backend Validation

bash scripts/testing/00-check-prerequisites.sh  
bash scripts/testing/01-clone-repos.sh  
bash scripts/testing/02-prepare-env.sh  
bash scripts/testing/03-install-and-check.sh  
bash scripts/testing/04-run-backend-e2e.sh  

This will:

- prepare workspace
- start backend docker testing stack
- execute backend validation

Backend runtime remains active for further frontend testing.

---

## Running Only Web End-to-End Tests

If backend runtime is already running:

bash scripts/testing/05-run-web-e2e.sh

---

## Running Only Admin End-to-End Tests

If backend runtime is already running:

bash scripts/testing/06-run-admin-e2e.sh

---

## Running Only Mobile Runtime Validation

If backend runtime is already running:

bash scripts/testing/07-run-mobile-e2e.sh

---

## Manual Cleanup

If pipeline was interrupted:

bash scripts/testing/08-cleanup.sh

---

## Engineering Philosophy

This testing layer simulates a lightweight CI execution locally.

Key principles:

- deterministic workspace
- isolated runtime orchestration
- reproducible test execution
- safe cleanup guarantees
- modular script architecture
- CI pipeline parity

This approach allows the Decomplex platform to demonstrate real production-style engineering practices and validation workflows.
