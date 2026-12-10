"""The on-call lead's answer. Takes the next approval request from the queue, shows it, and answers it.

usage: python approve.py yes     # approve: the workflow acts on the proposal
       python approve.py no      # reject: the workflow does nothing
"""
import json
import sys

import boto3

answer = sys.argv[1]
sqs, workflows = boto3.client("sqs"), boto3.client("stepfunctions")
queue_url = sqs.get_queue_url(QueueName="ops-copilot-approvals")["QueueUrl"]

messages = sqs.receive_message(QueueUrl=queue_url, WaitTimeSeconds=20).get("Messages", [])
if not messages:
    sys.exit("no approval request is waiting")
request = json.loads(messages[0]["Body"])
print("alarm:   ", request["alarm"])
print("proposal:", json.dumps(request["proposal"]))

if answer == "yes":
    workflows.send_task_success(taskToken=request["token"], output=json.dumps({"approved_by": "on-call lead"}))
    print("approved: the workflow goes on")
else:
    workflows.send_task_failure(taskToken=request["token"], error="Rejected", cause="The on-call lead said no")
    print("rejected: the workflow stops")
sqs.delete_message(QueueUrl=queue_url, ReceiptHandle=messages[0]["ReceiptHandle"])
