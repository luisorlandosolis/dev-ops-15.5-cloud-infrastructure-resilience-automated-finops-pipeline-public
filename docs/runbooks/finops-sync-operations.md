# Runbook: FinOps Sync Operations

## Manual Trigger
/opt/finops/sync_to_sqlserver.sh

## Verify Cron Schedule
sudo crontab -l | grep finops

## Verify Row Counts (SQL Server)
SELECT 'raw' AS layer, COUNT(*) AS rows FROM dbo.finops_costs_raw
UNION ALL
SELECT 'clean' AS layer, COUNT(*) AS rows FROM dbo.finops_costs_clean;
