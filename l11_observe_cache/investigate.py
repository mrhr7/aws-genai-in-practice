"""One investigation = three questions about one incident, asked to Ops Copilot with the whole runbook as context.
usage: python investigate.py INC-101 [--cache]"""
import sys
import time

import boto3

MODEL_ID = "amazon.nova-micro-v1:0"
QUESTIONS = [
    "Checkout errors jumped to 140 per minute, five minutes after a payments-api deployment. What first?",
    "We rolled back, but errors haven't dropped after five minutes. What next?",
    "Provider latency is normal, and the writer has 950 connections. What should we do?",
]

investigation, use_cache = sys.argv[1], "--cache" in sys.argv
system = [{"text": "You are Ops Copilot. Answer from this runbook, in at most two sentences.\n\n"
                   + open("runbook.md", encoding="utf-8").read()}]
if use_cache:
    system.append({"cachePoint": {"type": "default"}})   # everything above this point can be cached

bedrock = boto3.client("bedrock-runtime")
totals = {"input": 0, "read from cache": 0, "output": 0}
for n, question in enumerate(QUESTIONS, 1):
    start = time.time()
    response = bedrock.converse(
        modelId=MODEL_ID,
        system=system,
        messages=[{"role": "user", "content": [{"text": question}]}],
        inferenceConfig={"maxTokens": 120, "temperature": 0},
        requestMetadata={"app": "ops-copilot", "investigation": investigation},   # lands in the invocation logs
    )
    ms = round((time.time() - start) * 1000)
    u = response["usage"]
    read, written = u.get("cacheReadInputTokens", 0), u.get("cacheWriteInputTokens", 0)
    tokens = u["inputTokens"] + read + written
    cache = f", {written} written to cache" if written else f", {read} read from cache" if read else ""
    print(f"question {n}: {tokens} input tokens{cache}, {u['outputTokens']} output tokens, {ms} ms")
    totals["input"] += tokens
    totals["read from cache"] += read
    totals["output"] += u["outputTokens"]
print(f"{investigation}: " + ", ".join(f"{v} {k}" for k, v in totals.items()))
