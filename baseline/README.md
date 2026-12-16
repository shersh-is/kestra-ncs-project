# Kestra CVE-2026-34612 — baseline deployment

This directory contains the vulnerable Kestra baseline for the authorized, isolated lab. The vulnerable application image is pinned to `kestra/kestra:v1.3.6`; PostgreSQL defaults to the upstream Compose tag `postgres:18`. Record the resolved image digests before comparing runs.

## Baseline fidelity

This file is derived from the upstream Compose file at the `v1.3.6` tag. The upstream file currently points Kestra at `latest`, so this copy pins the vulnerable Kestra image explicitly and removes `pull_policy: always`. It also replaces the sample database password with `.env` interpolation, restricts published Kestra ports to loopback by default, and places both services on an internal Docker network. These are lab containment and reproducibility changes shared by the baseline, hardened, and patched runs. The baseline intentionally retains the upstream root user and Docker socket mount so Person 2 can measure those risks.

## Lab boundary

- Run this stack only in a disposable Ubuntu Server 24.04 LTS VM (recommended: 4 vCPU, 8 GB RAM, 40–50 GB disk).
- Use VirtualBox/VMware NAT only while installing packages and pulling images. Keep port forwarding empty and do not start this stack while NAT is attached.
- Before experiments, detach NAT. Use Host-only networking when Burp runs on the host, or an Internal Network when the client is another lab VM. Do not use Bridged networking.
- The Compose network is `internal: true`; Kestra and PostgreSQL can communicate with each other, while containers have no external gateway.
- Ports 8080 and 8081 bind to `127.0.0.1` by default. To reach the service from Burp on the host, set `KESTRA_BIND_ADDRESS` in `.env` to the guest VM's Host-only IPv4 address while NAT is detached. PostgreSQL port 5432 is not published.
- The Kestra service retains the upstream baseline's root user and `/var/run/docker.sock` mount. The socket controls the Docker daemon inside this VM. Keep the VM disposable, remove shared folders and personal secrets, and take a snapshot before starting the stack.

The host-only route is an intentional lab access path. It should not be bridged to the LAN or internet. If the experiment does not need a host-side Burp client, leave the bind address at `127.0.0.1` and disable the VM's virtual network adapter during testing.

## CVE record for the report

The Kestra advisory lists versions `v1.3.6 and before` as affected, with `v1.3.7 and after` and `v1.0.35` as patched releases. It describes SQL injection in `GET /api/v1/main/flows/search`, with command execution through PostgreSQL `COPY ... TO PROGRAM`. The advisory rates the issue Critical and reports CVSS 9.9. Cite the source and its score/vector in the final report; if another database reports a different score, record it separately with its source.

- Advisory: <https://github.com/kestra-io/kestra/security/advisories/GHSA-365w-2m69-mp9x>
- Versioned Compose source: <https://raw.githubusercontent.com/kestra-io/kestra/v1.3.6/docker-compose.yml>
- Kestra Docker Compose documentation: <https://kestra.io/docs/installation/docker-compose>

The advisory describes commands executed by PostgreSQL. Treat the observed execution context as an experimental result: record the container, UID/GID and process evidence rather than describing it as VM-host execution before verifying it.

## 1. Prepare the VM

Create an isolated Ubuntu Server 24.04 LTS VM with the resources above. Do not configure shared folders containing personal files or credentials. Take a clean-OS snapshot. For the install phase only, set Adapter 1 to NAT, leave port forwarding empty, and disable other adapters.

Install the tools from the Ubuntu repositories:

```bash
sudo apt update
sudo apt install -y docker.io docker-compose-v2 git curl python3 jq
sudo systemctl enable --now docker

sudo docker version
sudo docker compose version
```

Use `sudo docker` throughout the lab. Membership in the `docker` group grants broad control over the VM's Docker daemon.

## 2. Create the local environment file

From this directory, copy the example and replace the placeholder with a random 48-character hexadecimal password:

```bash
cp .env.example .env
python3 -c 'import secrets; print(secrets.token_hex(24))'
nano .env
chmod 600 .env
```

Paste the generated value after `POSTGRES_PASSWORD=`. The `.env` file is ignored by Git; commit only `.env.example`. For Burp running on the host, first switch to Host-only networking, boot the VM, get its IPv4 address with `ip -brief -4 addr`, and set that address as `KESTRA_BIND_ADDRESS` in `.env`. Do not use the host's Host-only adapter address; use the guest VM's address.

## 3. Pull the pinned images while NAT is enabled

Validate the Compose interpolation, then pull the images without starting the services:

```bash
sudo docker compose config --quiet
sudo docker compose pull
sudo docker compose images --quiet | sort -u | while IFS= read -r image_id; do
  [ -n "$image_id" ] || continue
  sudo docker image inspect "$image_id" \
    --format '{{.RepoTags}} | {{.Id}} | {{json .RepoDigests}}'
done
```

Copy the image IDs and digests into the evidence capture. The Kestra version is fixed in Compose. `postgres:18` is a major-version tag, so preserve the resolved digest to make the exact image identifiable.

Power off the VM, replace NAT with Host-only (Burp on host) or Internal Network (separate lab client VM), or disable the adapter if testing from inside the VM. Do not attach NAT or Bridged networking while the vulnerable stack is running. Boot and verify the lab network:

```bash
ip -brief -4 addr
ip route
curl --connect-timeout 4 https://example.com || echo "External access unavailable (expected)"
```

For a Host-only setup, `ip route` should show the Host-only subnet but no default route to the internet.

## 4. Start and check the baseline

Start the services only after the network switch:

```bash
sudo docker compose up -d
sudo docker compose ps
sudo docker compose exec postgres pg_isready -U kestra -d kestra
sudo docker compose logs --tail=100
curl -sS -o /dev/null -w 'HTTP %{http_code}\n' http://127.0.0.1:8080/
```

If `KESTRA_BIND_ADDRESS` is a Host-only IP, use that IP in the final `curl` command. `pg_isready` should report that PostgreSQL accepts connections. Confirm both containers remain running and review startup logs for database or application errors. A temporary Kestra startup retry while PostgreSQL initializes can be rechecked with `docker compose ps` and `docker compose logs`.

Save the baseline evidence from the project directory:

```bash
sudo bash evidence/capture-baseline.sh
```

Review captured logs and redact credentials, tokens, or test data before sharing them. Do not capture or commit `.env` or raw `docker inspect` environment output.

## 5. Create and run the test flow

The flow file for this step is [`test-flow.yml`](test-flow.yml). It has a unique ID, the `lab.security` namespace, and one core Log task. It emits only the text `Security lab test`; it does not run shell commands or call external systems. The Log task type and required `id`, `namespace`, and `tasks` fields follow the Kestra flow format.

1. Make sure the baseline is running and open Kestra at `http://127.0.0.1:8080/` from inside the VM. If Burp/browser is on the host, use `http://<VM-Host-only-IP>:8080/`.
2. Sign in with the dedicated lab test account. Do not use a personal or production account.
3. Open **Flows → Create**. In the flow editor, choose **Flow Code** and paste the contents of `baseline/test-flow.yml`. Set namespace to `lab.security` and confirm flow ID `security_test`. Save the flow. In the open-source UI, the namespace appears in the Namespaces view after the flow is created if it did not already exist.
4. Open the saved `security_test` flow and select **Execute**. There are no inputs to provide. Wait for the execution to finish.
5. Open that execution from the flow's **Executions** tab or the global Executions page. Confirm overall state `SUCCESS`, task `log_message` state `SUCCESS`, and the log entry `Security lab test`.
6. Return to the Flows page, filter by namespace `lab.security` or search for `security_test`, and confirm the flow appears. Open it again and verify its saved source matches `test-flow.yml`.
7. If the UI changes formatting or defaults, use **Export flow** and save the exported YAML as `baseline/test-flow.yml` so the repository reflects the actual saved flow. Record the execution ID, run time, state, and screenshot names in [`flow-test-notes-template.md`](../evidence/flow-test-notes-template.md).

Capture at least one screenshot of the successful execution with the task log visible. Also capture the flow in its namespace or the filtered flow list. Save screenshots in `evidence/` as:

- `flow-test-01-saved-flow.png`
- `flow-test-02-successful-execution.png`
- `flow-test-03-flow-search.png`

Keep the execution ID and result visible, but do not include passwords, browser cookies, or authorization tokens in screenshots. Mark the 1.2 rows in `evidence/manifest.csv` as `CAPTURED` only after the actual UI run and screenshots are saved.

## 6. Stop, reset, and handoff

Stop the containers while preserving volumes:

```bash
sudo docker compose down
```

To remove the lab database and Kestra data before a fresh run, use this only in the disposable lab VM:

```bash
sudo docker compose down --volumes
```

The baseline handoff to Persons 2 and 3 should include this Compose file, `.env.example`, `test-flow.yml`, the advisory references, image digests, VM/engine versions, network mode, container status, and startup observations. Keep actual runtime outcomes marked `NOT CAPTURED` until collected on the VM. CVE validation and execution-context attribution belong in Person 1's later validation steps.
