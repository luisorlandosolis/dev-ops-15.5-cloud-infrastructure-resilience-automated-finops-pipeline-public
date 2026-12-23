# Architecture Overview — Dev-Ops-15.5

See the root README.md for the high-level diagrams and component inventory. This document summarizes the boundary between the three pillars:

1. Azure Storage DR (eastus -> westus): Control-plane failover mechanics and async replication lag (LastSyncTime).
2. Azure VMSS Resiliency: Horizontal scaling, fault-domain isolation, and lifecycle hygiene.
3. FinOps Data Platform: Daily cron-driven ETL from PostgreSQL (finops.costs) into SQL Server 2022 (finops_analytics) and Grafana OSS.
