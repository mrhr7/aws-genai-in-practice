# Runbook: rotate the TLS certificate on the edge load balancer

## When
Rotate the certificate at least 30 days before it expires. AWS Certificate Manager renews certificates it
issued, but imported certificates must be replaced by hand.

## Steps
Import the new certificate into AWS Certificate Manager, then add it to the HTTPS listener of the edge load
balancer as the default certificate. Keep the old certificate attached until traffic shows no handshake errors.

## Verify
Check the expiry date the browser shows, and watch the TLS handshake error metric for one hour.
