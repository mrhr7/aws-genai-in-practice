"""Leftover report: email resources tagged Course=aws-genai whose ExpiresAt tag is in the past.

Every lab tags what it creates with ExpiresAt (an ISO 8601 UTC time). Long-lived guards, like this
lab, have no ExpiresAt and are never reported. The function only reports; deleting stays a decision.

The tag index (Resource Groups Tagging API) can keep listing a resource for weeks after it was deleted.
So before reporting a Bedrock prompt, flow or AgentCore harness, the function asks that service whether
it still exists, and leaves it out if the service says it doesn't. Any other answer, such as an error
or a resource type it can't check, keeps the resource in the report: a false alarm is better than a
missed leftover.

AWS AppConfig deployments are skipped: a deployment is a history record of an environment, not something
that runs or bills, and AppConfig has no API to delete one.
"""
import datetime as dt
import os
import re

import boto3
from botocore.exceptions import ClientError

# arn:aws:appconfig:<region>:<account>:application/<id>/environment/<id>/deployment/<number>
APPCONFIG_DEPLOYMENT = re.compile(r"^arn:aws[\w-]*:appconfig:[^:]*:[^:]*:application/[^/]+/environment/[^/]+/deployment/")
# arn:aws:<service>:<region>:<account>:<type>/<id>
ARN = re.compile(r"^arn:aws[\w-]*:(?P<service>[^:]+):(?P<region>[^:]*):[^:]*:(?P<type>[^/]+)/(?P<id>[^/]+)$")

# (service in the ARN, resource type) -> (boto3 client, operation, parameter that takes the id)
CHECKS = {
    ("bedrock", "prompt"): ("bedrock-agent", "get_prompt", "promptIdentifier"),
    ("bedrock", "flow"): ("bedrock-agent", "get_flow", "flowIdentifier"),
    ("bedrock-agentcore", "harness"): ("bedrock-agentcore-control", "get_harness", "harnessId"),
}

tagging = boto3.client("resourcegroupstaggingapi")
sns = boto3.client("sns")
_clients = {}


def still_exists(arn):
    """False only when the resource's own service says it is gone; True otherwise."""
    m = ARN.match(arn)
    check = m and CHECKS.get((m["service"], m["type"]))
    if not check:
        return True
    client_name, operation, param = check
    try:
        key = (client_name, m["region"])
        if key not in _clients:
            _clients[key] = boto3.client(client_name, region_name=m["region"] or None)
        getattr(_clients[key], operation)(**{param: m["id"]})
    except ClientError as err:
        return err.response["Error"]["Code"] != "ResourceNotFoundException"
    except Exception:  # an older boto3 without this operation, for example: keep it in the report
        return True
    return True


def find_expired(now=None):
    now = now or dt.datetime.now(dt.timezone.utc)
    expired = []
    pages = tagging.get_paginator("get_resources").paginate(
        TagFilters=[{"Key": os.environ["TAG_KEY"], "Values": [os.environ["TAG_VALUE"]]}]
    )
    for page in pages:
        for res in page["ResourceTagMappingList"]:
            arn = res["ResourceARN"]
            if APPCONFIG_DEPLOYMENT.match(arn):
                continue
            tags = {t["Key"]: t["Value"] for t in res.get("Tags", [])}
            stamp = tags.get("ExpiresAt")
            if not stamp:
                continue
            try:
                when = dt.datetime.fromisoformat(stamp.replace("Z", "+00:00"))
            except ValueError:
                expired.append(f"{arn}  (unreadable ExpiresAt: {stamp})")
                continue
            if when < now and still_exists(arn):
                expired.append(f"{arn}  (lab {tags.get('Lab', '?')}, expired {stamp})")
    return expired


def handler(event, context):
    expired = find_expired()
    if expired:
        sns.publish(
            TopicArn=os.environ["TOPIC_ARN"],
            Subject=f"aws-genai: {len(expired)} leftover resource(s)",
            Message="Still running after their ExpiresAt time:\n\n" + "\n".join(expired),
        )
    return {"expired": len(expired)}
