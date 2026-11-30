# Runbook: checkout-api high latency

## Symptoms
Checkout takes more than three seconds at the 95th percentile. Customers see a spinning button, and some
abandon the cart. Errors stay low, so this is slowness, not an outage.

## First checks
Compare latency by dependency: payments-api, inventory, and the pricing cache. A cold or flushed pricing cache
is the most common cause after a release. Check the cache hit rate and the inventory service latency.

## Fix
Warm the pricing cache with the warm-up job. If inventory is slow, enable the stale-read fallback flag for
inventory while its team investigates.
