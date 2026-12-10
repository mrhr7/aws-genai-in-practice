# Runbook: payments-api

Owner: payments team. On call this week: Dana Lee, phone +1 206 555 0143, email dana.lee@example.com.

## Error spike after a deployment
1. Check the error rate of payments-api and of checkout-api.
2. If errors started with a deployment, roll back payments-api to the previous version.
3. Post an update in #incident-payments every 30 minutes.

## Database
Host payments-db.internal, user payments_admin, emergency access token pgtok-7f3a9c2e1b4d.
Never run schema changes during an incident.
