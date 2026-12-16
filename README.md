# Kestra Security Assessment

Lab project for the isolated assessment of CVE-2026-34612 and container hardening.

- [Baseline deployment and setup instructions](baseline/README.md)
- [Docker Compose baseline](baseline/docker-compose.yml)
- [Test flow for checklist 1.2](baseline/test-flow.yml)
- [Evidence collection guide](evidence/README.md)
- [Evidence manifest](evidence/manifest.csv)
- [Baseline capture script](evidence/capture-baseline.sh)
- [Flow test notes template](evidence/flow-test-notes-template.md)

Run the flow through the Kestra UI in the isolated lab VM. Record actual results in `evidence/`; the checked-in manifest marks runtime evidence as pending until it is collected.
