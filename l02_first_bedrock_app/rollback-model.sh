#!/usr/bin/env bash
# Roll back: deploy the version Terraform manages again, then delete every other version.
# (AppConfig won't delete a configuration profile that still has versions, so destroy needs this too.)
set -euo pipefail
read -r app env profile strategy good < <(terraform output -json appconfig |
  jq -r '[.application, .environment, .profile, .strategy, .version] | @tsv')

deployment=$(aws appconfig start-deployment --application-id "$app" --environment-id "$env" \
  --configuration-profile-id "$profile" --configuration-version "$good" \
  --deployment-strategy-id "$strategy" --query DeploymentNumber --output text)
until [ "$(aws appconfig get-deployment --application-id "$app" --environment-id "$env" \
  --deployment-number "$deployment" --query State --output text)" = COMPLETE ]; do sleep 2; done
echo "AppConfig version $good deployed again"

for v in $(aws appconfig list-hosted-configuration-versions --application-id "$app" \
  --configuration-profile-id "$profile" --query "Items[?VersionNumber != \`$good\`].VersionNumber" --output text); do
  aws appconfig delete-hosted-configuration-version --application-id "$app" \
    --configuration-profile-id "$profile" --version-number "$v"
  echo "deleted version $v"
done
