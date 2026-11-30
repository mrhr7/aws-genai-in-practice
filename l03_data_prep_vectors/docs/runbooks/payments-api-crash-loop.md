# Runbook: payments-api crash loop after a deploy

## Symptoms
The payments-api pods restart again and again within minutes of a deploy. The service won't start, and the
checkout page shows "payment unavailable". Kubernetes reports CrashLoopBackOff.

## First checks
Look at the deploy that just finished: the image tag, the config map version, and the feature flags it
changed. Read the last 50 lines of the pod log. Most crash loops after a deploy are a missing environment
variable, a bad secret reference, or a database migration that did not run.

## Fix
Roll back to the previous image tag with the deploy pipeline, not by hand. If the rollback starts cleanly, the
new release is the cause: open a ticket for the owning team with the pod log attached.

## Escalate
If the rollback also crash loops, page the payments on-call lead and check the payments database first.
