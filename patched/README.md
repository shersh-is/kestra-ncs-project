# Kestra Patched Deployment

## Objective

Upgrade Kestra from v1.3.6 to v1.3.7 while
preserving infrastructure hardening and runtime monitoring.

## Environment

- Kestra v1.3.7
- PostgreSQL 18.7
- Docker Compose 2.40.3
- Falco 0.45.2 with modern eBPF
- Isolated Ubuntu Linux VM

## Implemented Security Controls

- Non-root execution (UID/GID 1000).
- Removal of the Docker socket mount.
- Read-only root filesystem.
- All Linux capabilities dropped for Kestra.
- No-new-privileges enabled.
- Seccomp filtering and Docker default AppArmor.
- Restricted writable directories.
- Separate database administrator and application roles.
- Removal of PostgreSQL application superuser privileges.
- Internal Docker network isolation.
- No published PostgreSQL ports.
- Falco runtime monitoring with a custom detection rule.

## Validation Results

| Test | Result |
|---|---|
| Compose configuration validation | PASS |
| Kestra non-root execution | PASS |
| Read-only root filesystem | PASS |
| Linux capabilities removal | PASS |
| No-new-privileges | PASS |
| Seccomp filtering | PASS |
| AppArmor profile | PASS |
| Database privilege restrictions | PASS |
| Kestra health endpoint | UP |
| Basic workflow execution | SUCCESS |
| Falco shell detection | PASS |

## Functional Smoke Test

The same security_test workflow was executed
across all three deployment configurations.

Observed execution duration:

- Baseline v1.3.6: 2.80 seconds.
- Hardened v1.3.6: 3.87 seconds.
- Patched v1.3.7: 3.67 seconds.

These are individual observations, not a
performance benchmark.

## Runtime Monitoring

Falco successfully detected controlled shell execution
inside the PostgreSQL container in all three deployments.

Regular PostgreSQL health checks also generated alerts.
These events represent benign activity and should not
be interpreted as evidence of exploitation.

## Limitations

Full plugin compatibility was not verified.

A Prometheus metric registration warning was observed
in the patched deployment, but the basic workflow
completed successfully.

Successful functional and runtime monitoring tests
do not independently confirm remediation of
CVE-2026-34612.

## Evidence

Validation outputs are stored in evidence/person3/
relative to the repository root.

Local secrets and unreviewed raw logs must not
be committed to Git.
