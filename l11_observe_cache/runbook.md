# Runbook: payments-api

Owner: payments team. Escalation: payments on-call, then the platform on-call, then the engineering manager.
Service tier: tier 1. Customer impact starts within two minutes of an outage, because checkout-api calls
payments-api for every order.

## Architecture

payments-api is a stateless service that runs as 12 tasks on Amazon ECS, behind an Application Load Balancer.
It authorizes card payments with two payment providers, writes each payment to the payments database (Aurora
PostgreSQL, one writer and two readers), and publishes a PaymentAuthorized or PaymentDeclined event to the
orders event bus. checkout-api calls payments-api synchronously with a timeout of 3 seconds. refunds-worker
reads refund requests from a queue and calls payments-api's refund endpoint. All calls between services use
mutual TLS. Configuration comes from AppConfig, and secrets come from Secrets Manager; nothing is baked into
the container image.

## Service level objectives

- Availability: 99.95% of authorization requests succeed, measured over 28 days.
- Latency: 99% of authorization requests finish in under 800 ms.
- Freshness: refunds are processed within 15 minutes of the request.

A burn rate alarm fires when the error budget for 28 days would be gone in less than 2 days. Treat it as a
SEV2. If checkout is failing for most customers, declare a SEV1.

## Dashboards and signals

The payments dashboard shows, from top to bottom: requests per minute, error rate by status code, p50 and p99
latency, provider latency by provider, database connections and replica lag, and queue depth of the refund
queue. Deployments appear as vertical lines. Most incidents show up first as a rise in 5xx errors on the load
balancer, then as a rise in checkout errors, about one minute later.

## Error spike after a deployment

1. Check the error rate of payments-api and of checkout-api on the payments dashboard.
2. If errors started within 15 minutes of a deployment, roll back payments-api to the previous task definition
   with the deployment pipeline's rollback button. Do not edit the service by hand.
3. Watch the error rate for 5 minutes. A rollback takes about 4 minutes to replace all tasks.
4. If errors don't drop, the deployment was not the cause; continue with "Error spike without a deployment".
5. Post an update in #incident-payments every 30 minutes, with the current error rate and the next step.

## Error spike without a deployment

1. Open provider latency by provider. If one provider is slow or failing, switch its traffic weight to 0 in
   AppConfig (profile payments-routing). The other provider can carry all traffic for up to 6 hours.
2. If both providers look healthy, check database connections. More than 900 connections on the writer means
   connection exhaustion; restart the oldest third of the tasks, one third at a time.
3. Check replica lag. Above 30 seconds, reads of recent payments can return stale data; point reads to the
   writer with the feature flag payments-read-from-writer.
4. If none of these explain it, page the platform on-call and keep the incident channel updated.

## Latency rise

A p99 above 800 ms for 10 minutes pages the on-call engineer. Common causes, in order: a slow payment provider,
a long-running database query, and CPU saturation after a traffic spike. For a slow provider, shift traffic as
above. For a slow query, find it in Performance Insights, and ask the database team before you cancel it. For
CPU saturation, scale the service to 24 tasks; autoscaling does the same within 5 minutes, so only act by hand
if latency keeps rising.

## Refund backlog

If the refund queue holds more than 5,000 messages or the oldest message is older than 15 minutes, check the
refunds-worker logs for errors. Throttling by a provider shows as HTTP 429; reduce the worker's concurrency in
AppConfig (profile refunds-worker) from 20 to 10. Never purge the refund queue: every message is a customer's
money.

## Database

Failover of the Aurora writer is automatic and takes about 30 seconds; expect a short error spike. Never run
schema changes during an incident. Never restore a snapshot over the production cluster; restore to a new
cluster and ask the database team. Long transactions block vacuum; report any transaction older than one hour.

## After the incident

Within two working days, write a postmortem with a timeline, the customer impact in minutes and failed
payments, the root cause, and at most five action items with owners. Postmortems are blameless: describe
systems and decisions, not people.
