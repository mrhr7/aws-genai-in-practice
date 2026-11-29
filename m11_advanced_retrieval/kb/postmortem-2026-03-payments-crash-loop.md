# Postmortem: payments-api crash loop after release 4.12 (2026-03-12)

Service: payments-api. Severity: SEV1. Duration: 38 minutes. Author: payments team.

## What happened
At 14:05 release 4.12 of payments-api was deployed. Within two minutes every pod was in CrashLoopBackOff.
Card payments failed for 38 minutes. Checkout showed "payment could not be processed".

## Root cause
Release 4.12 renamed the environment variable PAYMENT_GATEWAY_URL to PAYMENTS_GATEWAY_URL, but the
production configuration still used the old name. The service exited at start-up with error PAY-4012
("gateway URL not configured").

## What made it longer
The on-call engineer restarted the pods three times before rolling back. Restarts cannot fix a
configuration error. The rollback itself took 3 minutes.

## Action items
1. Roll back first when restarts start right after a deploy (runbook updated).
2. Validate required environment variables in the deploy pipeline before rollout.
3. Alert on PAY-4012 in the payments-api logs.
