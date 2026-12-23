-- 02-kpi-and-burn-rate.sql
-- Core KPI queries powering the Grafana FinOps dashboard.

-- Total Spend, 7-Day Active Spend, Projected 30-Day Burn Rate, Active Billing Days
SELECT
    ROUND(SUM(cost_usd), 2) AS total_spend_usd,
    ROUND(SUM(CASE WHEN usage_date >= DATEADD(DAY, -7, CAST(GETDATE() AS DATE)) THEN cost_usd ELSE 0 END), 2) AS spend_7d_usd,
    ROUND((SUM(CASE WHEN usage_date >= DATEADD(DAY, -7, CAST(GETDATE() AS DATE)) THEN cost_usd ELSE 0 END) / 7.0) * 30.0, 2) AS projected_30d_burn_usd,
    COUNT(DISTINCT usage_date) AS active_billing_days
FROM dbo.finops_costs_clean;
