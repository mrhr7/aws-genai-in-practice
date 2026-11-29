"""Ops Copilot, first Bedrock call: summarize a CloudWatch alarm with the model that AppConfig names.

The model ID isn't in this code. It comes from AWS AppConfig at run time, so switching models is a
configuration change, not a redeploy. (In production, the AWS AppConfig Agent Lambda extension does this
polling and caching for you.)
"""
import json
import os
import time

import boto3

appconfig = boto3.client("appconfigdata")
bedrock = boto3.client("bedrock-runtime")

SYSTEM = (
    "You are Ops Copilot, an assistant for on-call engineers. Summarize the alarm in three short lines: "
    "what is happening, the likely impact, and what to check first. Use only facts from the alarm."
)
POLL_SECONDS = 15
_session = {"token": None, "config": None, "polled": 0.0}


def model_config():
    """The latest model settings: ask AppConfig at most every 15 seconds, and keep the answer in between."""
    s = _session
    if s["token"] is None:
        s["token"] = appconfig.start_configuration_session(
            ApplicationIdentifier=os.environ["APPCONFIG_APPLICATION"],
            EnvironmentIdentifier=os.environ["APPCONFIG_ENVIRONMENT"],
            ConfigurationProfileIdentifier=os.environ["APPCONFIG_PROFILE"],
            RequiredMinimumPollIntervalInSeconds=POLL_SECONDS,
        )["InitialConfigurationToken"]
    if s["config"] is None or time.time() - s["polled"] >= POLL_SECONDS:
        resp = appconfig.get_latest_configuration(ConfigurationToken=s["token"])
        s["token"], s["polled"] = resp["NextPollConfigurationToken"], time.time()
        body = resp["Configuration"].read()
        if body:  # empty means nothing changed since the last poll
            s["config"] = json.loads(body)
    return s["config"]


def handler(event, context):
    cfg = model_config()
    resp = bedrock.converse(
        modelId=cfg["model_id"],
        system=[{"text": SYSTEM}],
        messages=[{"role": "user", "content": [{"text": json.dumps(event["detail"])}]}],
        inferenceConfig={"maxTokens": cfg["max_tokens"], "temperature": cfg["temperature"]},
    )
    return {
        "model": cfg["model_id"].split("/")[-1],
        "summary": resp["output"]["message"]["content"][0]["text"],
        "stop_reason": resp["stopReason"],
        "tokens": resp["usage"],
        "latency_ms": resp["metrics"]["latencyMs"],
    }
