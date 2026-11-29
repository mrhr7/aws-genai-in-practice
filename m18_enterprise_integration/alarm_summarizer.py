"""Ops Copilot alarm summarizer: an EventBridge rule sends AlarmRaised events from the legacy monitoring tool here."""
import json

import boto3

bedrock = boto3.client("bedrock-runtime")


def handler(event, context):
    d = event["detail"]
    prompt = (
        f"Alarm from the {event.get('source')} system: {d.get('alarm')} on {d.get('service')}. "
        f"{d.get('metric', 'The metric')} is {d.get('value', 'unknown')}, threshold {d.get('threshold', 'unknown')}. "
        "In two short sentences: what is likely happening, and what should on-call check first?"
    )
    resp = bedrock.converse(
        modelId="amazon.nova-micro-v1:0",
        messages=[{"role": "user", "content": [{"text": prompt}]}],
        inferenceConfig={"maxTokens": 200, "temperature": 0},
    )
    summary = resp["output"]["message"]["content"][0]["text"]
    print(json.dumps({"alarm": d.get("alarm"), "service": d.get("service"), "summary": summary}))
    return {"summary": summary}
