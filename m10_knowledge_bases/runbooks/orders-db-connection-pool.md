# Runbook: orders-db connection pool exhausted

Owner: data platform team. Severity: SEV2.

## Symptoms
- Errors "too many connections" or "timeout acquiring connection" in checkout-api or orders-api logs.
- orders-db connection count at its maximum of 500.

## First action
Find the service that holds the most connections:

    dbctl connections orders-db --group-by service

Usually one service leaks connections after a deploy. Roll that service back.

## Do not
Do not raise the connection limit above 500 without the data platform team: the database runs out of memory.
