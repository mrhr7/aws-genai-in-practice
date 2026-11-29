# Runbook: rotate the TLS certificate on the public load balancer

Owner: platform team. Planned change, not an incident.

## When
Certificates are renewed automatically 30 days before expiry. Rotate manually only if an alert
"certificate expires in 7 days" fires.

## Steps
1. Request a new certificate in AWS Certificate Manager for shop.example.com.
2. Validate it with DNS.
3. Add it to the HTTPS listener of the public load balancer, then remove the old one.

Rotation causes no downtime.
