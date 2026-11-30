"""Ops Copilot search: embed a question with the same model, and ask S3 Vectors for the closest chunks.

Event: {"question": "...", "service": "payments-api" (optional filter), "top_k": 3}
"""
import json
import os

import boto3

bedrock = boto3.client("bedrock-runtime")
vectors = boto3.client("s3vectors")


def embed(text):
    body = {"inputText": text, "dimensions": int(os.environ["DIMENSIONS"]), "normalize": True}
    resp = bedrock.invoke_model(modelId=os.environ["MODEL_ID"], body=json.dumps(body))
    return json.loads(resp["body"].read())["embedding"]


def handler(event, context):
    query = {
        "vectorBucketName": os.environ["VECTOR_BUCKET"],
        "indexName": os.environ["INDEX_NAME"],
        "queryVector": {"float32": embed(event["question"])},
        "topK": int(event.get("top_k", 3)),
        "returnMetadata": True,
        "returnDistance": True,
    }
    if event.get("service"):   # metadata filter: only this service's documents are ranked
        query["filter"] = {"service": {"$eq": event["service"]}}
    found = vectors.query_vectors(**query)["vectors"]
    return {
        "question": event["question"],
        "filter": query.get("filter"),
        "results": [{
            "distance": round(v["distance"], 3),   # cosine distance: 0 is the same meaning
            "source": v["metadata"]["source"],
            "service": v["metadata"]["service"],
            "text": " ".join(v["metadata"]["text"].split())[:110] + "...",
        } for v in found],
    }
