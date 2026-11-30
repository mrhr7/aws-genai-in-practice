"""Leftover report: email resources tagged Course=aws-genai whose ExpiresAt tag is in the past.

Every lab tags what it creates with ExpiresAt (an ISO 8601 UTC time). Long-lived guards, like this
lab, have no ExpiresAt and are never reported. The function only reports; deleting stays a decision.

AWS AppConfig deployments are skipped: a deployment is a history record of an environment, not something
that runs or bills, and AppConfig has no API to delete one. After its application is deleted, the tag
index can still list it for a long time, which would report the same harmless entry every day.
"""
import datetime as dt
import os
import re

import boto3

# arn:aws:appconfig:<region>:<account>:application/<id>/environment/<id>/deployment/<number>
APPCONFIG_DEPLOYMENT = re.compile(r"^arn:aws[\w-]*:appconfig:[^:]*:[^:]*:application/[^/]+/environment/[^/]+/deployment/")

tagging = boto3.client("resourcegroupstaggingapi")
sns = boto3.client("sns")


def handler(event, context):
    now = dt.datetime.now(dt.timezone.utc)
    expired = []
    pages = tagging.get_paginator("get_resources").paginate(
        TagFilters=[{"Key": os.environ["TAG_KEY"], "Values": [os.environ["TAG_VALUE"]]}]
    )
    for page in pages:
        for res in page["ResourceTagMappingList"]:
            if APPCONFIG_DEPLOYMENT.match(res["ResourceARN"]):
                continue
            tags = {t["Key"]: t["Value"] for t in res.get("Tags", [])}
            stamp = tags.get("ExpiresAt")
            if not stamp:
                continue
            try:
                when = dt.datetime.fromisoformat(stamp.replace("Z", "+00:00"))
            except ValueError:
                expired.append(f"{res['ResourceARN']}  (unreadable ExpiresAt: {stamp})")
                continue
            if when < now:
                expired.append(f"{res['ResourceARN']}  (lab {tags.get('Lab', '?')}, expired {stamp})")

    if expired:
        sns.publish(
            TopicArn=os.environ["TOPIC_ARN"],
            Subject=f"aws-genai: {len(expired)} leftover resource(s)",
            Message="Still running after their ExpiresAt time:\n\n" + "\n".join(expired),
        )
    return {"expired": len(expired)}
