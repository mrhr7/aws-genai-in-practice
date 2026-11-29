"""Leftover report: email resources tagged Course=aws-genai whose ExpiresAt tag is in the past.

Every lab tags what it creates with ExpiresAt (an ISO 8601 UTC time). Long-lived guards, like this
lab, have no ExpiresAt and are never reported. The function only reports; deleting stays a decision.
"""
import datetime as dt
import os

import boto3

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
