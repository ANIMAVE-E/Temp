# LangChain MCP

*AI Engineer › MCP › MCP Frameworks & SDKs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/langchain-mcp

The previous lesson FastMCP looked at a high-level decorator-based framework that reduces MCP server boilerplate letting you turn plain Python functions into working MCP servers with a handful of decorators. This lesson moves to the consuming side of that equation: LangChain MCP how LangChain one of the most widely used frameworks for building LLM applications and agents connects to MCP servers and treats their tools as first-class tools inside a LangChain agent or chain.

![A LangChain agent calling an MCP adapter which connects to an MCP server exposing multiple tools](../images/langchain-mcp/1785839790937-719483711.png)

*This is exactly what LangChain MCP integration does: the adapter sits between the agent and the server translating tools both ways.*

---

## 1. Introduction

### 1.1 What is it?

LangChain MCP integration is built around the langchain-mcp-adapters package maintained by the LangChain team. It connects to MCP servers and converts the tools they expose into LangChain tool objects so a LangChain agent can call them exactly like any hand-written tool. It can also load MCP prompts and resources but tools are what most agents use.

### 1.2 Why does it exist?

LangChain already has a large ecosystem of agents chains and hand-written tools built up over time. Adapters let those same agents reach into any MCP server without the team rewriting existing code to speak MCP directly.

### 1.3 Why should you learn it?

This connects the MCP concepts covered earlier in the course tools resources and transports to one of the most common ways MCP is actually used in production agent systems today.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a translator at a business meeting. LangChain speaks its own internal tool calling format and an MCP server speaks the MCP protocol. The adapter acts like the translator converting each MCP tool schema into a shape LangChain already understands so the agent never has to learn a new language.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team already has a LangChain agent running in production with existing tools memory and prompts. Now they want it to reach a new MCP server exposing an internal database or ticketing system. Rewriting the agent from scratch to speak MCP directly would throw away that existing investment.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without an adapter layer translating one protocol into another every framework would need custom hand-written integration code for every MCP server it wants to use. Adapters solve this once so any LangChain agent can use any compliant MCP server.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| MultiServerMCPClient | Object that holds connection settings for one or more MCP servers (stdio streamable HTTP SSE or websocket) |
| get_tools | Async method that lists every server’s tools and returns them as LangChain tools |
| load_mcp_tools | Function that converts the tools of one already open MCP session into LangChain tools |
| client.session(name) | Async context manager that opens one long lived session to a named server |
| tool_name_prefix | Client option that adds the server name to each tool name such as math_multiply to avoid clashes |
| create_agent | The LangChain 1.x function that builds a tool calling agent from a model and a list of tools |

### 3.2 Fundamental principles

Each MCP tool advertises a name a description and a JSON schema for its arguments. The adapter reads that schema and builds a matching LangChain tool with the same name description and argument structure so the agent sees no difference between an MCP tool and a native one.

### 3.3 Important components

- MultiServerMCPClient that holds one connection per configured MCP server.
- The tool conversion function that turns raw MCP tool metadata into LangChain Tool objects.
- The underlying session that the converted tool quietly calls whenever the agent invokes it.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Configure a MultiServerMCPClient with one entry per MCP server.
> - Await client.get_tools() to fetch each server’s tool list as LangChain tools.
> - Pass the tools to create_agent together with a model and any hand-written tools.
> - When the model calls one of them the adapter sends a tools/call request to the right server and returns the result as a normal tool message.

### 4.2 Internal processing

Internally the adapter wraps each MCP tool in a LangChain StructuredTool whose argument schema is the tool’s JSON input schema. By default the client is stateless: every tool call opens a fresh MCP session for that server and closes it afterwards. For a stdio server that means a new server process per call. When a server keeps state between calls or start up is slow open one session with client.session(name) and load the tools from it with load_mcp_tools(session).

![An MCP tool schema being converted by an adapter into a LangChain tool object added to the agent tool registry](../images/langchain-mcp/1785839793099-168947109.png)

*This conversion step is what lets an MCP tool sit in the same registry as any hand-written LangChain tool.*

### 4.3 Data flow

When the agent picks a converted tool the call flows from the agent through the adapter into the MCP client session across the transport to the server and the result flows straight back the same path.

![An agent picking a tool calling the MCP adapter reaching the MCP server and the result flowing back to the agent](../images/langchain-mcp/1785839794629-891068633.png)

*Tool calling with MCP covered in an earlier module works the same way here just wrapped inside LangChain conventions.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A single LangChain application can hold one MultiServerMCPClient connected to several independent MCP servers merging all their tools into one flat list the agent can choose from.

![A LangChain app using a MultiServerMCPClient connected to a search server a database server and a file server](../images/langchain-mcp/1785839796077-568492695.png)

*This fan out pattern is exactly how most production LangChain agents draw on several MCP servers at once.*

### 5.2 Component interaction

- The agent tool executor treats every tool in its list the same way whether it came from MCP or was written by hand.
- This connects directly to multi-server architecture covered earlier in this course where one host manages several client-server pairs.
- The next lesson shows the same adapter idea used inside LangGraph where tools live on individual graph nodes instead of one flat agent.

### 5.3 Scalability considerations

Adding a new MCP server to an existing LangChain application is usually just one more configuration entry in the MultiServerMCPClient not a code change to the agent itself.

### 5.4 Where it fits in production

In production this pattern typically sits inside a larger agent service where the agent mixes internally written tools with MCP-backed tools pulled from several servers owned by different teams.

![A user request reaching a LangChain agent that chooses between a hand written tool and an MCP adapter connected to a server fleet](../images/langchain-mcp/1785839797565-845789632.png)

*This mixed tool list is common in production where MCP tools sit right alongside tools the team wrote directly.*

---

## 6. Examples

### 6.1 Beginner example

A beginner setup connects to one small MCP server. Here is the server used in this lesson. It is written with the MCP Python SDK 2.x and exposes two tools.

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("math")


@mcp.tool()
def multiply(a: int, b: int) -> int:
    """Multiply two whole numbers."""
    return a * b


@mcp.tool()
def gst_inclusive(amount: float, rate_percent: float = 18) -> float:
    """Return an amount in rupees with GST added at the given rate."""
    return round(amount * (1 + rate_percent / 100), 2)


if __name__ == "__main__":
    mcp.run()

```

### 6.2 Intermediate example

An intermediate setup connects to several servers at once. tool_name_prefix=True avoids clashes when two servers both have a tool called search.

```python
import os

from langchain_mcp_adapters.client import MultiServerMCPClient

client = MultiServerMCPClient(
    {
        "math": {
            "command": "uv",
            "args": ["run", "--with", "mcp>=2.3", "math_server.py"],
            "transport": "stdio",
        },
        "tickets": {
            "url": "https://tickets.internal.example.com/mcp",
            "transport": "streamable_http",
            "headers": {"Authorization": f"Bearer {os.environ['TICKETS_TOKEN']}"},
        },
    },
    tool_name_prefix=True,
)

```

With the prefix the agent sees names such as math_multiply and tickets_search so it always knows which server a tool belongs to.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support agent built in LangChain might combine internal ticketing tools exposed by an MCP server with hand-written tools for sending email all inside one agent that never has to know which tools came from which source.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete agent that loads the math server’s tools and answers a GST question. One practical detail: langchain-mcp-adapters 0.3 depends on the 1.x MCP client SDK (mcp=2.3" gives it its own environment so the two never clash.

```python
import asyncio

from langchain.agents import create_agent
from langchain_mcp_adapters.client import MultiServerMCPClient

SERVERS = {
    "math": {
        "command": "uv",
        "args": ["run", "--with", "mcp>=2.3", "math_server.py"],
        "transport": "stdio",
    }
}


async def main():
    client = MultiServerMCPClient(SERVERS)
    tools = await client.get_tools()
    print("converted tools:", [tool.name for tool in tools])

    agent = create_agent(
        "openai:gpt-5-mini",
        tools,
        system_prompt="Use the math tools for every calculation. Prices are in rupees.",
    )
    question = "A laptop costs 52000 rupees before GST. What does it cost with 18 percent GST?"
    result = await agent.ainvoke({"messages": [{"role": "user", "content": question}]})

    for message in result["messages"]:
        for call in getattr(message, "tool_calls", []):
            print("tool call:", call["name"], call["args"])
    print("answer:", result["messages"][-1].content)


if __name__ == "__main__":
    asyncio.run(main())

```

With OPENAI_API_KEY set the run prints something like this (the model writes the final sentence so its wording can vary):

```text
converted tools: ['multiply', 'gst_inclusive']
tool call: gst_inclusive {'amount': 52000, 'rate_percent': 18}
answer: With 18 percent GST the laptop costs 61,360 rupees.
```

### 7.2 Code explanation

- SERVERS describes one local stdio server. uv starts math_server.py in a separate environment with SDK 2.x.
- client.get_tools() lists the server’s tools and returns LangChain tools with the same names descriptions and argument schemas.
- create_agent from langchain.agents is the LangChain 1.x agent builder. The string openai:gpt-5-mini picks the model through LangChain’s provider prefix so anthropic:... works too.
- The loop over result["messages"] prints every tool call the model made which shows that the answer came from the MCP tool and not from the model’s own arithmetic.

### 7.3 Best coding practices

- Keep MCP server configuration in one place rather than scattering connection details across the codebase.
- Call get_tools once at startup and reuse the tool list. Each call to get_tools opens sessions to every server.
- Use client.session(name) with load_mcp_tools when a server keeps state between calls or is slow to start.
- Turn on tool_name_prefix when you connect to more than one server.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- langchain-mcp-adapters the official package converting MCP tools into LangChain tools.
- langchain which provides create_agent and langchain-core which provides the BaseTool interface every converted tool implements.
- A provider package such as langchain-openai or langchain-anthropic for the chat model.

### 8.2 Frameworks

In LangChain 1.x create_agent builds a LangGraph graph under the hood. The next lesson uses LangGraph directly when you need custom nodes and edges around the MCP tools.

### 8.3 Tools

LangSmith LangChain tracing tool helps trace exactly which converted MCP tool an agent called and what it returned.

### 8.4 When to use each

Use create_agent with MCP tools for a standard tool calling loop and reach for LangGraph directly when the workflow needs explicit steps branches or custom state.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Existing LangChain agents gain access to any MCP server without rewriting agent code.
- Tool conversion happens automatically from the server schema avoiding hand-written wrapper functions.

### 9.2 Drawbacks

- Every converted tool call adds the latency of a round trip through the MCP transport and with the default stateless client a new session per call.
- The adapter currently pins the 1.x MCP client SDK so a project that also builds servers on SDK 2.x needs separate environments.
- Debugging a failure can require checking both the LangChain agent trace and the MCP server logs.

### 9.3 Trade-offs

This adapter approach trades a small amount of call overhead for a large reduction in integration code since no custom wrapper is needed per tool.

### 9.4 Common mistakes

- Forgetting to await get_tools and passing a coroutine instead of a tool list to the agent.
- Calling get_tools on every request which reconnects to every server each time.
- Expecting state to survive between tool calls with the default stateless client.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice keeps MCP server configuration separate from agent logic so servers can be added or removed without touching the agent definition.

### 10.2 Optimization techniques

Fetch the converted tool list once at startup instead of calling get_tools on every request. For stdio servers with slow start up keep one session open with client.session.

### 10.3 Performance recommendations

Keep MCP servers that are called often on fast local transports and reserve slower remote transports for less frequently used tools.

---

## 11. Real Company Usage

### 11.1 LangChain

The LangChain team maintains langchain-mcp-adapters as an open source repository on GitHub and documents it as the standard way to use MCP tools in LangChain and LangGraph agents.

### 11.2 Model providers

Because create_agent takes a provider prefixed model string the same MCP tools can be tried with OpenAI Anthropic or Google models without changing the tool code.

### 11.3 Public MCP servers

Hosted servers such as GitHub’s remote MCP server can be added as a streamable HTTP entry with an auth header so a LangChain agent can read issues and pull requests.

### 11.4 Support agents

A common pattern is a support agent that loads ticketing and order lookup tools from internal MCP servers and combines them with hand-written tools for sending email.

### 11.5 Data teams

Data teams expose read only database servers over MCP and give analysts a LangChain agent that can answer questions by running vetted queries.

### 11.6 Coding agents

Coding agents built on LangChain often load a file system server and a git server over stdio so the agent can read code and history from the local checkout.

### 11.7 Production architecture

A typical production setup runs one agent service that loads tools from several internal MCP servers owned by different teams once at startup with tool_name_prefix turned on.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a LangChain agent that combines a hand-written tool for unit conversion with tools pulled from a local weather MCP server.

### 12.2 Step-by-step implementation

1. Build a small MCP server with a get_weather tool for a given city using the SDK 2.x MCPServer class.
2. Configure a MultiServerMCPClient that starts it with uv run --with "mcp>=2.3".
3. Await get_tools and add one hand-written LangChain tool decorated with @tool that converts Celsius to Fahrenheit.
4. Build an agent with create_agent and ask it for tomorrow’s temperature in Pune in Fahrenheit so it needs both tools.

### 12.3 Production-ready approach

A production-ready version reads MCP server configuration from environment variables retries failed connections and logs which tool source answered each request.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing a raw MCP tool definition straight to a LangChain agent without running it through the adapter conversion step first.

### 13.2 Debugging techniques

When a tool call fails check whether the underlying MCP session is still connected before assuming the tool logic itself is broken.

### 13.3 Monitoring

Track how often each converted tool is called and how long each call takes since a slow MCP server can quietly slow down the whole agent.

### 13.4 Logging

Log the MCP server name alongside every tool call making it easy to trace a failure back to a specific server.

### 13.5 Security

Only connect the agent to MCP servers it actually needs since every converted tool becomes something the agent can choose to call on its own.

### 13.6 Cost optimization

Load tools once and pick the session mode deliberately. The stateless default is simple but starts a stdio server for every call so a busy agent should keep one session per server open instead.

---

## 14. Summary

### 14.1 Key takeaways

- LangChain MCP integration converts MCP tools into LangChain Tool objects using langchain-mcp-adapters.
- MultiServerMCPClient can connect to several MCP servers at once merging their tools into one list.
- A LangChain agent treats converted MCP tools exactly the same as any hand-written tool.

### 14.2 Important points to remember

- The adapter layer is what makes MCP tools and native LangChain tools interchangeable.
- Tool schema conversion happens automatically from the MCP server metadata.
- The next lesson langgraph-mcp covers using MCP inside LangGraph where tools live on individual graph nodes instead of one flat agent.

### 14.3 Quick revision

LangChain MCP integration uses adapters to turn MCP tools into ordinary LangChain tools letting existing agents reach new MCP servers without a rewrite. The next lesson covers langgraph-mcp moving this same idea into LangGraph graph based agent orchestration.

![This lesson on LangChain MCP leading into the next lesson on LangGraph MCP](../images/langchain-mcp/1785839799239-693156954.png)

*The next lesson builds directly on this adapter idea inside a graph based agent structure.*

