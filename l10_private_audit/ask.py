"""Ops Copilot's ask function: one question in, one answer out, from inside a private subnet."""
import boto3

bedrock = boto3.client("bedrock-runtime")


def handler(event, context):
    model = event.get("model", "amazon.nova-micro-v1:0")
    print(f"question for {model}: {event['question']}")
    response = bedrock.converse(
        modelId=model,
        messages=[{"role": "user", "content": [{"text": event["question"]}]}],
        inferenceConfig={"maxTokens": 120, "temperature": 0},
    )
    answer = response["output"]["message"]["content"][0]["text"]
    print(f"answer: {answer}")
    return {"model": model, "answer": answer}
