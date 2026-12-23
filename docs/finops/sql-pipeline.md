# Automated FinOps & SQL Server Pipeline

## Daily Cron Schedule
- 14:15: sync_azure_costs.sh — upstream Azure cost sync.
- 14:43: /opt/finops/run_ingest.sh — PostgreSQL ingest (finops.costs).
- 14:50: /opt/finops/sync_to_sqlserver.sh — read-only CSV export into SQL Server 2022 (<SQL_CONTAINER> / finops_analytics).

## Data Flow
1. Export finops.costs from PostgreSQL to CSV (read-only).
2. Copy CSV into the SQL Server 2022 container.
3. Truncate/load dbo.finops_costs_raw.
4. Refresh dbo.finops_costs_clean (2,101 verified rows) with case-normalized resource groups.
