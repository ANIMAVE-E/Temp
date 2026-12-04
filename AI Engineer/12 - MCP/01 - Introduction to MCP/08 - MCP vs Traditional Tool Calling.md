# MCP vs Traditional Tool Calling

*AI Engineer › MCP › Introduction to MCP* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-vs-traditional-tool-calling

The previous lesson covered the broader MCP ecosystem. This lesson compares MCP directly against traditional tool calling the approach most AI applications used before MCP existed.

![Traditional tool calling with a tool in app code compared with MCP with a tool in an external reusable server](../images/mcp-vs-traditional-tool-calling/1785824422045-272306606.png)

*This diagram contrasts traditional tool calling against the MCP approach.*

---

## 1. Introduction

### 1.1 What is it?

Traditional tool calling means an AI application defines and executes tools directly inside its own code. MCP moves tool definition and execution into an external reusable server.

### 1.2 Why does it exist?

Before MCP every app that wanted a tool wrote three things itself. There was the JSON schema sent to the model and the code that runs the tool and the glue that maps the model's tool call to that code. MCP was created so these three things could live in one server and be shared. Comparing the two styles shows exactly which parts move out of your app.

### 1.3 Why should you learn it?

Many engineers already have experience with traditional tool calling so directly contrasting it against MCP is the fastest way to understand what actually changes.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Traditional tool calling is like every restaurant cooking its own bread from scratch. MCP is like a shared bakery that any restaurant can order from. The bread or tool gets built once and reused everywhere instead of being remade for every kitchen.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company with traditional tool calling has the same database query tool implemented separately and slightly differently inside three different AI applications. MCP would let them build it once as a server and reuse it across all three.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Most teams already ship a few tools through plain function calling. They need to know when MCP is worth an extra server and when a local function is still the better choice. This lesson gives a simple rule. One app means a local function is fine. Two or more apps or an outside host means MCP pays off.

---

## 3. Core Concepts

### 3.1 Key terminology

| Aspect | Traditional Tool Calling | MCP |
|---|---|---|
| Definition location | Inside the AI application code | Inside an external MCP server |
| Execution location | Inside the AI application process | Inside the MCP server process |
| Reusability | Tied to one application | Reusable across any MCP client |
| Discovery | Hardcoded at build time | Fetched with tools/list at connection time and refreshed when the server sends a list_changed notification |
| Schema format | Provider specific (OpenAI and Anthropic differ) | One MCP format that hosts translate for their model |
| Who runs the tool | The application itself | The MCP server after a tools/call request |
| Changing a tool | Redeploy every app that copied it | Redeploy one server and clients see the update |

### 3.2 Fundamental principles

In traditional tool calling the AI application hardcodes tool definitions and custom execution code that cannot be reused outside that one application. The key point to remember is that MCP does not remove function calling. The model still receives a list of tools and still answers with a tool call. What changes is where that list and the tool code come from.

![An AI application with hardcoded tool definitions and custom execution code tied to that one application and not reusable](../images/mcp-vs-traditional-tool-calling/1785800136810-221458465.png)

*This tightly coupled setup is exactly the traditional tool calling pattern MCP was designed to replace with something more reusable.*

### 3.3 Important components

- The schema. Traditional tool calling writes it by hand in the provider format. MCP generates it on the server and sends it through tools/list.
- The dispatcher. A traditional app maps the tool name to a function itself. An MCP server receives tools/call and runs the right function.
- The execution process. A traditional tool runs inside the app. An MCP tool runs in the server process which can be on the same laptop (stdio) or on another machine (HTTP).
- The model side. In both cases the model only proposes a tool call. Some code outside the model always runs the tool and sends the result back.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - In traditional tool calling a developer writes a tool definition and its execution logic directly inside the AI application.
> - Every new application needing that same tool must reimplement it from scratch.
> - With MCP a developer writes the tool once inside an external server.
> - Any MCP-compatible client application can now discover and use that same tool without reimplementing anything.

### 4.2 Internal processing

With MCP the AI application connects through an MCP client to an external MCP server that is reusable across any MCP client.

![An AI application connecting through an MCP client to an MCP server reusable across any MCP client](../images/mcp-vs-traditional-tool-calling/1785800138375-58320788.png)

*This external reusable server is exactly what replaces the hardcoded app-specific tool definitions used in traditional tool calling.*

### 4.3 Data flow

Traditional tool calling defines and executes a tool inside application code while MCP defines and executes a tool inside an external server.

![Traditional tool calling defining and executing a tool inside app code compared with MCP defining and executing a tool through an external server](../images/mcp-vs-traditional-tool-calling/1785800139833-34618288.png)

*This side-by-side view is exactly the core structural difference this lesson is built around.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A traditional tool must be rewritten for every new application while an MCP server gets reused unchanged by every application that connects to it.

![A traditional tool being rewritten for every new app compared with an MCP server being reused unchanged by every app](../images/mcp-vs-traditional-tool-calling/1785800141370-670706830.png)

*This reuse difference is exactly the biggest practical advantage MCP offers over traditional tool calling at scale.*

### 5.2 Component interaction

- This comparison connects directly to the N times M integration problem covered earlier in this module.
- The next lesson compares MCP against APIs covering protocol level differences.
- A later lesson in this module compares MCP against function calling specifically a closely related but distinct concept.

### 5.3 Scalability considerations

Traditional tool calling scales poorly as more applications need the same tool while MCP scales well since the server needs to be built only once.

### 5.4 Where it fits in production

Teams with a single AI application and a handful of tools may see limited benefit from migrating while teams with several applications sharing tools benefit significantly.

---

## 6. Examples

### 6.1 Beginner example

The weather tool in section 7.1 is the beginner example. Written the traditional way it needs three pieces inside the app. These are a JSON schema and a dispatcher and the function. Written as an MCP server it needs only the function. The SDK builds the schema from the type hints and the docstring and any MCP client can discover it.

| Piece | Traditional | MCP |
|---|---|---|
| JSON schema | Hand written in each app | Generated by the server SDK |
| Dispatcher (name to function) | Hand written in each app | Built into the server |
| Function body | Copied into each app | Written once in the server |
| Second app needs the tool | Copy all three pieces | Connect to the same server |

### 6.2 Intermediate example

Here an order status tool lives in one MCP server. Two different apps use it. The support bot also converts the MCP tool into the OpenAI tools format before sending it to its model. This shows that MCP does not replace the model's function calling. It replaces the hand written schema and dispatcher inside each app.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("orders")

ORDERS = {"A101": "shipped from Nagpur", "A102": "packed in Indore"}


@mcp.tool()
def order_status(order_id: str) -> str:
    """Look up the delivery status of an order"""
    return ORDERS.get(order_id, "order not found")


def to_openai_tool(tool) -> dict:
    return {
        "type": "function",
        "function": {
            "name": tool.name,
            "description": tool.description,
            "parameters": tool.input_schema,
        },
    }


async def support_bot():
    async with Client(mcp) as client:
        tools = (await client.list_tools()).tools
        print("Support bot sends to its model:")
        print(json.dumps([to_openai_tool(t) for t in tools], indent=2))
        result = await client.call_tool("order_status", {"order_id": "A101"})
        print("Support bot got:", result.content[0].text)


async def ops_dashboard():
    async with Client(mcp) as client:
        result = await client.call_tool("order_status", {"order_id": "A102"})
        print("Ops dashboard got:", result.content[0].text)


async def main():
    await support_bot()
    await ops_dashboard()


asyncio.run(main())
```

Output:

```text
Support bot sends to its model:
[
  {
    "type": "function",
    "function": {
      "name": "order_status",
      "description": "Look up the delivery status of an order",
      "parameters": {
        "type": "object",
        "properties": {
          "order_id": {
            "title": "Order Id",
            "type": "string"
          }
        },
        "required": [
          "order_id"
        ],
        "title": "order_statusArguments"
      }
    }
  }
]
Support bot got: shipped from Nagpur
Ops dashboard got: packed in Indore
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company migrating from traditional tool calling to MCP usually starts with its most duplicated tool. That is the one rebuilt in the most apps. Moving it first shows the clearest benefit and gives the team a template for the next tools.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the same weather tool written both ways in one runnable file. It uses the MCP Python SDK 2.x and an in memory client so no network or API key is needed.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

WEATHER = {"Pune": "29 C and sunny", "Shimla": "8 C and cloudy"}


def fetch_weather(city: str) -> str:
    return WEATHER.get(city, "no data")


TRADITIONAL_TOOLS = [
    {
        "type": "function",
        "function": {
            "name": "get_weather",
            "description": "Get current weather for a city",
            "parameters": {
                "type": "object",
                "properties": {"city": {"type": "string"}},
                "required": ["city"],
            },
        },
    }
]


def run_traditional_tool(name: str, arguments: str) -> str:
    args = json.loads(arguments)
    if name == "get_weather":
        return fetch_weather(args["city"])
    raise ValueError(f"unknown tool {name}")


mcp = MCPServer("weather")


@mcp.tool()
def get_weather(city: str) -> str:
    """Get current weather for a city"""
    return fetch_weather(city)


async def main():
    print("Traditional:", run_traditional_tool("get_weather", '{"city": "Pune"}'))

    async with Client(mcp) as client:
        listed = await client.list_tools()
        tool = listed.tools[0]
        print("MCP discovered:", tool.name, "|", tool.description, "|", tool.input_schema["required"])
        result = await client.call_tool("get_weather", {"city": "Pune"})
        print("MCP:", result.content[0].text)


asyncio.run(main())
```

Output:

```text
Traditional: 29 C and sunny
MCP discovered: get_weather | Get current weather for a city | ['city']
MCP: 29 C and sunny
```

### 7.2 Code explanation

- fetch_weather is a stand in for a real weather API so the script runs offline.
- TRADITIONAL_TOOLS is the JSON schema an app would pass to the model in the tools parameter. run_traditional_tool is the dispatcher the app must write itself. Both live inside this one app.
- The MCP version only writes the function. MCPServer builds the schema from the type hints and the docstring.
- Client(mcp) connects in memory for this demo. A real host would launch the server over stdio or reach it over HTTP and would see the same tools/list and tools/call results.
- Notice that list_tools returns the schema at runtime. The app did not hardcode it.

### 7.3 Best coding practices

- Consider migrating a traditional tool to MCP once more than one application needs to use it.
- Keep traditional tool calling for genuinely single-application throwaway tools where reuse is not a concern.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Traditional tool calling is written against a model provider API such as the OpenAI Chat Completions or Responses API (tools parameter) or the Anthropic Messages API (tools parameter). Each provider has its own schema shape.
- MCP tools are written with the official MCP SDKs. In the Python SDK 2.x the class is MCPServer imported from mcp.server.mcpserver. Older 1.x tutorials import FastMCP from mcp.server.fastmcp and that import fails on 2.x.

### 8.2 Frameworks

LangChain and LangGraph have always supported traditional tool calling through their own tool classes. The langchain-mcp-adapters package converts the tools of an MCP server into LangChain tools so an agent can use both kinds together. Module 16 covers these frameworks.

### 8.3 Tools

MCP Inspector covered later in this course has no real equivalent in traditional tool calling since traditional tools are not independently discoverable.

### 8.4 When to use each

Use traditional tool calling for a quick prototype or a tool that only one app will ever need. Move to MCP once a second app needs the same tool or when you want the tool to work in hosts you do not control such as Claude Desktop or Cursor or VS Code.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- MCP allows tool reuse across multiple applications without reimplementation.
- MCP provides dynamic discovery letting new tools appear without changing client code.

### 9.2 Drawbacks

- MCP adds the overhead of running and maintaining a separate server process.
- Traditional tool calling can be simpler for a single throwaway application with no reuse needs.

### 9.3 Trade-offs

MCP trades some added architectural complexity for significantly better reuse and maintainability across multiple applications.

### 9.4 Common mistakes

- Migrating every traditional tool to MCP even when no reuse is actually needed adding unnecessary complexity.
- Sticking with traditional tool calling even after the same tool has been duplicated across several applications.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice increasingly favors MCP for any tool expected to be used by more than one application.

### 10.2 Optimization techniques

Start migration with the most duplicated traditional tools first since those deliver the clearest immediate benefit.

### 10.3 Performance recommendations

Account for the small added latency of an external server call when migrating a performance-sensitive traditional tool to MCP.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic published MCP in November 2024 so that tools stop being rebuilt inside every app. Claude Desktop and Claude Code can connect to MCP servers and still let the model call those tools through normal tool use.

### 11.2 OpenAI

OpenAI kept its function calling API and also added MCP support. The Agents SDK can connect to MCP servers and the Responses API has a remote MCP tool type. A developer can mix both styles in one agent.

### 11.3 Microsoft

VS Code lets Copilot Chat in agent mode use tools from MCP servers listed in a configuration file. The same server works in other MCP hosts without changes.

### 11.4 Google

Gemini CLI reads MCP servers from its settings file and exposes their tools to the model next to its built in tools such as file reading and shell commands.

### 11.5 Open source servers

The modelcontextprotocol servers repository on GitHub and many vendor maintained servers (GitHub and Sentry are well known examples) package tools that were earlier rewritten inside each app as hand written function schemas.

### 11.6 Internal platform teams

Inside companies the usual pattern is a platform team that owns one MCP server per system (for example the HR database or the deployment pipeline). Product teams connect to it instead of writing their own copy of the tool.

### 11.7 Production architecture

Many production systems run a hybrid. Small app specific helpers stay as local function calls. Anything shared such as a ticket system or an internal search goes behind an MCP server that several agents and IDE assistants connect to.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Implement one tool both ways traditionally and as an MCP server and compare the code and reuse potential.

### 12.2 Step-by-step implementation

1. Write a traditional tool implementation embedded directly in an application.
2. Rewrite the same tool as an MCP server.
3. Connect two separate applications to the MCP version.
4. Compare the effort needed to add a third application under each approach.

### 12.3 Production-ready approach

A production-ready approach evaluates reuse potential before deciding whether a new tool should be traditional or MCP-based.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common migration bug is a leftover hardcoded tool list in the client. The app keeps sending the old schema to the model while the server has renamed a parameter so every call fails validation. Build the tool list from tools/list at connect time instead.

### 13.2 Debugging techniques

When migrating verify the MCP version produces identical results to the traditional version before fully switching over.

### 13.3 Monitoring

Track usage separately for traditional versus MCP-based tools during a migration to measure adoption progress.

### 13.4 Logging

Log which calling approach handled each request during a transition period useful for debugging migration issues.

### 13.5 Security

With traditional tool calling the database password often sits inside every app that has the tool. An MCP server keeps that secret in one place and decides what each caller may do. The trade off is that the server itself becomes a valuable target so it needs authentication when it runs over the network (covered in Module 12). A local stdio server inherits the permissions of the user who launched it.

### 13.6 Cost optimization

One shared MCP server means one place to fix a bug and one set of credentials to rotate. It also costs one more running process. For a single app with two tools that extra process can cost more than it saves.

---

## 14. Summary

### 14.1 Key takeaways

- Traditional tool calling defines and executes tools directly inside application code.
- MCP moves tool definition and execution to an external reusable server.
- MCP's biggest advantage is reuse across multiple applications without reimplementation.

### 14.2 Important points to remember

- Traditional tool calling can still make sense for simple single-application non-reused tools.
- Migration benefit grows with the number of applications sharing a tool.
- The next lesson compares MCP against APIs covering protocol level differences.

### 14.3 Quick revision

Traditional tool calling ties tool definition and execution to one application while MCP moves both into an external reusable server. The next lesson compares MCP against APIs directly covering the protocol level differences between them.

