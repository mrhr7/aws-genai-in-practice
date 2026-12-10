"""Ops Copilot chat: a Strands agent in our own code, hosted on AgentCore Runtime.

Each request carries one prompt. Requests with the same runtime session ID are one conversation.
"""
import os

from bedrock_agentcore.runtime import BedrockAgentCoreApp
from strands import Agent, tool
from strands.models import BedrockModel

from ops_data import DEPLOYMENTS, ERRORS_PER_MINUTE

app = BedrockAgentCoreApp()
MEMORY_ID = os.environ.get("MEMORY_ID")   # set by Terraform when use_memory = true

SYSTEM_PROMPT = """You are Ops Copilot, an assistant for on-call engineers. Investigate one step at a time:
1. Check the error rate of the failing service.
2. If its top error names another service, check that service's error rate too.
3. List all of today's deployments, for every service, and find one that matches when errors started.
Answer follow-up questions from this conversation, without calling tools again.
You can only read data. Answer in at most four short sentences."""


@tool
def get_error_rate(service: str) -> dict:
    """Errors per minute for one service from 14:00 to 14:09, and its most common error message."""
    data = ERRORS_PER_MINUTE.get(service)
    if data is None:
        return {"error": f"unknown service {service!r}", "known_services": sorted(ERRORS_PER_MINUTE)}
    return {"service": service, "top_error": data["top_error"],
            "errors_per_minute": {f"14:0{i}": n for i, n in enumerate(data["counts"])}}


@tool
def list_deployments(service: str = "") -> dict:
    """Today's deployments: time, service, version and who deployed. Leave service empty to list them all."""
    return {"deployments_today": [d for d in DEPLOYMENTS if not service or d["service"] == service]}


agents = {}   # version 1: one agent per session, kept in this process's memory


def agent_for(session_id):
    model = BedrockModel(model_id=os.environ["MODEL_ID"], temperature=0)
    tools = [get_error_rate, list_deployments]

    if MEMORY_ID:   # version 2: the conversation lives in AgentCore Memory, outside this process
        from bedrock_agentcore.memory.integrations.strands.config import AgentCoreMemoryConfig
        from bedrock_agentcore.memory.integrations.strands.session_manager import AgentCoreMemorySessionManager

        config = AgentCoreMemoryConfig(memory_id=MEMORY_ID, session_id=session_id, actor_id="on-call")
        return Agent(model=model, tools=tools, system_prompt=SYSTEM_PROMPT,
                     session_manager=AgentCoreMemorySessionManager(config))

    if session_id not in agents:
        agents[session_id] = Agent(model=model, tools=tools, system_prompt=SYSTEM_PROMPT)
    return agents[session_id]


@app.entrypoint
def invoke(payload, context):
    agent = agent_for(context.session_id)
    before = len(agent.messages)
    answer = agent(payload["prompt"])

    calls = [block["toolUse"] for message in agent.messages[before:] for block in message["content"]
             if "toolUse" in block]
    return {"remembered_messages": before,   # what the agent knew before this question
            "tool_calls": [{"name": c["name"], "input": c["input"]} for c in calls],
            "answer": str(answer).strip()}


if __name__ == "__main__":
    app.run()
