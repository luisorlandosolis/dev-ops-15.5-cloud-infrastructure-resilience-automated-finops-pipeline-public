# Lessons Learned

1. Always inspect LastSyncTime before initiating GRS failover to quantify exact async data-loss exposure.
2. Normalize resource group casing early in the ETL pipeline so Grafana time-series panels don't split spend across duplicate series.
3. Automate sanitization via redact.rules rather than scrubbing files manually to prevent accidental leaks on future commits.
