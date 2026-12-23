-- 01-raw-to-clean-etl.sql
-- Normalizes raw FinOps cost exports from PostgreSQL into the reporting layer.

TRUNCATE TABLE dbo.finops_costs_clean;

INSERT INTO dbo.finops_costs_clean (
    usage_date,
    resource_group,
    service_name,
    resource_id,
    cost_usd,
    currency
)
SELECT
    CAST(usage_date AS DATE) AS usage_date,
    LOWER(LTRIM(RTRIM(resource_group))) AS resource_group,
    service_name,
    resource_id,
    CAST(cost_usd AS DECIMAL(18, 6)) AS cost_usd,
    UPPER(COALESCE(currency, 'USD')) AS currency
FROM dbo.finops_costs_raw
WHERE usage_date IS NOT NULL;
