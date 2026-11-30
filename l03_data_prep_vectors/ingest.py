"""Ops Copilot ingest: validate, extract, redact, chunk, embed and store every document in the bucket.

1. Validate   every document needs service and team metadata, a known file type, and enough text
2. Extract    Markdown is read as is; PDFs go through Amazon Bedrock Data Automation
3. Redact     postmortems pass through Amazon Comprehend, which finds personal data to mask
4. Chunk      one section per chunk, split again above about 700 characters
5. Embed      Amazon Titan Text Embeddings V2 turns each chunk into a vector
6. Store      Amazon S3 Vectors keeps the vector, its metadata, and the chunk's text
"""
import json
import os
import time
from collections import Counter

import boto3

s3 = boto3.client("s3")
bda = boto3.client("bedrock-data-automation-runtime")
comprehend = boto3.client("comprehend")
bedrock = boto3.client("bedrock-runtime")
vectors = boto3.client("s3vectors")

BUCKET = os.environ["DOCS_BUCKET"]
DIMENSIONS = int(os.environ["DIMENSIONS"])
CHUNK_CHARS = 700
KEEP = {"DATE_TIME"}   # personal data types we don't mask


def validate(key, meta, text):
    """Reasons to reject a document, or an empty list."""
    problems = []
    missing = [k for k in ("service", "team") if not meta.get(k)]
    if missing:
        problems.append("missing metadata: " + ", ".join(missing))
    if len(text.strip()) < 100:
        problems.append("too little text")
    return problems


def extract_pdf(key):
    """Bedrock Data Automation reads the PDF and writes Markdown to S3. It runs asynchronously, so we poll."""
    job = bda.invoke_data_automation_async(
        inputConfiguration={"s3Uri": f"s3://{BUCKET}/{key}"},
        outputConfiguration={"s3Uri": f"s3://{BUCKET}/bda-output/{key}"},
        dataAutomationConfiguration={"dataAutomationProjectArn": os.environ["BDA_PROJECT_ARN"], "stage": "LIVE"},
        dataAutomationProfileArn=os.environ["BDA_PROFILE_ARN"],
    )
    for _ in range(100):
        status = bda.get_data_automation_status(invocationArn=job["invocationArn"])
        if status["status"] not in ("Created", "InProgress"):
            break
        time.sleep(3)
    if status["status"] != "Success":
        raise RuntimeError(f"Data Automation {status['status']}: {status.get('errorMessage', '')}")
    # job_metadata.json points to the standard output, a result.json with the document's Markdown
    meta = read_json(status["outputConfiguration"]["s3Uri"])
    result = read_json(meta["output_metadata"][0]["segment_metadata"][0]["standard_output_path"])
    pages = result.get("pages") or []
    text = (result.get("document") or {}).get("representation", {}).get("markdown") or "\n\n".join(
        p.get("representation", {}).get("markdown", "") for p in pages)
    return text, len(pages)


def read_json(uri):
    bucket, _, key = uri.removeprefix("s3://").partition("/")
    return json.loads(s3.get_object(Bucket=bucket, Key=key)["Body"].read())


def redact(text):
    """Replace each piece of personal data Comprehend finds with its type, for example [EMAIL].
    Dates and times are kept: a postmortem's timeline is what we want to search."""
    found = [e for e in comprehend.detect_pii_entities(Text=text, LanguageCode="en")["Entities"]
             if e["Type"] not in KEEP]
    for e in sorted(found, key=lambda e: e["BeginOffset"], reverse=True):   # from the end, so offsets stay valid
        text = text[:e["BeginOffset"]] + f"[{e['Type']}]" + text[e["EndOffset"]:]
    return text, Counter(e["Type"] for e in found)


def chunk(text):
    """One chunk per section: a new heading starts a new chunk, and a long section is split at about
    CHUNK_CHARS. A heading is never left alone; it stays with the paragraph after it."""
    out, cur = [], ""
    for para in [p.strip() for p in text.split("\n\n") if p.strip()]:
        heading_only = cur.startswith("#") and "\n" not in cur
        if cur and not heading_only and (para.startswith("#") or len(cur) + len(para) > CHUNK_CHARS):
            out.append(cur)
            cur = ""
        cur = f"{cur}\n\n{para}".strip()
    return out + ([cur] if cur else [])


def embed(text):
    body = {"inputText": text, "dimensions": DIMENSIONS, "normalize": True}
    resp = bedrock.invoke_model(modelId=os.environ["MODEL_ID"], body=json.dumps(body))
    return json.loads(resp["body"].read())["embedding"]


def handler(event, context):
    keys = [o["Key"] for o in s3.list_objects_v2(Bucket=BUCKET).get("Contents", [])
            if o["Key"].startswith(("runbooks/", "postmortems/"))]
    accepted, rejected, pii_total, batch = [], [], Counter(), []
    for key in keys:
        if not key.endswith((".md", ".pdf")):
            rejected.append({"doc": key, "reason": "unsupported file type"})
            continue
        meta = s3.head_object(Bucket=BUCKET, Key=key)["Metadata"]
        if key.endswith(".pdf"):
            text, pages = extract_pdf(key)
            via = f"Data Automation, {pages} pages"
        else:
            text, via = s3.get_object(Bucket=BUCKET, Key=key)["Body"].read().decode(), "text"
        problems = validate(key, meta, text)
        if problems:
            print(f"REJECT  {key}: {'; '.join(problems)}")
            rejected.append({"doc": key, "reason": "; ".join(problems)})
            continue
        pii = Counter()
        if key.startswith("postmortems/"):
            text, pii = redact(text)
            pii_total += pii
            s3.put_object(Bucket=BUCKET, Key=f"clean/{key}.md", Body=text.encode())
        pieces = chunk(text)
        for i, piece in enumerate(pieces):
            batch.append({
                "key": f"{key}#{i}",
                "data": {"float32": embed(piece)},
                "metadata": {"service": meta["service"], "team": meta["team"], "type": key.split("/")[0],
                             "source": key, "text": piece},
            })
        print(f"ACCEPT  {key}: {via}, {sum(pii.values())} personal data items masked, {len(pieces)} chunks")
        accepted.append({"doc": key, "via": via, "pii_masked": sum(pii.values()), "chunks": len(pieces)})
    for i in range(0, len(batch), 100):
        vectors.put_vectors(vectorBucketName=os.environ["VECTOR_BUCKET"], indexName=os.environ["INDEX_NAME"],
                            vectors=batch[i:i + 100])
    print(f"STORED  {len(batch)} vectors of {DIMENSIONS} dimensions")
    return {"accepted": accepted, "rejected": rejected, "pii_masked": dict(pii_total),
            "vectors_written": len(batch), "dimensions": DIMENSIONS}
