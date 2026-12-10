#!/usr/bin/env bash
# Point Ops Copilot at another model: a new AppConfig version, deployed at once. The function isn't redeployed.
# usage: ./switch-model.sh <model ID, inference profile ID, or inference profile ARN>
set -euo pipefail
read -r app env profile strategy < <(terraform output -json appconfig |
  jq -r '[.application, .environment, .profile, .strategy] | @tsv')

printf '{"model_id": "%s", "max_tokens": 300, "temperature": 0}' "$1" > /tmp/model.json
version=$(aws appconfig create-hosted-configuration-version --application-id "$app" \
  --configuration-profile-id "$profile" --content-type application/json \
  --content fileb:///tmp/model.json /tmp/version.out --query VersionNumber --output text)
aws appconfig start-deployment --application-id "$app" --environment-id "$env" \
  --configuration-profile-id "$profile" --configuration-version "$version" \
  --deployment-strategy-id "$strategy" > /dev/null
echo "AppConfig version $version deployed: ${1##*/}"
