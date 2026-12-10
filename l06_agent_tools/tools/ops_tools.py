"""Ops Copilot's read-only tools, behind AgentCore Gateway.

The gateway calls this one Lambda function for both tools. The event holds the tool's arguments, and the
context says which tool was called, as "<target name>___<tool name>".

The data is a fixed snapshot of a small platform during an incident at 14:05, so every run tells the same
story. In a real system, these functions would read CloudWatch metrics and your deployment history, and
they would still only read.
"""
import json

ERRORS_PER_MINUTE = {   # 14:00 to 14:09
    "checkout-api": {"counts": [2, 3, 2, 4, 3, 41, 87, 120, 133, 128],
                     "top_error": "PaymentGatewayTimeout calling payments-api"},
    "payments-api": {"counts": [0, 1, 0, 0, 1, 64, 70, 71, 69, 72],
                     "top_error": "Process exited at start-up: missing setting PAYMENTS_GATEWAY_URL"},
    "search-api":   {"counts": [1, 0, 2, 1, 1, 2, 1, 0, 1, 2],
                     "top_error": "none"},
}

DEPLOYMENTS = [
    {"time": "13:20", "service": "search-api", "version": "2.8.1", "by": "ci-pipeline"},
    {"time": "14:05", "service": "payments-api", "version": "4.12", "by": "ci-pipeline"},
    {"time": "11:42", "service": "checkout-api", "version": "7.3.0", "by": "ci-pipeline"},
]


def get_error_rate(args):
    service = args.get("service", "")
    if service not in ERRORS_PER_MINUTE:
        return {"error": f"unknown service {service!r}", "known_services": sorted(ERRORS_PER_MINUTE)}
    data = ERRORS_PER_MINUTE[service]
    return {
        "service": service,
        "errors_per_minute": {f"14:0{i}": n for i, n in enumerate(data["counts"])},
        "top_error": data["top_error"],
    }


def list_deployments(args):
    service = args.get("service")
    rows = [d for d in DEPLOYMENTS if not service or d["service"] == service]
    return {"deployments_today": sorted(rows, key=lambda d: d["time"])}


TOOLS = {"get_error_rate": get_error_rate, "list_deployments": list_deployments}


def handler(event, context):
    name = context.client_context.custom["bedrockAgentCoreToolName"].split("___")[-1]
    result = TOOLS[name](event)
    print(json.dumps({"tool": name, "args": event}))   # one log line per call, for the audit trail
    return result
