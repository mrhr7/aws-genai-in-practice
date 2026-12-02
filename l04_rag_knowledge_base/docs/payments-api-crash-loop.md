# Runbook: payments-api crash loop after a deploy

Owner: payments team. Severity: SEV2 by default, SEV1 if card payments fail for more than 5 minutes.

## Symptoms
- payments-api pods restart again and again (CrashLoopBackOff).
- Checkout shows "payment could not be processed".
- The restarts start within minutes of a payments-api deploy.

## First action: roll back
Do not debug in production first. Roll back to the previous release:

    deployctl rollback payments-api --to previous

A rollback normally restores service within 3 minutes.

## Then find the cause
1. Read the logs of the crashing pod: the last 50 lines usually show the error.
2. Compare the configuration of the new release with the previous one. Missing environment variables
   (for example PAYMENT_GATEWAY_URL) are the most common cause.
3. Check that the database migration of the release finished.

## Escalation
If the rollback does not restore service within 10 minutes, page the payments team lead.
