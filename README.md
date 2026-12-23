# Dev-Ops-15.5: Cloud Infrastructure Resilience & Automated FinOps Pipeline

![Dev-Ops-15.5 Architecture](diagrams/architecture-overview.jpeg)

![Azure](https://img.shields.io/badge/Cloud-Microsoft_Azure-0078D4?style=flat&logo=microsoftazure&logoColor=white)
![Storage DR](https://img.shields.io/badge/DR-GRS_to_LRS_Failover-0EA5E9?style=flat)
![SQL Server](https://img.shields.io/badge/Warehouse-SQL_Server_2022-CC2927?style=flat&logo=microsoftsqlserver&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/Ingest-PostgreSQL-4169E1?style=flat&logo=postgresql&logoColor=white)
![Grafana](https://img.shields.io/badge/Observability-Grafana_OSS-F46800?style=flat&logo=grafana&logoColor=white)

---

## 1. Overview & Executive Summary

Modern cloud operations demand both **verifiable infrastructure resilience** and **continuous cost accountability**. **Dev-Ops-15.5** bridges Azure disaster recovery engineering, compute high availability, and an automated FinOps analytics platform into a single, reproducible portfolio system.

The platform covers three core pillars:
1. **Azure Storage Geo-Failover (GRS -> LRS):** Deep-dive analysis of regional failover mechanics (`eastus` -> `westus`), control-plane durability downgrades, and `RPO` / `LastSyncTime` data-loss boundaries.
2. **Azure VMSS Resiliency:** Virtual Machine Scale Set architecture, fault-domain isolation, and automated teardown verification.
3. **Automated FinOps & SQL Server Platform:** Hands-free daily ETL pipeline (`Azure Billing -> PostgreSQL -> Bash/Cron -> SQL Server 2022 -> Grafana`) with raw-to-clean schema normalization and lifecycle audit queries.

**Security & Sanitization Design:** All public-facing manifests, SQL scripts, and documentation are free of credentials, private RFC1918 IPs, internal hostnames, and raw billing exports. Environment-specific secrets and endpoints are stripped via an automated `rsync` + `sed` sanitization mirror pipeline (`scripts/sync-public.sh` -> `dev-ops-15.5-cloud-infrastructure-resilience-finops-pipeline-public`).

### Architectural Design Principles


- **RTO-First Failover Transparency:** Document exact Azure control-plane behavior during regional outages, including why GRS downgrades to LRS and how asynchronous replication defines the `LastSyncTime` RPO window.
- **Deterministic Read-Only ETL:** Upstream PostgreSQL exports run strictly read-only, staging raw records (`dbo.finops_costs_raw`) before normalizing into the analytics layer (`dbo.finops_costs_clean`).
- **Continuous Teardown Verification:** Pair infrastructure provisioning/teardown tests (VMSS, storage) with automated SQL lifecycle audits to prove zero orphaned spend.

---

## 2. Architecture & Control Flow

### Automated FinOps Data Pipeline (Daily Schedule)


```text
AZURE COST MANAGEMENT API
        |
        v (14:15 daily: sync_azure_costs.sh)
+-------------------------------+
|   PostgreSQL (finops.costs)   |
|   - 14:43 daily ingest        |
+-------------------------------+
        |
        v (14:50 daily: sync_to_sqlserver.sh - read-only CSV export)
+-------------------------------+
|   SQL Server 2022 (Docker)    |
|   - dbo.finops_costs_raw      |
|   - dbo.finops_costs_clean    |  (2,101 verified rows)
+-------------------------------+
        |
        v (MSSQL Data Source)
+-------------------------------+
|   Grafana OSS Dashboard       |
|   - Total & 7-Day Spend KPIs  |
|   - 30-Day Burn Projection    |
|   - Lifecycle & Audit Tables  |
+-------------------------------+

### Azure Storage Regional Failover Flow (eastus -> westus)


[eastus Primary] ---(Async Geo-Replication, LastSyncTime)---> [westus Secondary]
       |                                                              |
  (Regional Outage)                                           (Customer-Initiated
       X                                                           Failover)
                                                                      |
                                                                      v
                                                         [westus Promoted to Primary]
                                                         - Tier drops: GRS -> LRS
                                                         - Data after LastSyncTime lost

---

## 3. Technology Stack & Infrastructure Inventory

| Layer | Technologies & Standards | Live / Target Specification |
| :--- | :--- | :--- |
| **Cloud Resilience (DR)** | Azure Storage (GRS, RA-GRS, LRS), LastSyncTime | Regional failover mechanics, RTO lock clearing, and RPO boundaries. |
| **Compute Scalability** | Azure Virtual Machine Scale Sets (VMSS) | Fault-domain distribution, automated recovery, and teardown hygiene. |
| **Data Ingestion** | Bash, Cron, PostgreSQL (finops.costs) | Automated daily billing sync (14:15 / 14:43), read-only CSV export. |
| **ETL & Automation** | /opt/finops/sync_to_sqlserver.sh (14:50 daily) | Copies CSV into SQL Server container, refreshes staging and clean tables. |
| **Analytics Warehouse** | Microsoft SQL Server 2022 (Docker) | dbo.finops_costs_raw -> dbo.finops_costs_clean (2,101 rows). |
| **Observability** | Grafana OSS (azure-finops-dashboard.json) | Total/7-Day Spend, 30-Day Burn, Top Services, and Audit Tables. |
| **Repo Sanitization** | scripts/redact.rules, scripts/sync-public.sh | Strips secrets, IPs, and hostnames before mirroring to -public. |

---

## 4. Documentation & Operational Runbooks

- **Architecture & Decisions:** [docs/architecture.md](docs/architecture.md) | [docs/decisions.md](docs/decisions.md) (ADR-001–ADR-003) | [docs/build-log.md](docs/build-log.md) | [docs/changelog.md](docs/changelog.md) | [docs/lessons-learned.md](docs/lessons-learned.md)
- **Resilience & DR:** [docs/resilience/storage-geo-failover.md](docs/resilience/storage-geo-failover.md) | [docs/resilience/vmss-resiliency.md](docs/resilience/vmss-resiliency.md)
- **FinOps & Data Platform:** [docs/finops/sql-pipeline.md](docs/finops/sql-pipeline.md) | [docs/finops/grafana-dashboard.md](docs/finops/grafana-dashboard.md)
- **Operator Runbooks:** [docs/runbooks/finops-sync-operations.md](docs/runbooks/finops-sync-operations.md)

---

## 5. Live Production Evidence (screenshots/)

- screenshots/grafana-finops-dashboard.jpg
- screenshots/sql-audit-results.jpg

## Architecture Overview

![Architecture Overview](diagrams/architecture-overview.jpeg)

## Proof of Work & Observability

### Grafana FinOps Dashboard
<img src="screenshots/grafana-finops-overview.jpg?raw=true" alt="Grafana FinOps Overview" width="100%">

### SQL Server 2022 Query Verification
<img src="screenshots/sql-etl-verification.jpg?raw=true" alt="SQL Server ETL Verification" width="100%">

### ETL Row-Count Reconciliation (PostgreSQL to SQL Server 2022)
<img src="screenshots/etl-reconciliation.jpg?raw=true" alt="ETL Reconciliation Check" width="100%">
