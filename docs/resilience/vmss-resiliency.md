# Azure VMSS Resiliency Architecture

## Overview
Virtual Machine Scale Sets (VMSS) provide horizontal scaling, uniform instance configuration, and fault-domain isolation across Azure compute workloads.

## Core Design Areas
- High Availability: Distributing instances across fault/availability zones to survive rack or datacenter failures.
- Automated Recovery: Health probes and automatic instance repair policies.
- Teardown & Cost Hygiene: Pairing VMSS lifecycle testing with automated FinOps tracking to verify zero orphaned compute/disk spend after Terraform destroys.
