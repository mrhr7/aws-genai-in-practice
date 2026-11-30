# Postmortem: customers charged twice at checkout, 14 October 2026

## Summary
For 42 minutes, checkout-api retried payment requests that had already succeeded, and 37 customers were
charged twice. All duplicate charges were refunded the same day.

## How we found it
Customer Maria Garcia called support at 14:20 and said her card 4111 1111 1111 1111 was charged twice. Her
email is maria.garcia@example.com and her phone number is +1 206 555 0142. Support escalated to the
checkout on-call engineer, Daniel Kim.

## Root cause
A new retry policy in checkout-api retried on timeouts, but payments-api had already processed those payments.
The payment requests had no idempotency key, so payments-api could not tell a retry from a new payment.

## What we changed
Every payment request now carries an idempotency key, and checkout-api only retries requests that payments-api
rejected. A new alarm fires when one order has more than one successful payment.
