"""Ask the Ops Copilot agent a question, and show each tool call it makes before its answer.

usage: python ask.py "question"
       python ask.py "question" --raw     # every event of the response stream, as JSON

Lines starting with -> are the agent's tool calls, with their arguments.
Lines starting with <- are what the tools sent back.
"""
import json
import subprocess
import sys
import uuid

import boto3

question = sys.argv[1]
raw = "--raw" in sys.argv[2:]
harness_arn = subprocess.run(["terraform", "output", "-raw", "harness_arn"], capture_output=True, text=True,
                             check=True).stdout.strip()

response = boto3.client("bedrock-agentcore").invoke_harness(
    harnessArn=harness_arn,
    runtimeSessionId=str(uuid.uuid4()),   # a new session for every question
    messages=[{"role": "user", "content": [{"text": question}]}],
)

for event in response["stream"]:
    if raw:
        print(json.dumps(event, default=str)[:400])
    elif "contentBlockStart" in event:
        start = event["contentBlockStart"].get("start", {})
        if "toolUse" in start:
            print("-> " + start["toolUse"]["name"].split("___")[-1], end=" ")   # drop the "ops-tools___" prefix
    elif "contentBlockDelta" in event:
        delta = event["contentBlockDelta"]["delta"]
        if "toolUse" in delta:
            print(delta["toolUse"].get("input", ""))
        elif "toolResult" in delta:
            text = "".join(part.get("text", "") for part in delta["toolResult"])
            print("<- " + text[:150])
        elif "text" in delta:
            print(delta["text"], end="", flush=True)
    elif "messageStop" in event and event["messageStop"]["stopReason"] == "end_turn":
        print()
    elif "runtimeClientError" in event or "validationException" in event:
        print("ERROR: " + json.dumps(event))
