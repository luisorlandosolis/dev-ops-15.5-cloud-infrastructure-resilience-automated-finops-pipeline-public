# Build Log

- Documented Azure Storage GRS -> LRS regional failover mechanics and LastSyncTime RPO window.
- Documented Azure VMSS resiliency and teardown validation patterns.
- Built and verified /opt/finops/sync_to_sqlserver.sh exporting 2,101 rows from PostgreSQL into SQL Server 2022 (dbo.finops_costs_raw -> dbo.finops_costs_clean).
- Scheduled daily 14:50 cron job following the 14:43 PostgreSQL ingest.
- Imported custom Grafana OSS dashboard (azure-finops-dashboard.json) backed by Microsoft SQL Server.
