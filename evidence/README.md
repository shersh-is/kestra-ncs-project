# Evidence capture

Evidence in this folder is generated from the lab VM after the baseline is running. The capture script writes a timestamped directory and records OS/kernel, Docker and Compose versions, network addresses/routes, container status, readiness checks, image IDs/digests, HTTP status, and recent service logs.

The current manifest marks all runtime observations as `NOT CAPTURED`; it is a collection plan, not a claim that the VM has been run. Never store `baseline/.env`, raw container environment dumps, or unredacted secrets here. Review logs before sharing or committing.

The capture script cannot prove which virtual network adapter is selected in the hypervisor. Record the adapter mode and an evidence screenshot manually in the project handoff; include that NAT/port-forwarding is disabled for the experiment and the VM is Host-only or on the named Internal Network.

For test flow, run `baseline/test-flow.yml` in the Kestra UI and complete `flow-test-notes-template.md`. Save the successful execution and flow search screenshots here. The corresponding manifest entries remain `NOT CAPTURED` until those UI actions have been performed and observed.

Run from the project root on the Ubuntu VM:

```bash
sudo bash evidence/capture-baseline.sh
```

For a Host-only address, pass a destination URL as the second argument:

```bash
sudo bash evidence/capture-baseline.sh "" "http://192.168.56.101:8080/"
```

Replace the example address with the guest VM's Host-only IPv4 address.
