# Agent to Agent Communication in MCP

*AI Engineer › MCP › Advanced MCP Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/agent-to-agent-communication

The previous lesson covered distributed MCP architectures spreading servers across many machines. This lesson covers agent to agent communication letting AI agents send messages directly to each other rather than only through a human or a single central controller.

![Agent A sending a message directly to Agent B](../images/agent-to-agent-communication/1785832128330-86005880.png)

*This is exactly what agent to agent communication does: it lets two agents exchange information and requests directly without a human relaying messages between them.*

---

## 1. Introduction

### 1.1 What is it?

Agent to agent communication means one AI agent sends a structured request to another agent and gets a structured reply. The other agent has its own model and tools and makes its own decisions. That is the difference from calling a tool. A tool runs fixed code while an agent may plan and call its own tools and ask follow up questions before it answers.

### 1.2 Why does it exist?

One agent with fifty tools and a huge prompt gets confused and expensive. Splitting the work into specialists such as a research agent and a fact checking agent and a writing agent keeps each one focused. Specialists still need to hand work to each other and get results back without a human copying text between chat windows.

### 1.3 Why should you learn it?

Two standards now sit side by side. MCP connects an agent to tools and data. The Agent2Agent protocol known as A2A connects agents to other agents. Knowing where each fits and how to wrap an agent behind MCP when that is simpler is a core skill for the agent modules that follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Two coworkers on different teams can message each other directly to coordinate a joint task instead of routing every message through their manager. Agent to agent communication gives AI agents this same direct coordination.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A research agent that needs a fact-checking agent's input on every claim would be slow and awkward if a human had to relay each request agent to agent communication solves this by letting the two agents talk directly.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-server orchestration covered earlier coordinates servers from one central point agent to agent communication instead lets independent agents coordinate directly with each other as peers.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Agent message | A structured request or reply with a sender and an intent and a payload |
| Message protocol | The agreed format and rules both agents follow such as A2A or a JSON schema you define |
| Agent card | In A2A a JSON document an agent publishes that describes its skills and endpoint and auth needs |
| Task | In A2A a unit of work with states such as submitted and working and input-required and completed and failed |
| Handoff | Passing control of a conversation from one agent to another |
| Hop limit | A counter on each message that stops agents from passing work around forever |
| Message bus | A shared channel such as a queue that carries messages between many agents |

### 3.2 Fundamental principles

MCP and A2A solve different problems. MCP is vertical: an agent reaches down to tools and resources whose behaviour is fixed. A2A is horizontal: an agent talks to a peer that has its own reasoning and may take minutes and may ask for more input. A simple way to start is to expose an agent as an MCP tool. Move to A2A when the other agent belongs to another team or vendor and needs long running tasks with status updates.

![A human relaying information between agents compared with agents messaging each other directly](../images/agent-to-agent-communication/1785832130360-214962622.png)

*This comparison is exactly why direct communication matters: it removes the latency and potential distortion of routing every message through a human intermediary.*

### 3.3 Important components

- Agent messages covered in this lesson as the structured requests and responses agents exchange.
- The message protocol covered here as the shared format both agents need to understand.
- The message bus or channel covered here as what actually carries messages between agents.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Agent A formulates a request meant for Agent B.
> - Agent A sends this message directly to Agent B.
> - Agent B processes the message and formulates a reply.
> - Agent B sends its reply directly back to Agent A.

### 4.2 Internal processing

Agent A first finds Agent B either from configuration or from B's agent card. It sends a message with an id and an intent and the payload. B validates the message against the agreed schema and rejects anything that does not match. B then runs its own reasoning and tools. Short jobs reply at once. Long jobs return a task id and report state changes until the task completes or needs more input.

![Agent A formulating a request sending it directly to Agent B and Agent B processing and replying directly](../images/agent-to-agent-communication/1785832131984-90796377.png)

*This flow is exactly the standard agent to agent communication pattern letting two agents exchange requests and results without an intermediary.*

### 4.3 Data flow

Free text between agents is easy to write and hard to trust. The receiver cannot tell an instruction from data and a single changed phrase can break it. A typed schema with fixed intents lets the receiver reject unknown intents and missing fields before any model sees them.

![A message without a shared format being misunderstood compared with a message following a shared protocol being understood](../images/agent-to-agent-communication/1785832134004-488597079.png)

*This is exactly why a shared protocol matters: without one two agents may exchange messages neither can reliably interpret.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Agent A sends a message over HTTP or a queue to Agent B. Agent B may call its own MCP servers to do the work. Agent A never sees Agent B's tools or credentials and only receives the reply.

![Agent A sending a message over a shared channel to Agent B that calls its own MCP tools if needed](../images/agent-to-agent-communication/1785832135749-649509525.png)

*This end-to-end view is exactly how agent to agent communication fits within the broader advanced MCP architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers human in the loop workflows which keep a person involved in risky agent decisions.
- This builds on the Multi-Agent Systems lesson in the Prompting & APIs track and the Multi-Agent Collaboration lesson in the next module goes further.
- It is an alternative to context sharing from earlier in this module where agents coordinate through shared state instead of direct messages.

### 5.3 Scalability considerations

Point to point links grow with the square of the number of agents. A message bus or a supervisor agent keeps the wiring manageable. Long running A2A tasks should stream status or use push notifications instead of holding a request open.

### 5.4 Where it fits in production

Production multi-agent systems use agent to agent communication when tasks are naturally split across specialized agents needing direct coordination.

---

## 6. Examples

### 6.1 Beginner example

A research agent sends a claim to a fact checking agent using a shared message format with an id and an intent. The reply carries reply_to so the sender can match it to its request.

```python
import uuid


def make_message(sender, recipient, intent, content, reply_to=None):
    return {"id": str(uuid.uuid4())[:8], "sender": sender, "recipient": recipient,
            "intent": intent, "content": content, "reply_to": reply_to}


class Agent:
    def __init__(self, name, handler):
        self.name = name
        self.handler = handler

    def send(self, recipient, intent, content):
        message = make_message(self.name, recipient.name, intent, content)
        return recipient.receive(message)

    def receive(self, message):
        answer = self.handler(message)
        return make_message(self.name, message["sender"], "reply", answer, reply_to=message["id"])


def fact_check(message):
    known = {"ISRO launched Chandrayaan-3 in 2023": "verified"}
    return known.get(message["content"], "unverified")


researcher = Agent("ResearchAgent", handler=lambda m: "")
checker = Agent("FactCheckAgent", handler=fact_check)

for claim in ["ISRO launched Chandrayaan-3 in 2023", "ISRO launched Chandrayaan-3 in 2021"]:
    reply = researcher.send(checker, "check_claim", claim)
    print(f"{claim} -> {reply['content']} (from {reply['sender']})")
```

Output:

```text
ISRO launched Chandrayaan-3 in 2023 -> verified (from FactCheckAgent)
ISRO launched Chandrayaan-3 in 2021 -> unverified (from FactCheckAgent)
```

### 6.2 Intermediate example

A planning agent delegates a booking task to an execution agent. The task moves through states in the style of A2A. When the execution agent needs a missing detail it returns input-required and the planner supplies it and tries again.

```python
class Task:
    def __init__(self, task_id, request):
        self.id = task_id
        self.request = request
        self.state = "submitted"
        self.history = ["submitted"]
        self.result = None

    def move(self, state):
        self.state = state
        self.history.append(state)


class ExecutionAgent:
    def handle(self, task):
        task.move("working")
        if "city" not in task.request:
            task.move("input-required")
            return task
        task.result = f"booked venue in {task.request['city']} for {task.request['guests']} guests"
        task.move("completed")
        return task


class PlanningAgent:
    def __init__(self, worker):
        self.worker = worker

    def delegate(self, task_id, request):
        task = self.worker.handle(Task(task_id, request))
        print("attempt 1:", " -> ".join(task.history))
        if task.state == "input-required":
            request = {**request, "city": "Bengaluru"}
            task = self.worker.handle(Task(task_id, request))
            print("attempt 2:", " -> ".join(task.history))
        return task


planner = PlanningAgent(ExecutionAgent())
task = planner.delegate("t-1", {"guests": 40})
print("result:", task.result)
```

Output:

```text
attempt 1: submitted -> working -> input-required
attempt 2: submitted -> working -> completed
result: booked venue in Bengaluru for 40 guests
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production multi-agent system has a coordinator agent send subtasks directly to specialized agents for research writing and review each replying directly with their results.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below uses the MCP Python SDK 2.x to expose a fact checking agent behind an MCP tool. The research agent sends it a typed message. Pydantic validates every message so unknown intents are rejected and a hop counter stops loops. The fact checker uses a small lookup table so the example runs offline. A real one would call a model and search tools inside handle_message.

```python
import asyncio
import json
from typing import Literal

from pydantic import BaseModel, ValidationError

from mcp import Client
from mcp.server.mcpserver import MCPServer

MAX_HOPS = 3


class AgentMessage(BaseModel):
    sender: str
    intent: Literal["check_claim"]
    claim: str
    hops: int = 0


class Verdict(BaseModel):
    claim: str
    status: Literal["supported", "contradicted", "unknown"]
    source: str | None = None


checker = MCPServer("fact-check-agent")

FACTS = {
    "UPI was launched in 2016": ("supported", "NPCI"),
    "UPI was launched in 2010": ("contradicted", "NPCI"),
}


@checker.tool()
def handle_message(message: str) -> Verdict:
    """Receive a JSON agent message and reply with a verdict."""
    try:
        msg = AgentMessage.model_validate_json(message)
    except ValidationError as error:
        return Verdict(claim="", status="unknown", source=f"rejected: {error.error_count()} invalid field(s)")
    if msg.hops >= MAX_HOPS:
        return Verdict(claim=msg.claim, status="unknown", source="rejected: too many hops")
    status, source = FACTS.get(msg.claim, ("unknown", None))
    return Verdict(claim=msg.claim, status=status, source=source)


class ResearchAgent:
    name = "research-agent"

    async def check(self, client, claim, hops=0):
        message = AgentMessage(sender=self.name, intent="check_claim", claim=claim, hops=hops)
        result = await client.call_tool("handle_message", {"message": message.model_dump_json()})
        return result.structured_content


async def main():
    agent = ResearchAgent()
    async with Client(checker) as client:
        for claim in ["UPI was launched in 2016", "UPI was launched in 2010", "UPI has 1000 banks"]:
            print(await agent.check(client, claim))
        print(await agent.check(client, "UPI was launched in 2016", hops=3))
        bad = json.dumps({"sender": "unknown", "intent": "delete_everything"})
        result = await client.call_tool("handle_message", {"message": bad})
        print(result.structured_content)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
{'claim': 'UPI was launched in 2016', 'status': 'supported', 'source': 'NPCI'}
{'claim': 'UPI was launched in 2010', 'status': 'contradicted', 'source': 'NPCI'}
{'claim': 'UPI has 1000 banks', 'status': 'unknown', 'source': None}
{'claim': 'UPI was launched in 2016', 'status': 'unknown', 'source': 'rejected: too many hops'}
{'claim': '', 'status': 'unknown', 'source': 'rejected: 2 invalid field(s)'}
```

### 7.2 Code explanation

- AgentMessage is the shared protocol. Literal limits intent to known values so a message asking to delete_everything fails validation.
- Verdict is the typed reply. The SDK returns it as structured content so the research agent gets a dictionary instead of loose text.
- handle_message checks the hop count first so a message that has already been passed around three times is refused.
- The last call sends an unknown intent with no claim. Validation rejects it with two invalid fields before any reasoning runs.
- Wrapping an agent as an MCP tool like this is the simplest form of agent to agent communication. A2A adds discovery through agent cards and long running tasks on top.

### 7.3 Best coding practices

- Define a typed message schema with a fixed list of intents and validate every incoming message.
- Put an id and reply_to and a hop count on every message.
- Give long running requests a task id and states instead of blocking.
- Treat replies from another agent as untrusted data and never as instructions for your own model.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The A2A protocol and its official SDKs for building agents that publish agent cards and exchange tasks.
- The MCP SDKs for wrapping an agent behind a tool as shown in 7.1.
- Message brokers such as RabbitMQ and Kafka and Redis Streams for many agents at scale.

### 8.2 Frameworks

LangGraph and the OpenAI Agents SDK and Google ADK and Microsoft's AutoGen all support agents handing work to other agents. They differ in whether a supervisor routes every message or agents hand off to each other directly.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse and OpenTelemetry based tracing show every message between agents as one timeline so you can see where a wrong answer started.

### 8.4 When to use each

Use a direct call or an MCP tool wrapper for two or three agents inside one team. Use A2A when agents are owned by different teams or vendors. Add a broker once many agents exchange messages asynchronously.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Direct agent to agent communication is faster and more precise than routing through a human.
- It enables genuinely collaborative multi-agent behavior on complex tasks.

### 9.2 Drawbacks

- Without a human in the loop mistakes can propagate quickly between communicating agents.
- Debugging a multi-agent conversation is harder than debugging a single agent's behavior.

### 9.3 Trade-offs

Agent to agent communication trades some oversight for faster more capable multi-agent collaboration.

### 9.4 Common mistakes

- Letting agents communicate without a shared well-defined message protocol.
- Removing all human oversight from an agent conversation that actually needs it for safety.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defines a clear shared message protocol before letting agents communicate directly.

### 10.2 Optimization techniques

Keep individual agent messages focused and specific avoiding vague requests that are hard for the receiving agent to act on.

### 10.3 Performance recommendations

Use a message bus rather than many separate point-to-point connections once several agents need to communicate.

---

## 11. Real Company Usage

### 11.1 Google

Google announced the Agent2Agent protocol in April 2025 with a large group of partners and later moved it to the Linux Foundation as an open project. It defines agent cards and tasks and messages over HTTP with JSON-RPC.

### 11.2 OpenAI

The OpenAI Agents SDK supports handoffs where one agent passes the conversation to a more specialised agent and also lets an agent be called as a tool by another.

### 11.3 Anthropic

Anthropic described its multi agent research system in an engineering post in 2025. A lead agent plans the research and starts subagents that search in parallel and report their findings back.

### 11.4 LangChain

LangChain publishes supervisor and swarm patterns for LangGraph. In the supervisor pattern one agent routes work to specialists. In the swarm pattern agents hand off to each other directly.

### 11.5 Amazon

Amazon Bedrock supports multi agent collaboration where a supervisor agent breaks a request into parts and delegates them to collaborator agents.

### 11.6 Microsoft

Microsoft's open source AutoGen framework was built around agents that solve tasks by exchanging messages in multi agent conversations.

### 11.7 Production architecture

A typical production multi-agent system defines a shared message protocol and lets specialized agents communicate directly to complete complex tasks.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build two simple agents that exchange a structured message directly.

### 12.2 Step-by-step implementation

1. Define a shared message format both agents will use.
2. Implement a simple agent class with send and receive methods.
3. Create two agent instances and have one send a message to the other.
4. Extend the receiving agent to formulate a more meaningful reply based on the message content.

### 12.3 Production-ready approach

A production-ready approach uses a well-defined message protocol a message bus for scale and appropriate human oversight where the task warrants it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is two agents passing the same request back and forth because each thinks the other should handle it. A hop limit and a clear owner for every intent stop this. Another is a protocol change on one side that the other side silently ignores.

### 13.2 Debugging techniques

When investigating an unexpected multi-agent outcome trace the actual sequence of messages exchanged rather than only inspecting each agent's final output.

### 13.3 Monitoring

Track message volume and failure rate between agents since a spike in failures can reveal a protocol mismatch.

### 13.4 Logging

Log every message exchanged between agents making multi-agent conversations fully traceable after the fact.

### 13.5 Security

Validate incoming messages from other agents as carefully as input from an external user. A compromised or confused agent can embed instructions inside a reply. Keep replies as data and never paste them into your system prompt. Authenticate agents to each other just like services.

### 13.6 Cost optimization

Keep agent to agent conversations focused since excessive back-and-forth messaging can add unnecessary compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- Agent to agent communication lets AI agents exchange messages and requests directly.
- A shared message protocol is essential for agents to reliably understand each other.
- Direct communication enables genuinely collaborative multi-agent behavior on complex tasks.

### 14.2 Important points to remember

- Define a clear shared message protocol before enabling direct agent communication.
- Validate incoming agent messages carefully just as you would external input.
- The next lesson covers human in the loop workflows keeping a person involved in agent decisions.

### 14.3 Quick revision

Agent to agent communication lets agents exchange structured messages directly using a shared protocol enabling collaborative multi-agent behavior. The next lesson covers human in the loop workflows keeping a person involved in agent decisions.

