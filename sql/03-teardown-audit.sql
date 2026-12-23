-- 03-teardown-audit.sql
-- Verifies zero orphaned compute/disk spend after Terraform destroys.

SELECT
    resource_group,
    service_name,
    MIN(usage_date) AS first_seen,
    MAX(usage_date) AS last_seen,
    ROUND(SUM(cost_usd), 4) AS lifetime_spend_usd
FROM dbo.finops_costs_clean
GROUP BY resource_group, service_name
ORDER BY last_seen DESC, lifetime_spend_usd DESC;
