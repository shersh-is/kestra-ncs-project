# Evidence capture

Evidence in this folder is generated from the lab VM after the baseline is running. The capture script writes a timestamped directory and records OS/kernel, Docker and Compose versions, network addresses/routes, container status, readiness checks, image IDs/digests, HTTP status, and recent service logs.

For test flow, run `baseline/test-flow.yml` in the Kestra UI. Results and screenshots can be found in the report.

Run from the project root on the Ubuntu VM:

```bash
sudo bash evidence/capture-baseline.sh
```

For a Host-only address, pass a destination URL as the second argument:

```bash
sudo bash evidence/capture-baseline.sh "" "http://192.168.56.101:8080/"
```
