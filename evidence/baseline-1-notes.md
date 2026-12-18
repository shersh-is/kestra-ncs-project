# Baseline run notes

## Environment

- Ubuntu release: 24.04 LTS (Noble Numbat)
- Kernel: Linux kernel 6.8.0-155-generic
- Docker Engine: 29.1.3
- Docker Compose: 2.40.3
- Virtual network mode during the run (Host-only/Internal): Host-only
- NAT detached: YES
- Port forwarding rules: NONE
- Kestra bind address: 127.0.0.1:8080
- External-route check (`ip route` / curl result): Default route via 172.28.224.1 was present

## Startup observations

- Kestra container state: Up, image kestra/kestra:v1.3.6
- PostgreSQL container state/health: Up (healthy), image postgres:18 (18.7 observed)
- `pg_isready` output: /var/run/postgresql:5432 - accepting connections
- Kestra HTTP status: 200 for the authenticated flow-search request
- Startup errors or retries: no
- Evidence directory: evidence/cve-baseline/

## Outcome

- Status: PASS
- Explanation: The baseline CVE test reproduced successfully. The marker confirmed command execution as UID 999 (postgres) inside the PostgreSQL container.
- Follow-up needed: Keep hardened and patched CVE-specific results as NOT TESTED
