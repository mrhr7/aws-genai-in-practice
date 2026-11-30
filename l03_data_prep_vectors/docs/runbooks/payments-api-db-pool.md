# Runbook: payments-api database connection pool exhausted

## Symptoms
Requests to payments-api slow down, then fail with "timeout acquiring connection". The service is running, but
it can't reach the database fast enough. Latency rises before errors do.

## First checks
Check the pool metrics: active connections at the maximum and a growing wait queue. Look for a long-running
query or a lock in the payments database. A new batch job often holds connections for minutes.

## Fix
Stop the batch job, or move it to the reporting replica. Raise the pool size only after the cause is known,
because a bigger pool can overload the database.
