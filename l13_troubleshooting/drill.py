"""Four ways to break Ops Copilot. Each drill fails first; with --fix it runs again with the fix.
usage: python drill.py long|short|tool|profile [--fix]"""
import json
import subprocess
import sys

import boto3
from botocore.exceptions import ClientError

drill, fix = sys.argv[1], "--fix" in sys.argv
model = "amazon.nova-micro-v1:0"
context = open("runbook.md", encoding="utf-8").read()
question = "Checkout errors jumped after a payments-api deployment. What first?"
config = {"maxTokens": 300, "temperature": 0}
extra = {}

if drill == "long":        # bug: every old incident report goes in with each question
    context = context if fix else context * 200
elif drill == "short":     # bug: an output limit that is far too small
    config["maxTokens"] = 300 if fix else 12
elif drill == "tool":      # bug: "required" must be a list of names
    schema = {"type": "object", "properties": {"service": {"type": "string"}},
              "required": ["service"] if fix else "service"}
    extra["toolConfig"] = {"tools": [{"toolSpec": {
        "name": "get_service_status", "description": "Current health of one service",
        "inputSchema": {"json": schema}}}]}
    question = "Is payments-api healthy right now?"
elif drill == "profile":   # the US cross-Region inference profile: more throughput than one Region
    model = "us." + model

# Ops Copilot runs as its own role (role.tf), with only the permissions it needs
role_arn = subprocess.run(["terraform", "output", "-raw", "role_arn"], capture_output=True, text=True).stdout
creds = boto3.client("sts").assume_role(RoleArn=role_arn, RoleSessionName="ops-copilot")["Credentials"]
bedrock = boto3.client("bedrock-runtime", aws_access_key_id=creds["AccessKeyId"],
                       aws_secret_access_key=creds["SecretAccessKey"], aws_session_token=creds["SessionToken"])

print(f"{model}, {len(context):,} characters of runbook, maxTokens {config['maxTokens']}")
try:
    response = bedrock.converse(
        modelId=model,
        system=[{"text": "You are Ops Copilot. Answer from this runbook, in at most two sentences.\n\n" + context}],
        messages=[{"role": "user", "content": [{"text": question}]}],
        inferenceConfig=config,
        **extra,
    )
except ClientError as e:
    print(f"{e.response['Error']['Code']}: {e.response['Error']['Message']}")
    sys.exit()

print(f"stopReason: {response['stopReason']}, {response['usage']['outputTokens']} output tokens")
for block in response["output"]["message"]["content"]:
    if "toolUse" in block:
        print(f"tool call: {block['toolUse']['name']} {json.dumps(block['toolUse']['input'])}")
    elif response["stopReason"] != "tool_use":
        print(block["text"])
