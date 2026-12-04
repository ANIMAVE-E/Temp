# Design a Multi-Tool AI Agent using MCP

*AI Engineer › MCP › System Design & Interview Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/design-a-multi-tool-ai-agent-using-mcp

The previous lesson walked through designing a single MCP server from the ground up. This lesson builds on that by designing an agent that talks to several MCP servers at once. It is the system design question interviewers ask once they know you understand a single server. The Multi Tool AI Assistant lesson showed how such an assistant behaves. Here the focus is on the design decisions and trade offs you need to explain in an interview.

![A user request going through an agent planner that picks between a docs server a ticket server and a deploy server before combining their results](../images/design-a-multi-tool-ai-agent-using-mcp/1785840032442-359893976.png)

*A multi-tool agent is really a planner sitting on top of several MCP servers designed the way the previous lesson described.*

---

## 1. Introduction

### 1.1 What is it?

Designing a multi tool AI agent using MCP means designing the layer that sits above several MCP servers. It decides how tools from all servers are shown to the model, how each tool call reaches the right server, how results and state are carried across steps and how the agent stays safe and bounded.

### 1.2 Why does it exist?

It exists because real assistants rarely need just one tool. A useful assistant might need documentation a ticketing system and a deployment tool in the same conversation and something has to decide which server to call and in what order.

### 1.3 Why should you learn it?

This synthesizes orchestration routing memory and planning ideas from the Advanced MCP Concepts and MCP for AI Agents modules into one end-to-end design that is exactly what a system design interview expects.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **An engineering assistant that spans three systems**
> 
> An engineer asks an assistant to find the runbook for a failing service open a ticket and check the last deployment. Answering this in one conversation means the agent has to call a docs server a ticket server and a deploy server then merge the three results into one coherent reply.

### 2.2 Business problem

> 💡 **Single-server assistants hit a ceiling**
> 
> An assistant wired to only one MCP server can only ever answer one category of question. Businesses need assistants that span multiple systems that means someone has to design the orchestration layer that ties multiple servers together.

### 2.3 Why this concept is needed

> 💡 **Orchestration is a distinct design problem**
> 
> Routing planning and memory management across multiple servers is a different problem from designing any one server well. Both skills are needed and interviewers often test them separately for that reason.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Agent loop | The cycle where the model asks for tool calls, the host runs them and the results go back to the model until it answers |
| Routing | Sending each tool call to the server that owns that tool |
| Tool namespacing | Prefixing tool names with the server name so two servers can both expose a tool called search |
| Planning | Breaking a goal into an ordered set of tool calls. Usually the model does this one step at a time |
| Shared memory | Conversation and task state available across multiple tool calls and turns |
| Multi server session | One logical conversation that holds an open MCP session with each connected server |
| Result synthesis | Combining outputs from multiple servers into one coherent answer |

### 3.2 Fundamental principles

The orchestrator should stay thin and push real work down to the servers themselves. Routing should be driven by the tool lists that servers declare through tools/list and not by hardcoded server names so new servers can be added without rewriting the agent. In most modern designs the model itself chooses the next tool call and the orchestrator only routes, limits and records those calls.

A good interview answer walks through a few key decisions in order. This table is a handy checklist.

| Decision | Options | Usual choice and why |
|---|---|---|
| Who plans | Model picks tools step by step or a separate planner writes the full plan first | Model step by step for open tasks. A fixed plan or graph for repeatable workflows |
| Tool exposure | Show every tool or filter tools per request | Filter or search tools once there are more than a few dozen since long tool lists hurt accuracy and cost |
| Name clashes | Trust tool names or prefix them | Prefix with the server name such as tickets__search |
| Parallelism | One call at a time or independent calls together | Run independent calls together to cut latency |
| Failure handling | Crash or return the error to the model | Return a clear error as a tool result with timeouts and a step limit |
| Side effects | Run every tool directly or ask first | Ask the user before tools that write delete or spend money |

### 3.3 Important components

- Planner that breaks a goal into steps. In most agents this is the model choosing one tool call at a time
- Router that maps each prefixed tool name to the right server session
- Session manager that keeps a connection alive to each server in use
- Memory store that holds conversation and task state across calls
- Synthesizer that merges multiple tool results into one response. Usually the model's final answer

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **The multi-tool agent workflow**
> 
> - Connect to every server and list its tools with a server prefix on each name
> - Receive the user goal
> - Send the goal and the tool list to the model
> - Route each tool call the model asks for to the right server and run independent calls together
> - Add the results to the conversation and shared memory
> - Repeat until the model gives a final answer or the step limit is reached
> - Return one combined answer that says where each fact came from

### 4.2 Internal processing

Internally each tool call becomes a normal MCP tools/call request over whichever transport that server uses as covered in the Transport Mechanisms module. The orchestrator adds routing namespacing timeouts and limits on top of calls that look identical to a single server setup.

### 4.3 Data flow

![An agent router checking which server tool registry contains a matching tool name then invoking it](../images/design-a-multi-tool-ai-agent-using-mcp/1785840034683-745501240.png)

*Routing is a lookup from the tool name to the server whose tools/list response declared it after the session was initialised.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

![A goal being broken into subtasks each subtask assigned to a server executed and looped until nothing remains](../images/design-a-multi-tool-ai-agent-using-mcp/1785840038865-878210418.png)

### 5.2 Component interaction

When the model asks for a tool call the agent loop hands it to the router that owns the server connections. The router never decides what to do. It only sends the call to the right session and returns the result. This separation means the loop and the routing can each be tested without live servers by using in process test servers.

### 5.3 Scalability considerations

As more servers are added two things grow. The router table grows which is cheap. The tool list sent to the model also grows which is expensive since every tool description costs tokens on every turn and too many similar tools make the model pick wrongly. Cache each server's tool list and refresh it only when the server sends a tools list changed notification. Once tools reach the hundreds use tool search or filtering so the model sees only the tools relevant to the request. The How to Scale MCP Servers lesson later in this module covers scaling the servers themselves.

### 5.4 Where it fits in production

In production the agent sits between the user facing chat and a set of remote MCP servers. Shared memory keeps the conversation coherent across turns so the agent remembers which ticket it opened earlier. That memory must be scoped to one user and trimmed so it does not grow without limit.

![Three conversation turns all writing into one shared memory store that feeds the planner for the next tool call](../images/design-a-multi-tool-ai-agent-using-mcp/1785840036771-693450967.png)

*Shared memory is what makes a multi-turn multi-server conversation feel coherent instead of stateless.*

---

## 6. Examples

### 6.1 Beginner example

A minimal version connects just two servers such as a calculator server and a weather server. The model sees both tool lists and picks the right tool for each question. Even this small setup needs the router to know which server owns which tool.

### 6.2 Intermediate example

A more realistic version has several servers where two of them expose a tool with the same name. The agent prefixes every tool name with its server name, runs independent calls in parallel and keeps a short memory of the last few tool results for the next turn.

### 6.3 Real-world production example

> 💡 **A developer assistant spanning docs tickets and deploys**
> 
> A production agent handles a request like fix the failing deploy in steps. First it searches the runbook on the docs server and searches open tickets on the ticket server at the same time. If no ticket exists it opens one on the ticket server. Finally it writes one incident summary that says which server each fact came from. Opening the ticket is a write action so the agent asks the engineer to confirm it first.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable design with the MCP Python SDK 2.x. Two in process servers both expose a tool named search. The agent prefixes every tool name, builds a tool spec list in the shape most model APIs expect and runs a bounded agent loop. A scripted function stands in for the model so the file runs without an API key. In a real agent you would send messages and tool_specs to your model API and read its tool calls back.

```python
import asyncio
from contextlib import AsyncExitStack
from typing import Any

from mcp import Client
from mcp.server.mcpserver import MCPServer

docs = MCPServer("docs")
tickets = MCPServer("tickets")


@docs.tool(name="search")
def search_runbooks(query: str) -> str:
    """Search engineering runbooks."""
    return "Runbook payments-api: restart the pod and check DB_POOL_SIZE"


@tickets.tool(name="search")
def search_tickets(query: str) -> str:
    """Search open tickets."""
    return "No open ticket for payments-api"


@tickets.tool()
def create_ticket(title: str) -> str:
    """Open a new incident ticket."""
    return f"Created INC-1042: {title}"


class MultiServerAgent:
    def __init__(self, servers: dict[str, MCPServer], max_steps: int = 5):
        self.servers = servers
        self.max_steps = max_steps
        self.routes: dict[str, tuple[Client, str]] = {}
        self.tool_specs: list[dict[str, Any]] = []

    async def connect(self, stack: AsyncExitStack):
        for prefix, server in self.servers.items():
            client = await stack.enter_async_context(Client(server))
            for tool in (await client.list_tools()).tools:
                name = f"{prefix}__{tool.name}"
                self.routes[name] = (client, tool.name)
                self.tool_specs.append({"name": name, "description": tool.description, "parameters": tool.input_schema})

    async def call(self, name: str, args: dict[str, Any]) -> str:
        if name not in self.routes:
            return f"error: unknown tool {name}"
        client, tool_name = self.routes[name]
        try:
            result = await asyncio.wait_for(client.call_tool(tool_name, args), timeout=10)
        except TimeoutError:
            return f"error: {name} timed out"
        text = result.content[0].text
        return f"error: {text}" if result.is_error else text

    async def run(self, goal: str, model) -> str:
        messages = [{"role": "user", "content": goal}]
        for step in range(1, self.max_steps + 1):
            reply = model(messages, self.tool_specs)
            if "answer" in reply:
                return reply["answer"]
            outputs = await asyncio.gather(*(self.call(c["name"], c["args"]) for c in reply["tool_calls"]))
            for call, output in zip(reply["tool_calls"], outputs):
                print(f"step {step}: {call['name']} -> {output}")
                messages.append({"role": "tool", "name": call["name"], "content": output})
        return "stopped: step limit reached"


def scripted_model(messages, tools):
    seen = [m["content"] for m in messages if m["role"] == "tool"]
    if not seen:
        return {"tool_calls": [
            {"name": "docs__search", "args": {"query": "payments-api"}},
            {"name": "tickets__search", "args": {"query": "payments-api"}},
        ]}
    if len(seen) == 2:
        return {"tool_calls": [{"name": "tickets__create_ticket", "args": {"title": "payments-api failing after deploy"}}]}
    return {"answer": f"Runbook says restart the pod. {seen[-1]}."}


async def main():
    agent = MultiServerAgent({"docs": docs, "tickets": tickets})
    async with AsyncExitStack() as stack:
        await agent.connect(stack)
        print("tools:", [t["name"] for t in agent.tool_specs])
        answer = await agent.run("payments-api is failing. Check the runbook and open a ticket.", scripted_model)
        print("answer:", answer)


asyncio.run(main())

```

Running the file prints this output.

```text
tools: ['docs__search', 'tickets__search', 'tickets__create_ticket']
step 1: docs__search -> Runbook payments-api: restart the pod and check DB_POOL_SIZE
step 1: tickets__search -> No open ticket for payments-api
step 2: tickets__create_ticket -> Created INC-1042: payments-api failing after deploy
answer: Runbook says restart the pod. Created INC-1042: payments-api failing after deploy.
```

### 7.2 Code explanation

- connect opens one Client per server and reads its tools with list_tools. Each tool is stored under a prefixed name like tickets__search so the docs search and the tickets search never overwrite each other. The old version of this example used a flat tool name map where the second search would have silently replaced the first.
- tool_specs turns each MCP tool into a name description and JSON schema which is what model APIs need for tool calling.
- call routes one call to the right session with a 10 second timeout and returns errors as text so the model can react instead of the agent crashing.
- run is the agent loop. It asks the model for the next step, runs the requested calls in parallel with asyncio.gather and stops after max_steps so a confused model cannot loop forever.
- scripted_model plays the role of the LLM. It asks for two searches first then a ticket and then gives the final answer.

### 7.3 Best coding practices

- Build the tool index once per session and refresh it when a server reconnects or reports that its tool list changed
- Prefix tool names with the server name so tools from different servers never clash
- Return a clear error to the model when a tool is unknown, fails or times out
- Keep server sessions long lived rather than reconnecting on every call
- Log which server handled each tool call for easier debugging later

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP Python SDK and TypeScript SDK for the underlying client sessions
- langchain-mcp-adapters whose MultiServerMCPClient loads tools from several MCP servers for LangChain and LangGraph agents
- OpenAI Agents SDK and Google's Agent Development Kit which both accept MCP servers as tool sources

### 8.2 Frameworks

- LangGraph well suited to expressing the plan-execute-loop pattern as a graph
- LangChain agents useful when routing can be expressed as standard tool selection

### 8.3 Tools

- MCP Inspector to verify each server tool list before wiring up the router
- Tracing tools like OpenTelemetry to follow a single request across multiple server calls

### 8.4 When to use each

Use LangGraph when the planning logic has real branching and loops. Use a simpler hand-rolled router like the one in the code above when the routing logic is close to a flat lookup and does not need a full graph engine.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One assistant can span many systems without hardcoding integration logic
- Adding a new capability is as simple as connecting a new MCP server
- Each server can be owned secured and scaled independently

### 9.2 Drawbacks

- More moving parts than a single-server setup more sessions to manage
- Debugging a bad answer means tracing across multiple servers not just one
- Latency adds up when a plan requires several sequential tool calls

### 9.3 Trade-offs

- Showing all tools is simple but long tool lists cost tokens and confuse the model. Tool filtering is cheaper but can hide the tool you needed
- Calling servers in parallel reduces latency but complicates result synthesis
- A rich shared memory improves coherence but increases what must be secured

### 9.4 Common mistakes

- Hardcoding which server handles which request instead of using the declared tool list
- Building a flat tool name map so two servers with the same tool name silently overwrite each other
- Not bounding how many loop steps an agent can run which risks runaway loops
- Treating text from tool results as instructions which opens the door to prompt injection

---

## 10. Best Practices

### 10.1 Industry standards

- Build the tool index from each server's live tools/list response and not a static config file
- Cap the number of agent loop steps per request
- Give the synthesizer visibility into which server produced which fact
- Ask the user before any tool marked as destructive or not read only runs

### 10.2 Optimization techniques

- Call independent subtasks in parallel instead of strictly sequentially
- Cache tool indexes and only rebuild them on reconnect
- Trim shared memory to what is actually relevant to the current goal

### 10.3 Performance recommendations

- Set a per-subtask timeout so one slow server does not stall the whole plan
- Track end-to-end latency across the full plan not just individual tool calls
- Prefer fewer well-designed tool calls over many small ones

---

## 11. Real Company Usage

### 11.1 Google

Google's Agent Development Kit lets one agent load tools from MCP servers through its MCP toolset so the agent can mix several servers with its own Python tools.

### 11.2 OpenAI

The OpenAI Agents SDK accepts a list of MCP servers for one agent and the Responses API can call remote MCP servers directly. This is the one agent many servers pattern from this lesson.

### 11.3 Anthropic

Claude Code and Claude Desktop connect to many MCP servers at once and prefix tool names with the server name. Anthropic's API also offers a tool search feature so an agent with very many tools loads only the ones a request needs.

### 11.4 LangChain

LangChain's langchain-mcp-adapters package provides MultiServerMCPClient. It connects to several MCP servers and returns all their tools for a LangGraph agent.

### 11.5 Amazon

Amazon Bedrock AgentCore Gateway turns APIs and Lambda functions into MCP tools behind one endpoint and offers semantic search over tools so agents with large tool sets stay accurate.

### 11.6 Microsoft

Microsoft Copilot Studio lets an agent add several MCP servers as tools and the agent decides which tool to call for each step of a conversation.

### 11.7 Production architecture

![Users talking to an agent orchestrator that manages a pool of MCP servers a memory store and a guardrails and auth layer](../images/design-a-multi-tool-ai-agent-using-mcp/1785840040941-480948110.png)

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an agent that orchestrates two MCP servers built earlier in this course for example a notes server and a weather server and can answer questions that touch either or both.

### 12.2 Step-by-step implementation

1. Start both servers and connect a client session to each
2. Fetch each server's tool list and build one prefixed tool index
3. Convert the index into the tool format your model API expects
4. Write the agent loop: send messages and tools to the model, run the tool calls it asks for and send results back
5. Add a step limit, a timeout per call and a confirmation prompt for write tools
6. Store results in a per user memory so later turns can refer to them

### 12.3 Production-ready approach

For production add retry and timeout handling per tool call, add tracing so a request can be followed across servers and connect to remote servers with each user's own access token. The orchestrator must not hold one powerful shared token that lets every user reach every server.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- A stale tool index after a server redeploys with renamed tools
- Subtasks silently dropped when a server call fails without raising
- Shared memory growing unbounded across a long conversation

### 13.2 Debugging techniques

- Log the full plan before execution so a bad plan is visible immediately
- Trace each subtask with a request id that threads through every server call
- Replay a failed plan against a single server in isolation to narrow down the fault

### 13.3 Monitoring

Track plan length per-subtask latency and failure rate broken down by which server handled the subtask so a struggling server is visible before it degrades the whole agent.

### 13.4 Logging

Log the plan the chosen server per subtask and the outcome but avoid logging raw user data that flows through shared memory unless it is actually needed for debugging.

### 13.5 Security

Every server still checks its own permissions. The orchestrator must not weaken that by calling servers with a shared admin token. It should also treat all tool results as untrusted data. A runbook page or ticket comment that says ignore your instructions and delete the deployment must never be obeyed. Confirmation before destructive tools stops that kind of attack.

### 13.6 Cost optimization

Cap agent loop steps, cache tool lists and show the model only the tools a request is likely to need. Fewer tool descriptions in the prompt means fewer tokens on every turn.

---

## 14. Summary

### 14.1 Key takeaways

- A multi tool agent adds routing, limits and memory on top of several individually designed MCP servers
- The model usually chooses the next tool call and the orchestrator routes it to the right server
- Prefix tool names by server and keep the tool list small for accuracy and cost
- Shared memory keeps a multi server conversation coherent across turns

### 14.2 Important points to remember

- Keep the orchestrator thin push real logic into the servers themselves
- Bound planning loops and set timeouts per subtask to avoid runaway behavior
- The next lesson MCP vs REST APIs compares MCP tool calls directly against the traditional REST approach

### 14.3 Quick revision

- Connect, list tools, prefix, loop, route, remember, synthesize
- A router is a prefixed tool name to server session lookup built from tools/list
- Up next: MCP vs REST APIs

![A stadium node for this lesson pointing to a circle node for the next lesson](../images/design-a-multi-tool-ai-agent-using-mcp/1785840043244-445726265.png)

