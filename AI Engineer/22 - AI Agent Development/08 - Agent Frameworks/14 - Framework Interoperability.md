# Framework Interoperability

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-framework-interoperability

Larger companies rarely stay on one framework. One team picks LangGraph for a long running order flow. Another picks the OpenAI Agents SDK for a quick chat helper. A partner company may use something else entirely. Trouble starts when each team writes its own copy of the same business logic inside its own framework. The copies drift apart and customers see different answers. Interoperability means letting agents built in different frameworks share tools and logic and even call each other.

![A shared core with shipping_quote and the business rules feeds thin wrappers. A LangGraph node and an OpenAI Agents SDK function tool and a Microsoft Agent Framework tool and a CrewAI tool all call it. An MCP server exposes it to any client](../images/aad-framework-interoperability/overview.png)

*One shared core. Thin wrappers for each framework and an MCP server for outside callers.*

This lesson shows three ways to make frameworks work together. First you keep business logic in a shared core with thin wrappers for each framework. Next you expose tools through the Model Context Protocol so any agent can use them. You will also see how agents can call other agents. At the end you will run one shipping function through four frameworks and an MCP server in Python and get the same answer from all five.

---

## 1. Understanding Interoperability

These words describe how different frameworks share work.

- **Interoperability:** The ability of agents built with different frameworks to share tools and data and call each other.
- **Shared core:** A plain Python module that holds business logic with no framework code in it.
- **Wrapper:** A few lines that turn a core function into a tool for one framework.
- **MCP:** The Model Context Protocol. An open standard for offering tools and data to any agent.
- **MCP server:** A program that offers tools over MCP. Any MCP client can list and call them.
- **A2A:** The Agent2Agent protocol. An open standard for one agent to call another agent across services.

> 💡 **Think of It Like This**
> 
> Think of paying a shopkeeper in Agartala with UPI. Your bank app and the shopkeeper's bank are different companies with different apps. The payment still works because both follow the same UPI rules.
> 
> No bank has to build a special link to every other bank. Each one follows the shared standard once and can then pay or be paid by all the others.
> 
> **Each bank app is a framework. UPI is MCP. The shopkeeper's account that anyone can pay into is an MCP server. Your bank app making the payment is an MCP client.**

---

## 2. A Real Story: Two Shipping Charges for One Parcel

Agartala is a centre for Tripura's bamboo and cane crafts. Small exporters there ship baskets and lamps and furniture to buyers across India.

### 2.1 The Setup

A bamboo craft exporter in Agartala had two developer teams. The order team built an order agent in LangGraph. The buyer team built a chat helper with OpenAI's agent SDK. Each needed courier charges so each wrote its own shipping tool.

### 2.2 What Went Wrong

The order team used an old rate card. The buyer team used the new one. A buyer in Delhi asked the chat helper about a 3.5 kg parcel and was told Rs 284. The invoice from the order agent said Rs 242. The buyer asked which one was real. Nobody could say quickly because the two tools lived in two codebases in two frameworks.

![A buyer chat. A Delhi buyer asks the courier charge for a 3.5 kg parcel and the chat agent says Rs 284. The order agent's invoice line says Rs 242. An alert says two teams wrote two shipping tools in two frameworks](../images/aad-framework-interoperability/parcel-chat.png)

*Same parcel and two prices. Two teams had written two copies of one rule.*

### 2.3 One Core for Every Framework

Tech lead Debashish Debbarma moved shipping into a shared module and gave each framework a thin wrapper.

> 💡 **Step by Step**
> 
> - shipping_quote moves into a shared module with the current rate card. It has no framework imports.
> - The order agent calls it from a LangGraph node.
> - The chat helper wraps it with function_tool from the OpenAI SDK.
> - Two newer agents wrap it with the tool decorators of Microsoft Agent Framework and CrewAI.
> - An MCP server offers the same function to the company's partners.
> - Every route now returns Rs 284 for the Delhi parcel.

---

## 3. Keep the Core Outside Frameworks

The simplest form of interoperability needs no protocol at all. Keep the logic in plain Python and wrap it at the edges.

| Framework | Wrapper | Lines Needed |
|---|---|---|
| LangGraph | A node that calls the function | One |
| OpenAI Agents SDK | function_tool wraps it | One |
| Microsoft Agent Framework | tool around the function | One |
| CrewAI | tool with a name | One |
| Google ADK | Pass the function in the tools list | None |

Every framework that turns the function into a tool reads its type hints and docstring to build the tool schema. The MCP server does the same. A LangGraph node is different because your own code calls the function directly and no schema is needed. One good docstring therefore serves every tool wrapper. When the rate card changes only the core changes.

> **Golden Rule**
> 
> Keep business rules in plain Python modules with no framework imports. Wrap them at the edge for whichever framework needs them.

---

## 4. MCP for Shared Tools

Wrappers work inside one company's code. MCP works across programs and teams and companies. A tool offered by an MCP server can be used by any MCP client in any framework.

![An MCP server offers shipping_quote. A LangGraph agent and an OpenAI SDK agent each connect as MCP clients. A partner's agent built with any framework connects too](../images/aad-framework-interoperability/mcp.png)

*One MCP server and many clients. None of them need to know how the others are built.*

- **One server and many clients:** The shipping server is written once and used by every agent.
- **Framework support:** The OpenAI Agents SDK and Microsoft Agent Framework and Google ADK and CrewAI all ship MCP client support in the versions used here.
- **Tools are listed at run time:** A client asks the server which tools exist and reads their schemas.
- **Control who can call:** A server used by partners needs the same authentication and limits as any API.
- **Check the SDK version:** The Python MCP SDK version 2 renamed its server class from FastMCP to MCPServer.

---

## 5. Agents Calling Agents

Sometimes one agent should use another agent as a whole and not just its tools.

| Way | How It Works | Use It When |
|---|---|---|
| Agent as a tool | Wrap an agent so another agent can call it like a tool. The OpenAI SDK offers as_tool | Both agents run in the same program |
| Graph inside a graph | Call a compiled graph from a node or a tool | A LangGraph flow needs to run inside another framework |
| A2A protocol | Each agent runs as a service and others call it over the network | Agents live in different services or companies |

A2A suits agents owned by different teams. Google started it in 2025 and it is now an open project under the Linux Foundation. Each agent publishes an agent card that says what it can do and where to reach it. Other agents then send it tasks over HTTP. Google ADK and Microsoft Agent Framework both ship A2A support and other frameworks are adding it. Treat these calls like any remote API with timeouts and retries.

> **Golden Rule**
> 
> Share tools before you share agents. A shared tool gives the same answer everywhere with far less to go wrong than one agent calling another.

---

## 6. One Function Through Five Routes in Python

This example shows the two old tools giving different charges. It then wraps one shared function for four frameworks and an MCP server and calls each one.

### 6.1 The Full Code

Install with `pip install langgraph openai-agents agent-framework crewai mcp` on Python 3.10 or newer.

```python
import asyncio
import json
import logging
import os
from typing import TypedDict

os.environ["CREWAI_DISABLE_TELEMETRY"] = "true"
os.environ["OTEL_SDK_DISABLED"] = "true"
logging.disable(logging.WARNING)

from agent_framework import tool as maf_tool
from agents import function_tool
from agents.tool_context import ToolContext
from crewai.tools import tool as crew_tool
from langgraph.graph import END, START, StateGraph
from mcp.client import Client
from mcp.server.mcpserver import MCPServer


def shipping_quote(weight_kg: float, pincode: str) -> str:
    """Return the courier charge in rupees for a parcel from Agartala."""
    zone = "north east" if pincode.startswith("79") else "rest of India"
    per_kg = 38 if zone == "north east" else 64
    return f"Rs {60 + round(per_kg * weight_kg)} to {pincode} ({zone})"


def old_team_a_rate(weight_kg, pincode):
    return f"Rs {50 + round(55 * weight_kg)} to {pincode}"


def old_team_b_rate(weight_kg, pincode):
    return f"Rs {60 + round(64 * weight_kg)} to {pincode}"


ORDER = {"weight_kg": 3.5, "pincode": "110017"}


def as_text(result):
    if isinstance(result, list):
        return " ".join(getattr(item, "text", None) or str(item) for item in result)
    return str(result)

print("Before: each team wrote its own rate tool")
print(f"  order team in LangGraph  {old_team_a_rate(**ORDER)}")
print(f"  chat team in OpenAI SDK  {old_team_b_rate(**ORDER)}")
print()

oa = function_tool(shipping_quote)
maf = maf_tool(shipping_quote)
crew = crew_tool("shipping_quote")(shipping_quote)


class S(TypedDict):
    weight_kg: float
    pincode: str
    quote: str


g = StateGraph(S)
g.add_node("quote", lambda s: {"quote": shipping_quote(s["weight_kg"], s["pincode"])})
g.add_edge(START, "quote")
g.add_edge("quote", END)
graph = g.compile()

server = MCPServer("agartala-shipping")
server.tool()(shipping_quote)


async def main():
    args = json.dumps(ORDER)
    results = {
        "LangGraph node": graph.invoke(dict(ORDER))["quote"],
        "OpenAI Agents SDK tool": await oa.on_invoke_tool(ToolContext(context=None, tool_name="shipping_quote", tool_call_id="c1", tool_arguments=args), args),
        "MS Agent Framework tool": as_text(await maf.invoke(arguments=ORDER)),
        "CrewAI tool": crew.run(**ORDER),
    }
    async with Client(server) as client:
        listed = await client.list_tools()
        reply = await client.call_tool("shipping_quote", ORDER)
        results["MCP server tool"] = reply.content[0].text
    print("After: one shared function wrapped for each framework")
    for where, answer in results.items():
        print(f"  {where:<24} {answer}")
    print()
    print(f"Tools the MCP server offers to any client: {[t.name for t in listed.tools]}")
    print(f"Same answer everywhere: {len(set(results.values())) == 1}")


asyncio.run(main())
```

### 6.2 What You Will See

Save the file as `shared_tool.py` and run `python shared_tool.py`.

```text
Before: each team wrote its own rate tool
  order team in LangGraph  Rs 242 to 110017
  chat team in OpenAI SDK  Rs 284 to 110017

After: one shared function wrapped for each framework
  LangGraph node           Rs 284 to 110017 (rest of India)
  OpenAI Agents SDK tool   Rs 284 to 110017 (rest of India)
  MS Agent Framework tool  Rs 284 to 110017 (rest of India)
  CrewAI tool              Rs 284 to 110017 (rest of India)
  MCP server tool          Rs 284 to 110017 (rest of India)

Tools the MCP server offers to any client: ['shipping_quote']
Same answer everywhere: True
```

### 6.3 How the Code Works

1. **shipping_quote.** The shared core. Plain Python with type hints and a docstring.
2. **old_team_a_rate and old_team_b_rate.** The two copies that drifted apart.
3. **function_tool and maf_tool and crew_tool.** One line wrappers for three frameworks.
4. **graph.** A one node LangGraph graph that calls the core.
5. **MCPServer and Client.** The server offers the function as a tool and an in process client lists and calls it.
6. **The last line.** Checks that all five routes gave the same answer.

### 6.4 Try These Changes Yourself

1. Change the per kg rate in shipping_quote and confirm all five routes change together.
2. Add a second tool to the MCP server for delivery days and list the tools again.
3. Wrap the core for Google ADK by passing it in an agent's tools list.

---

## 7. Common Mistakes

Interoperability problems usually start long before anyone thinks about protocols.

### 7.1 Mistakes Teams Make

- Writing the same business rule again inside each framework.
- Importing framework classes into core business modules.
- Exposing an MCP server to partners with no authentication.
- Building agent to agent calls when a shared tool would be enough.
- Calling remote agents with no timeout or retry.
- Copying MCP examples written for an older SDK version.

> **Golden Rule**
> 
> Test the shared core once and test each wrapper with a single call. The wrappers are thin so the core tests carry most of the weight.

---

## 8. Interview Questions

These questions check whether you can make several frameworks work as one system.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How do you share logic across frameworks in one codebase? | Keep it in a plain module and wrap it thinly for each framework. |
| What is MCP? | An open protocol for offering tools and data to any agent through MCP servers. |
| When would you use an MCP server instead of a wrapper? | When the tool must be shared across programs or teams or companies. |
| What is A2A for? | One agent calling another agent that runs as a separate service. |
| Why share tools before agents? | A shared tool gives one answer everywhere with fewer moving parts. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep business logic out of framework code.
- Wrap the shared core with one line per framework.
- Use MCP servers to share tools across programs and companies.
- Use agent as a tool or A2A when one agent must call another.
- Secure and version shared servers like any other API.

### 9.2 What Comes Next

The last lesson of this module puts everything side by side. **Building the Same Agent with Different Frameworks** builds one agent five ways.

