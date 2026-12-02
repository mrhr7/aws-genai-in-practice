# Postmortem: checkout-api slow during a marketing campaign (2025-11-28)

Service: checkout-api. Severity: SEV2. Duration: 52 minutes. Author: checkout team.

## What happened
A marketing campaign started at 09:00 and traffic tripled within ten minutes. p99 latency of
checkout-api rose to 4 seconds. Some pods restarted after failing their health checks under load.

## Root cause
checkout-api had a fixed replica count and no autoscaling. The orders-db connection pool reached 95%.

## Action items
1. Enable autoscaling for checkout-api.
2. Tell the platform team 24 hours before any campaign.
3. Scale out first; do not restart pods to fix latency.
