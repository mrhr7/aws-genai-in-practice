"""Send an alarm to Ops Copilot's API, as a monitoring system would.

usage: python send_alarm.py <name> "alarm text"

The name, plus the time, becomes the workflow execution's name: a name can't be reused for 90 days.
The API uses IAM authorization, so this script signs the request with your AWS credentials (Signature Version 4).
"""
import json
import os
import sys
import urllib.request
from datetime import datetime, timezone

import boto3
from botocore.auth import SigV4Auth
from botocore.awsrequest import AWSRequest

name = f"{sys.argv[1]}-{datetime.now(timezone.utc):%H%M%S}"
alarm = sys.argv[2]
api = next(a for a in boto3.client("apigatewayv2").get_apis()["Items"] if a["Name"] == "ops-copilot-alarms")
url = f"{api['ApiEndpoint']}/alarms"
body = json.dumps({"name": name, "alarm": alarm})

request = AWSRequest(method="POST", url=url, data=body, headers={"Content-Type": "application/json"})
region = os.environ.get("AWS_REGION", "us-east-1")
SigV4Auth(boto3.Session().get_credentials(), "execute-api", region).add_auth(request)   # sign it

signed = urllib.request.Request(url, data=body.encode(), headers=dict(request.headers))
with urllib.request.urlopen(signed) as response:
    print(f"HTTP {response.status}: started execution {name}")
