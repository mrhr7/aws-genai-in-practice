"""Quality gate: Ops Copilot answers the golden set with prompt.txt, a judge model scores each answer,
and the build fails if the average score is below the threshold."""
import json
import re
import sys

import boto3
from botocore.config import Config

THRESHOLD = 0.7
# when Bedrock throttles, back off and retry
bedrock = boto3.client("bedrock-runtime", config=Config(retries={"max_attempts": 10, "mode": "adaptive"}))
runbook = open("runbook.md", encoding="utf-8").read()
prompt = open("prompt.txt", encoding="utf-8").read().replace("{runbook}", runbook)   # the new prompt
JUDGE = """Compare a candidate answer with the reference answer to an on-call question.
Score 1 if the candidate recommends the same action as the reference, 0.5 if only part of it,
and 0 if it recommends something else or contradicts it. Reply with the number only.

Question: {q}
Reference answer: {ref}
Candidate answer: {ans}"""


def ask(model, system, text, max_tokens):
    response = bedrock.converse(modelId=model, system=[{"text": system}] if system else [],
                                messages=[{"role": "user", "content": [{"text": text}]}],
                                inferenceConfig={"maxTokens": max_tokens, "temperature": 0})
    return response["output"]["message"]["content"][0]["text"].strip()


scores = []
for n, item in enumerate(json.load(open("golden.json", encoding="utf-8")), 1):
    answer = ask("amazon.nova-micro-v1:0", prompt, item["question"], 200)    # Ops Copilot's model
    verdict = ask("amazon.nova-pro-v1:0", None,                              # the judge
                  JUDGE.format(q=item["question"], ref=item["answer"], ans=answer), 5)
    scores.append(float(re.search(r"[01](\.\d+)?", verdict).group()))
    print(f"question {n}: score {scores[-1]:.1f}  {item['question'][:60]}")

average = sum(scores) / len(scores)
print(f"average score {average:.2f}, threshold {THRESHOLD}")
if average < THRESHOLD:
    sys.exit("GATE FAILED: this prompt is worse than the golden set allows")
print("GATE PASSED")
