# Kestra Infrastructure Hardening

## Objective

Reduce the attack surface and potential impact
of vulnerability exploitation through defense
in depth and least privilege.

## Environment

- Kestra v1.3.6
- PostgreSQL 18.7
- Docker Compose
- Isolated Linux VM

The same Kestra version is retained in both
baseline and hardened deployments to isolate
the effects of infrastructure hardening.

## Implemented Security Controls

- Non-root execution (UID/GID 1000).
- Removal of the Docker socket mount.
- Read-only root filesystem.
- All Linux capabilities dropped for Kestra.
- No-new-privileges enabled.
- Restricted writable directories.
- Separate database administrator and application roles.
- Removal of PostgreSQL application superuser privileges.
- Independent randomly generated database passwords.
- Preservation of internal Docker network isolation.
- No published PostgreSQL ports.

## Validation Results

| Test | Result |
|---|---|
| Compose configuration validation | PASS |
| Kestra non-root execution | PASS |
| Docker socket absence | PASS |
| Root directory write restriction | PASS |
| Application storage write access | PASS |
| Temporary directory write access | PASS |
| Linux capabilities removal | PASS |
| No-new-privileges | PASS |
| Database privilege restrictions | PASS |
| Internal network configuration | PASS |
| PostgreSQL port isolation | PASS |
| Kestra health endpoint | UP |
| Basic workflow execution | PASS |

## Functional Smoke Test

Import tests/smoke-test.yml into Kestra and
execute the workflow.

Observed execution duration:
- Baseline: 1.14 seconds.
- Hardened: 1.15 seconds.

These are individual observations, not a
performance benchmark.

## Limitations

The initial hardened deployment failed because
the application required a writable configuration
directory. This was addressed without disabling
the read-only root filesystem.

A Snappy native library loading error was also
observed. Basic workflow execution succeeded,
but full plugin compatibility was not verified.

Removing Docker socket access may prevent
Docker-based task runners from operating.

Infrastructure hardening reduces potential
impact but does not constitute a patch for
CVE-2026-34612.

## Evidence

Raw validation outputs are stored locally in
evidence/hardening/raw/.

Raw evidence and local secrets are excluded
from Git to avoid accidental disclosure.
