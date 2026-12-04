# Tool Invocation

*AI Engineer › MCP › MCP Tools* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/tool-invocation

The previous lesson covered tool discovery. This lesson covers tool invocation. It is the operation that runs when the AI model decides to call a tool it discovered earlier.

![A client sending a tools call request with a name and arguments to a server and the server returning a result](../images/tool-invocation/1785826305058-916279423.png)

*The client sends tools/call with a name and arguments and the server returns a result.*

---

## 1. Introduction

### 1.1 What is it?

Tool invocation means sending a tools/call request that names one tool and gives its arguments and then receiving the result of running it. The result holds a content array and may hold structuredContent and an isError flag.

### 1.2 Why does it exist?

Invocation exists as the operation that actually delivers value from a tool turning the AI model's decision into a real executed action.

### 1.3 Why should you learn it?

Invocation is the most frequently repeated operation in a real conversation. Knowing its exact shape and its failure modes helps you build hosts that stay correct and responsive.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Choosing a tool from a toolbox is only useful once you actually pick it up and use it for the task at hand. Tool invocation is exactly this using step turning a known discovered tool into an actually executed action.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application that has discovered a lookup_order tool still needs to actually call it with a specific order ID before it can give the user a real current answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Discovery alone only provides metadata so invocation is the necessary next step to actually produce a useful result or effect.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| tools/call | The request method used to invoke a specific tool |
| Arguments | The values the model provides. They must match the tool's inputSchema |
| Tool error | The tool ran or tried to run and failed. It comes back as a normal result with isError set to true so the model can read it |
| Protocol error | A JSON-RPC error such as a malformed request or a timeout. It is handled by the host and not by the model |
| Concurrent invocation | Sending several independent tool calls without waiting for each one to finish first |

### 3.2 Fundamental principles

The AI model decides to call a specific tool generates arguments matching its schema and this gets sent as a tools/call request.

![An AI model deciding to call a specific tool generating arguments sent as a tools call request](../images/tool-invocation/1785826307024-486258150.png)

*This is exactly the decision-to-request pipeline that happens every single time an AI model chooses to use a tool during a conversation.*

### 3.3 Important components

- The tools/call method covered in this lesson as the request used for invocation.
- Arguments covered here as the structured values matching a tool's schema.
- Concurrent invocation covered here as calling multiple independent tools at once.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A user asks a question and the AI model decides a tool call is needed.
> - The client sends a tools/call request naming the tool and its arguments.
> - The server executes the tool with those arguments.
> - The result flows back through the client to the AI model that uses it to formulate a response.

### 4.2 Internal processing

This full cycle runs from a user's question through the model's decision the client's request the server's execution and back to a result the model can use.

On the wire the request and the response look like this. The id ties the response to its request.

```json
{"jsonrpc": "2.0", "id": 7, "method": "tools/call",
 "params": {"name": "lookup_order", "arguments": {"order_id": "ORD-1001"}}}

{"jsonrpc": "2.0", "id": 7,
 "result": {"content": [{"type": "text", "text": "Order ORD-1001 is shipped"}], "isError": false}}
```

![A user asking a question the model deciding to call a tool the client sending tools call the server executing and the result returned to the model](../images/tool-invocation/1785826308829-339624971.png)

*User question, model decision, tools/call, server execution, result back to the model.*

### 4.3 Data flow

Several independent tool calls can be in flight at the same time. Each one has its own JSON-RPC id (Module 4) so responses can arrive in any order and still be matched to the right request. Modern model APIs can also ask for several tool calls in a single turn which is where this matters.

![Call 1 call 2 and call 3 all in flight concurrently](../images/tool-invocation/1785826310441-463150425.png)

*Three calls in flight at the same time.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A tool handler on the server executes the requested action with its result flowing back through the client all the way to the AI model.

![A host connecting through a client to a server tool handler with the result flowing back to the AI model](../images/tool-invocation/1785826311928-849465129.png)

*The server's tool handler runs the action and the result flows back to the model.*

### 5.2 Component interaction

- The next lesson covers tool parameters which is how to design inputs the model reliably gets right.
- This connects to request-response flow in Module 3 which follows a request through the server in detail.
- It also connects to tool results later in this module which looks at the output side of this exchange.

### 5.3 Scalability considerations

Running independent tool invocations concurrently rather than sequentially is essential for keeping a conversation responsive under real usage.

### 5.4 Where it fits in production

Tool invocation is the most frequently executed operation in any production MCP-based AI application happening every time the model decides to act.

---

## 6. Examples

### 6.1 Beginner example

A client invokes one tool and prints the result. The code uses version 2 of the official Python SDK (pip install mcp) with the server running in memory.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("orders")
ORDERS = {"ORD-1001": "shipped", "ORD-1002": "processing"}


@mcp.tool()
def lookup_order(order_id: str) -> str:
    """Look up the status of an order by its ID."""
    return f"Order {order_id} is {ORDERS.get(order_id, 'not found')}"


async def main():
    async with Client(mcp) as client:
        result = await client.call_tool("lookup_order", {"order_id": "ORD-1001"})
        print("is_error:", result.is_error)
        print("text:", result.content[0].text)


asyncio.run(main())
```

```text
is_error: False
text: Order ORD-1001 is shipped
```

### 6.2 Intermediate example

Two independent searches for a trip. Each tool takes one second. Called one after another they take two seconds. Started together with asyncio.gather they take about one second.

```python
import asyncio
import time

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("travel")


@mcp.tool()
async def search_flights(city: str) -> str:
    """Search flights to a city."""
    await asyncio.sleep(1)
    return f"3 flights to {city}"


@mcp.tool()
async def search_hotels(city: str) -> str:
    """Search hotels in a city."""
    await asyncio.sleep(1)
    return f"12 hotels in {city}"


async def main():
    args = {"city": "Goa"}
    async with Client(mcp) as client:
        start = time.perf_counter()
        await client.call_tool("search_flights", args)
        await client.call_tool("search_hotels", args)
        print(f"one after another: {time.perf_counter() - start:.1f} s")

        start = time.perf_counter()
        flights, hotels = await asyncio.gather(
            client.call_tool("search_flights", args),
            client.call_tool("search_hotels", args),
        )
        print(f"at the same time: {time.perf_counter() - start:.1f} s")
        print(flights.content[0].text, "|", hotels.content[0].text)


asyncio.run(main())
```

```text
one after another: 2.0 s
at the same time: 1.0 s
3 flights to Goa | 12 hotels in Goa
```

This works only because the two calls do not depend on each other. If the hotel search needed the flight's arrival date the calls would have to run in order.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production travel assistant invokes a flight search tool and a hotel search tool concurrently when a user asks about planning a trip combining both results before responding.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example wraps tools/call in a helper that separates the three outcomes a host must handle. A successful result goes to the model. A tool error also goes to the model so it can explain or retry. A protocol error such as a timeout is handled by the host itself.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError
from mcp.shared.exceptions import MCPError

mcp = MCPServer("payments")


@mcp.tool()
def refund(order_id: str, amount: int) -> str:
    """Refund an amount in rupees for an order."""
    if amount > 5000:
        raise ToolError("Refunds above 5000 rupees need a manager")
    return f"Refunded {amount} rupees for {order_id}"


@mcp.tool()
async def slow_report() -> str:
    """Build a large report."""
    await asyncio.sleep(5)
    return "report ready"


async def invoke(client: Client, name: str, arguments: dict, timeout: float = 2.0) -> str:
    try:
        result = await client.call_tool(name, arguments, read_timeout_seconds=timeout)
    except MCPError as error:
        return f"{name}: protocol error {error.error.code} ({error.error.message})"
    text = " ".join(part.text for part in result.content if part.type == "text")
    if result.is_error:
        return f"{name}: tool error -> {text}"
    return f"{name}: ok -> {text}"


async def main():
    async with Client(mcp) as client:
        print(await invoke(client, "refund", {"order_id": "ORD-7", "amount": 499}))
        print(await invoke(client, "refund", {"order_id": "ORD-8", "amount": 9000}))
        print(await invoke(client, "refund_all", {}))
        print(await invoke(client, "slow_report", {}))


asyncio.run(main())
```

```text
refund: ok -> Refunded 499 rupees for ORD-7
refund: tool error -> Error executing tool refund: Refunds above 5000 rupees need a manager
refund_all: tool error -> Unknown tool: refund_all
slow_report: protocol error -32001 (Timed out after 2.0s waiting for 'tools/call')
```

### 7.2 Code explanation

- call_tool sends tools/call. read_timeout_seconds sets how long the client waits for the response.
- Raising ToolError inside a tool sends its message back as a result with is_error true. Any other exception is treated as a crash and the model sees only Error executing tool refund while the server logs the traceback. This keeps internal details private.
- An unknown tool name also comes back as a tool error in this SDK so the model can see it used a wrong name.
- The timeout is raised on the client as an MCPError. The code -32001 is the SDK's request timeout code. A host should report it and may tell the server to stop with a cancellation notification.

### 7.3 Best coding practices

- Run independent tool calls concurrently and dependent ones in order.
- Set a timeout on every call so one slow tool cannot freeze the conversation.
- Pass tool errors back to the model as text. Handle protocol errors in the host.
- Ask the user before invoking tools that change things such as refunds or emails.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK version 2 with Client.call_tool and the ToolError exception for servers.
- asyncio.gather or anyio task groups for running independent calls concurrently.

### 8.2 Frameworks

Agent frameworks handle tool invocation automatically once the underlying LLM decides to call a tool.

### 8.3 Tools

MCP Inspector lets you manually invoke any discovered tool with test arguments during development.

### 8.4 When to use each

Invoke tools concurrently whenever they are genuinely independent and sequentially when one call's result is needed as input to the next.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Invocation delivers the actual value of a tool turning a decision into a real executed action.
- Concurrent invocation lets multiple independent actions happen efficiently at once.

### 9.2 Drawbacks

- A slow tool invocation directly delays the AI model's response to the user.
- Managing many concurrent invocations adds some coordination complexity.

### 9.3 Trade-offs

Concurrent invocation trades some added coordination complexity for significantly better responsiveness when multiple independent actions are needed.

### 9.4 Common mistakes

- Invoking tools sequentially when they are actually independent and could run concurrently.
- Not handling a failed invocation gracefully covered further in tool results.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice runs genuinely independent tool invocations concurrently reserving sequential calls for cases with real dependencies.

### 10.2 Optimization techniques

Start independent calls together and wait for all of them. Do not batch calls that depend on each other's results.

### 10.3 Performance recommendations

Keep individual tool execution fast since it directly determines how quickly the AI model can respond to the user.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude can ask for several tool calls in one response (parallel tool use). Claude Code then runs MCP tool calls through tools/call and asks the user for permission first unless the tool was already allowed.

### 11.2 OpenAI

OpenAI models can return several function calls in one turn when parallel tool calls are enabled. The Responses API remote MCP tool sends tools/call to the server and can require approval before each call.

### 11.3 Google

Gemini's function calling supports parallel function calls where the model asks for several independent functions at once and the application runs them.

### 11.4 GitHub Copilot

In VS Code Copilot agent mode each MCP tool call is shown in the chat with its arguments and the user can approve it before it runs.

### 11.5 MCP Inspector

MCP Inspector lets developers fill in a tool's arguments by hand and send a real tools/call request. It shows the raw result including isError.

### 11.6 LangGraph

LangGraph's prebuilt ToolNode runs all tool calls from one model turn and returns their results as tool messages. Used with langchain-mcp-adapters those calls become MCP tools/call requests.

### 11.7 Production architecture

A typical production host runs independent calls concurrently with a timeout on each. It shows risky calls to the user first and logs every call with its arguments and outcome.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a client that invokes two independent tools concurrently and combines their results.

### 12.2 Step-by-step implementation

1. Build a server exposing two independent tools.
2. Write a client that invokes both concurrently using asyncio.gather or an equivalent.
3. Combine both results into one final output.
4. Compare the total time against invoking them sequentially instead.

### 12.3 Production-ready approach

A production-ready approach identifies genuinely independent tool calls and runs them concurrently reserving sequential execution for real dependencies.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is invoking tools sequentially out of habit even when they are fully independent unnecessarily slowing down the overall response.

### 13.2 Debugging techniques

When a multi-tool response feels slow check whether independent invocations are actually running concurrently or unnecessarily sequentially.

### 13.3 Monitoring

Track invocation latency per tool giving visibility into which specific tools are the slowest in practice.

### 13.4 Logging

Log every invocation with the tool name the arguments the duration and whether it was a success a tool error or a protocol error.

### 13.5 Security

Validate arguments on the server side even though they were already checked against the schema since defense in depth matters for actions with real side effects.

### 13.6 Cost optimization

Running independent invocations concurrently reduces total wall-clock time without necessarily increasing total compute cost.

---

## 14. Summary

### 14.1 Key takeaways

- Tool invocation sends a tools/call request naming a tool and its arguments.
- A tool error comes back as a result with isError true. A protocol error is a JSON-RPC error.
- Independent calls can run concurrently because each request has its own id.

### 14.2 Important points to remember

- Set a timeout on every call.
- Run independent calls concurrently and dependent ones in order.
- The next lesson covers tool parameters which is how to design inputs the model gets right.

### 14.3 Quick revision

Tool invocation sends a tools/call request with a name and arguments. The server runs the tool and returns a result or a tool error and the host handles protocol errors such as timeouts. The next lesson covers tool parameters which is how to design inputs the model reliably gets right.

