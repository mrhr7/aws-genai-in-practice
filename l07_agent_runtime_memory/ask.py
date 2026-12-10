"""Talk to the Ops Copilot agent on AgentCore Runtime. One session ID is one conversation.

usage: python ask.py <session-id> "question"     # ask, in that session
       python ask.py <session-id> --stop         # stop the session's microVM, as an idle timeout would

Session IDs need at least 33 characters, for example incident-2026-12-06-1405-checkout-api.
The first line of each answer says how many earlier messages of this conversation the agent remembered.
Lines starting with -> are the tool calls the agent made for this answer.
"""
import json
import subprocess
import sys

import boto3

session_id, arg = sys.argv[1], sys.argv[2]
runtime_arn = subprocess.run(["terraform", "output", "-raw", "runtime_arn"], capture_output=True, text=True,
                             check=True).stdout.strip()
client = boto3.client("bedrock-agentcore")

if arg == "--stop":
    client.stop_runtime_session(agentRuntimeArn=runtime_arn, runtimeSessionId=session_id)
    sys.exit(f"stopped session {session_id}")

response = client.invoke_agent_runtime(
    agentRuntimeArn=runtime_arn,
    runtimeSessionId=session_id,              # same session ID, same conversation
    payload=json.dumps({"prompt": arg}),
)
result = json.loads(response["response"].read())
print(f"(remembers {result['remembered_messages']} earlier messages)")
for call in result["tool_calls"]:
    print(f"-> {call['name']} {json.dumps(call['input'])}")
print(result["answer"])
