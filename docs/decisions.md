# Architecture Decision Records (ADRs)

## ADR-001: Stage Raw Billing Data Before Analytics Normalization
- Context: Upstream billing exports contained mixed-case resource group names and needed duplicate checks before powering Grafana panels.
- Decision: Load exports into dbo.finops_costs_raw first, then transform into dbo.finops_costs_clean.
- Consequence: Clean separation between ingestion and reporting; repeatable audits and zero dashboard breakage during reloads.

## ADR-002: Schedule SQL Server Sync After Upstream PostgreSQL Ingest
- Context: sync_azure_costs.sh runs at 14:15 and run_ingest.sh finishes at 14:43.
- Decision: Run /opt/finops/sync_to_sqlserver.sh daily at 14:50 via root's crontab.
- Consequence: Ensures SQL Server and Grafana always reflect the latest daily billing snapshot with a 7-minute buffer.

## ADR-003: Dual-Repository Mirroring with Automated Sanitization
- Context: Portfolio repositories must be safe for public employer review without exposing passwords, RFC1918 IPs, or raw billing CSVs.
- Decision: Maintain a private source repo and mirror a scrubbed version to -public using scripts/sync-public.sh and scripts/redact.rules.
- Consequence: Full operational fidelity in the private repo; zero secret or internal-topology leaks in the public repo.
