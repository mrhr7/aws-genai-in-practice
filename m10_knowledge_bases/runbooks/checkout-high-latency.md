# Runbook: checkout-api high latency

Owner: checkout team. Severity: SEV3 if p99 latency is under 2 seconds, SEV2 above 2 seconds.

## Symptoms
- p99 latency of checkout-api above 1 second for 10 minutes.
- Error rate stays low (under 1%).

## Checks
1. Look at the database connection pool: if it is above 90% in use, see the runbook
   "orders-db connection pool exhausted".
2. Check the latency of payments-api; checkout calls it on every order.
3. Check whether a marketing campaign started; traffic can double within minutes.

## Mitigation
Scale checkout-api out by 50%:

    deployctl scale checkout-api --replicas +50%

Scaling takes about 4 minutes. Do not restart pods to fix latency: restarts make it worse.
