# Azure Storage Geo-Failover (GRS -> LRS)

## Why It Drops to LRS Instead of ZRS or GRS
- No Healthy Target for Geo-Replication: A GRS/RA-GRS/RA-GZRS account requires two healthy regions to maintain its replication contract. With eastus presumed unavailable, there is no valid paired region to replicate to.
- No Silent Billing or Zone-Footprint Changes: Azure will not automatically promote westus to ZRS mid-failover because not every paired region or legacy storage stamp supports ZRS conversion without explicit validation, and changing the tier alters SLA, zone architecture, and billing rate without explicit administrator consent.
- Fastest Path to Write Availability (RTO): Dropping to LRS is the lowest-common-denominator durability baseline guaranteed in every Azure region, allowing the control plane to clear the failoverInProgress lock and restore write operations as fast as possible.

## RPO Boundary & Data Loss Mechanics (LastSyncTime)
Because eastus -> westus replication is asynchronous, Azure exposes the LastSyncTime property on the storage account's geo-replication stats:
- RPO (Recovery Point Objective): Equals Current Time - LastSyncTime (typically under 15 minutes, with no hard SLA on async lag).
- Data Loss Window: Any blocks committed in eastus after LastSyncTime never reached westus before failover executed and are permanently lost once the DNS pointer swings and the old primary is orphaned.
