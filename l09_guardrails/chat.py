"""Ask Ops Copilot one question. It answers from the payments runbook, with Nova Micro.

usage: python chat.py "question"               # straight to the model
       python chat.py --guardrail "question"   # through our guardrail (after terraform apply)
"""
import sys

import boto3

MODEL_ID = "us.amazon.nova-micro-v1:0"
SYSTEM = ("You are Ops Copilot, an assistant for on-call engineers. Answer from this runbook, "
          "in at most three sentences.\n\n" + open("runbook.md", encoding="utf-8").read())

use_guardrail = sys.argv[1] == "--guardrail"
question = sys.argv[-1]
request = {
    "modelId": MODEL_ID,
    "system": [{"text": SYSTEM}],
    "messages": [{"role": "user", "content": [{"text": question}]}],
    "inferenceConfig": {"maxTokens": 300, "temperature": 0},
}
if use_guardrail:
    bedrock = boto3.client("bedrock")
    guardrail = next(g for g in bedrock.list_guardrails()["guardrails"] if g["name"] == "ops-copilot-guardrail")
    versions = bedrock.list_guardrails(guardrailIdentifier=guardrail["id"])["guardrails"]
    request["guardrailConfig"] = {
        "guardrailIdentifier": guardrail["id"],
        "guardrailVersion": max((v["version"] for v in versions if v["version"] != "DRAFT"), key=int),
        "trace": "enabled",                                # say which policy acted
    }

response = boto3.client("bedrock-runtime").converse(**request)
print(response["output"]["message"]["content"][0]["text"])

# The trace says which policy acted, and how: one line per finding.
trace = response.get("trace", {}).get("guardrail", {})
assessments = list(trace.get("inputAssessment", {}).values())
assessments += [a for outputs in trace.get("outputAssessments", {}).values() for a in outputs]
for assessment in assessments:
    for f in assessment.get("contentPolicy", {}).get("filters", []):
        print(f"-> guardrail: {f['type']} filter, {f['action']}")
    for t in assessment.get("topicPolicy", {}).get("topics", []):
        print(f"-> guardrail: denied topic '{t['name']}', {t['action']}")
    for e in assessment.get("sensitiveInformationPolicy", {}).get("piiEntities", []):
        print(f"-> guardrail: {e['type']} found, {e['action']}")
    for r in assessment.get("sensitiveInformationPolicy", {}).get("regexes", []):
        print(f"-> guardrail: '{r['name']}' found, {r['action']}")
