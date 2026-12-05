"""Send one alarm through the alert-triage flow, the way an application does: through an alias.

usage: python triage.py "alarm text"              # the prod alias
       python triage.py "alarm text" --draft      # the working draft (what the console's test window runs)

The answer streams back as events. We print the output node that answered, PageOut or TicketOut, and its text.
"""
import subprocess
import sys

import boto3
import botocore.exceptions

alarm = sys.argv[1]
draft = "--draft" in sys.argv[2:]
flow_id = subprocess.run(["terraform", "output", "-raw", "flow_id"], capture_output=True, text=True,
                         check=True).stdout.strip()

if draft:
    alias_id = "TSTALIASID"   # the built-in alias of the working draft
else:
    aliases = boto3.client("bedrock-agent").list_flow_aliases(flowIdentifier=flow_id)["flowAliasSummaries"]
    alias = next((a for a in aliases if a["name"] == "prod"), None)
    if alias is None:
        sys.exit("No prod alias yet: create one in the console first.")
    alias_id = alias["id"]

response = boto3.client("bedrock-agent-runtime").invoke_flow(
    flowIdentifier=flow_id,
    flowAliasIdentifier=alias_id,
    inputs=[{"nodeName": "FlowInput", "nodeOutputName": "document", "content": {"document": alarm}}],
)
try:
    for event in response["responseStream"]:
        if "flowOutputEvent" in event:
            out = event["flowOutputEvent"]
            print(f"{out['nodeName']}:\n{out['content']['document'].strip()}")
        elif "flowCompletionEvent" in event:
            print(f"\n({event['flowCompletionEvent']['completionReason']})")
except botocore.exceptions.EventStreamError as e:   # a node failed while the flow was running
    sys.exit(f"FAILED: {e.response['Error']['Message'].split(' (Service:')[0]}")
