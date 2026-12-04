# Tool Error Handling

*AI Engineer › Orchestration Frameworks › Tool Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/error-handling

This lesson is about errors that happen inside tools. Tools are the functions an LLM asks your code to run. A tool can fail because of bad input or a missing record or a downstream service that is down. The way you report that failure decides whether the model recovers or gets confused. The examples use MCP because it gives tool errors a standard isError flag. The same ideas apply to OpenAI and Anthropic function calling.

![A tool failing marked with isError true letting the model see the failure and react](../images/error-handling/1785826608803-424356172.png)

*This is exactly the mechanism this lesson explores in depth: how a failed tool call gets communicated in a way the AI model can actually understand and react to.*

---

## 1. Introduction

### 1.1 What is it?

Tool error handling means catching expected failures inside a tool. The tool then returns them to the model as a clear error result instead of crashing. In MCP that result is a normal tool response with isError set to true and a message in its content. The model reads the message and decides what to do next.

### 1.2 Why does it exist?

Tools touch the real world. Users type wrong ids and databases miss records. External APIs time out and permissions get denied. These failures are expected and common. If they crash the tool the model sees nothing useful. If they come back as clear messages the model can retry with better arguments or try another tool or explain the problem to the user.

### 1.3 Why should you learn it?

Good error messages are part of the prompt the model sees. A specific message such as Order ORD-9999 not found lets the model ask the user to recheck the id. A vague one such as Error executing tool leaves it guessing and it may retry the same failing call again and again.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A GPS that clearly says road closed rerouting is far more useful than one that simply freezes or shows nothing. Clear tool error handling gives an AI model this same kind of actionable information when something goes wrong.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support bot for an online store could only reply sorry something went wrong whenever an order lookup failed. The tool crashed on unknown ids and the model never saw the reason. After the tool started returning Order ORD-1001 not found. Ask the user to check the id. the bot began asking customers for the correct id. Escalations dropped sharply.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tools interact with user input and databases and external services. All of these fail in ordinary and predictable ways. Each failure needs a message the model can act on rather than a stack trace or silence.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool execution error | The tool ran but failed. MCP returns it as a normal result with isError true so the model can read it |
| Protocol error | The request itself was invalid such as an unknown method. MCP returns it as a JSON-RPC error and the model usually never sees it |
| Actionable error message | A specific message that tells the model what went wrong and what it can do next |
| Retryability | Whether trying again could work. A timeout may succeed later but a missing record will not |
| ToolError | The exception class in the MCP Python SDK 2.x for anticipated tool failures. Its message reaches the model |

### 3.2 Fundamental principles

Common tool failures fall into a few groups. They are invalid arguments and records that do not exist and permission problems and downstream services that are slow or down. Each group needs its own clear message. The first three are not worth retrying with the same arguments. The last one often is.

![Invalid arguments external API down and permission denied as common tool failure scenarios](../images/error-handling/1785826611266-373901971.png)

*These are exactly the kinds of expected common failures a well-built tool needs to anticipate and handle gracefully.*

### 3.3 Important components

- Expected failure scenarios that the tool checks for explicitly.
- Message quality. Say what failed and why and what the model or user can do next.
- Retryability. Say clearly when a failure is temporary so the model knows a retry may help.
- Safety. Keep stack traces and secrets and internal hostnames out of messages the model sees.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The tool tries its operation such as calling an external API or reading a database.
> - If the operation fails in an expected way the tool catches the failure.
> - The tool raises ToolError with a clear message. The SDK turns it into a result with isError true.
> - The model reads the message and decides whether to retry with different arguments or use another tool or explain the problem to the user.

### 4.2 Internal processing

In the MCP Python SDK 2.x a ToolError message reaches the model with only a short prefix that names the tool. Any other unhandled exception is treated as a crash. The model then only sees Error executing tool followed by the tool name and the real exception stays in the server log. That keeps internal details private. It also means unhandled errors give the model nothing to work with.

![Something went wrong as a vague message compared with order ORD-1001 not found as a specific one](../images/error-handling/1785826613005-986888863.png)

*This difference in specificity is exactly what determines whether the AI model can respond helpfully or just apologizes vaguely to the user.*

### 4.3 Data flow

When the model sees an error it chooses a path. It can fix its arguments and call again or call a different tool. It can also stop and explain the issue to the user. Messages that hint at the right path such as Order ids look like ORD-1001 make the right choice much more likely.

![An AI model seeing an error deciding whether it is retryable retrying with different arguments or explaining to the user](../images/error-handling/1785826614755-804681830.png)

*This decision is exactly what a clear well-structured error message is meant to support giving the model enough information to choose the right next step.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Inside the server each tool call is wrapped by the SDK. Anticipated failures raised as ToolError become isError results with your message. Crashes become isError results with a generic message and a logged traceback. Protocol problems such as an unknown method become JSON-RPC errors for the client rather than the model.

![A server tool raising an exception the framework catching and wrapping it and an isError true result sent to the client](../images/error-handling/1785826616502-699141921.png)

*This end-to-end handling is exactly what a well-built framework like FastMCP provides automatically converting an unhandled exception into a clean structured error result.*

### 5.2 Component interaction

- Tool results define the structure that an error result follows. An error result is a normal result with isError set to true.
- The MCP Communication Protocol module covers protocol-level error responses which are a different layer from tool errors.
- HTTP status codes and retry mechanisms handle failures between your app and an API. Tool errors handle failures inside the function the model asked you to run.
- Async tools and retry strategies build on this when operations are long running or flaky.

### 5.3 Scalability considerations

Use the same message style across all your tools. For example say what failed and then what to do. The model then learns one pattern instead of many and recovers more reliably.

### 5.4 Where it fits in production

Every production tool needs explicit handling for its realistic failure modes. Unhandled exceptions give the model a generic message and the user a poor experience.

---

## 6. Examples

### 6.1 Beginner example

A bill splitting tool rejects people equal to 0 with a ToolError. A call that misses a required argument is rejected by the SDK's argument validation before the function runs. The example uses an in-process Client so it runs without starting a server.

```python
import asyncio
import logging

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

logging.disable(logging.CRITICAL)
mcp = MCPServer("Calculator")


@mcp.tool()
def split_bill(total: float, people: int) -> str:
    """Split a restaurant bill equally between people."""
    if people < 1:
        raise ToolError("people must be at least 1.")
    return f"Each person pays Rs {total / people:.2f}"


async def main():
    async with Client(mcp) as client:
        for args in [{"total": 1200, "people": 4}, {"total": 1200, "people": 0}, {"total": 1200}]:
            result = await client.call_tool("split_bill", args)
            print(result.is_error, "|", result.content[0].text.splitlines()[0])


asyncio.run(main())
```

Output: the first line is False | Each person pays Rs 300.00. The second is True | Error executing tool split_bill: people must be at least 1. The third is True | Error executing tool split_bill: 1 validation error for split_billArguments.

### 6.2 Intermediate example

A weather tool calls an external API that is down. It catches the connection error and tells the model the failure is temporary. Here an httpx MockTransport simulates the outage so the example runs offline.

```python
import asyncio
import logging

import httpx
from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

logging.disable(logging.CRITICAL)


def weather_service_down(request):
    raise httpx.ConnectError("connection refused", request=request)


http = httpx.Client(transport=httpx.MockTransport(weather_service_down), timeout=5)
mcp = MCPServer("Weather")


@mcp.tool()
def get_weather(city: str) -> str:
    """Get the current weather for a city."""
    try:
        resp = http.get("https://weather.example.com/now", params={"city": city})
        resp.raise_for_status()
    except (httpx.ConnectError, httpx.TimeoutException):
        raise ToolError("Weather service is unreachable right now. This is temporary so retry in a minute.")
    except httpx.HTTPStatusError as err:
        raise ToolError(f"Weather service returned {err.response.status_code} for {city}.")
    return resp.text


async def main():
    async with Client(mcp) as client:
        result = await client.call_tool("get_weather", {"city": "Bhopal"})
        print(result.is_error)
        print(result.content[0].text)


asyncio.run(main())
```

Output: True and then Error executing tool get_weather: Weather service is unreachable right now. This is temporary so retry in a minute.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A payment tool catches a declined card and raises a ToolError that says Card declined by the bank. Ask the user to try another payment method. The model passes this on to the user. A gateway timeout instead returns a message that says the failure is temporary so the agent retries once before giving up.

The same idea works without MCP. With OpenAI function calling you send the error text back as the tool message content. With Anthropic's API you send a tool_result block with is_error set to true.

```python
import json


def run_tool(order_id):
    orders = {"ORD-1001": "shipped"}
    if order_id not in orders:
        return False, f"Order {order_id} not found. Ask the user to check the id."
    return True, f"Order {order_id} is {orders[order_id]}"


ok, text = run_tool("ORD-9999")

openai_tool_message = {"role": "tool", "tool_call_id": "call_abc", "content": text if ok else f"Error: {text}"}

anthropic_tool_result = {
    "role": "user",
    "content": [{"type": "tool_result", "tool_use_id": "toolu_abc", "content": text, "is_error": not ok}],
}

print(json.dumps(openai_tool_message))
print(json.dumps(anthropic_tool_result))
```

Output: the OpenAI tool message with content Error: Order ORD-9999 not found. Ask the user to check the id. Then the Anthropic tool_result block with the same message and "is_error": true.

---

## 7. Code Implementation

### 7.1 Complete implementation

This order lookup server raises ToolError for two expected failures. It also has a refund tool with a bug that crashes. The client calls all of them so you can compare what the model would see. It runs on the MCP Python SDK 2.x where FastMCP is now called MCPServer.

```python
import asyncio
import logging

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

logging.disable(logging.CRITICAL)

ORDERS = {"ORD-1001": "shipped", "ORD-1002": "packed"}
mcp = MCPServer("Orders Server")


@mcp.tool()
def lookup_order(order_id: str) -> str:
    """Look up the current status of an order by its order ID such as ORD-1001."""
    if not order_id.startswith("ORD-"):
        raise ToolError(f"Invalid order id '{order_id}'. Order ids look like ORD-1001.")
    if order_id not in ORDERS:
        raise ToolError(f"Order {order_id} not found. Ask the user to check the id.")
    return f"Order {order_id} is {ORDERS[order_id]}"


@mcp.tool()
def refund_order(order_id: str) -> str:
    """Refund an order."""
    payment_gateway = None
    return payment_gateway.refund(order_id)


async def main():
    async with Client(mcp) as client:
        calls = [
            ("lookup_order", {"order_id": "ORD-1001"}),
            ("lookup_order", {"order_id": "1001"}),
            ("lookup_order", {"order_id": "ORD-9999"}),
            ("refund_order", {"order_id": "ORD-1001"}),
        ]
        for name, args in calls:
            result = await client.call_tool(name, args)
            print(f"is_error={result.is_error!s:<5} {result.content[0].text}")


asyncio.run(main())
```

Output: is_error=False Order ORD-1001 is shipped. Then is_error=True Error executing tool lookup_order: Invalid order id '1001'. Order ids look like ORD-1001. Then is_error=True Error executing tool lookup_order: Order ORD-9999 not found. Ask the user to check the id. The last line is is_error=True Error executing tool refund_order.

### 7.2 Code explanation

- lookup_order checks the id format and whether the order exists. It raises ToolError with a message that tells the model what to do next.
- The SDK prefixes the message with Error executing tool and the tool name and sets isError to true on the result. Python exposes the flag as result.is_error.
- refund_order crashes with an AttributeError. Because it is not a ToolError the model only sees Error executing tool refund_order and the details stay in the server log.
- Client(mcp) connects to the server in-process which is handy for tests. In real use you pass a URL or stdio parameters.

### 7.3 Best coding practices

- Raise ToolError for every failure you can anticipate. Keep unexpected crashes for real bugs.
- Write messages that say what failed and what to do next.
- Say clearly whether a failure is temporary.
- Never put stack traces or secrets or connection strings in a message the model sees.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCPServer in the MCP Python SDK 2.x (called FastMCP in 1.x). It turns ToolError into an isError result and hides the details of unexpected crashes.
- The official MCP SDKs in other languages offer the same isError result type.
- Provider SDKs for function calling where you send error text back as the tool result yourself.

### 8.2 Frameworks

Agent frameworks such as LangGraph and the OpenAI Agents SDK pass tool errors back to the model as tool messages. Many let you choose between sending the error to the model and raising it in your own code.

### 8.3 Tools

MCP Inspector shows whether each tool call returned isError along with the exact message. It is the quickest way to check what the model will see.

### 8.4 When to use each

Handle every failure you can foresee with ToolError. Let the SDK's crash handling act only as a safety net for real bugs. In plain function calling build the error result yourself in the same style.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Clear errors let the model recover by itself instead of getting stuck.
- Specific messages help the model explain problems to users in plain language.
- Hiding crash details keeps internal information private.

### 9.2 Drawbacks

- Listing every realistic failure for each tool takes deliberate design effort.
- Messages written for engineers may confuse the model or the user. They need to be written for the model.

### 9.3 Trade-offs

Deliberate error handling costs some design time for each tool. In return the agent recovers by itself far more often when things go wrong.

### 9.4 Common mistakes

- Letting expected failures crash so the model only sees a generic Error executing tool message.
- Writing vague messages such as failed or error with nothing actionable.
- Returning an error as normal text without isError so the model treats it as a successful answer.
- Leaking stack traces or credentials in error messages.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice handles common failure scenarios explicitly with a clear message for each. It reserves generic crash handling for real bugs.

### 10.2 Optimization techniques

Mark temporary failures as temporary in the message. The model then retries those and stops retrying permanent ones.

### 10.3 Performance recommendations

Validate arguments at the start of the tool and fail fast. That avoids slow downstream calls that are bound to fail.

---

## 11. Real Company Usage

### 11.1 MCP specification

The MCP specification separates protocol errors from tool execution errors. Tool execution errors are reported inside the result with isError set to true so the model can see them and self-correct.

### 11.2 OpenAI

OpenAI's function calling guide has you send the tool output back as a tool message. When a tool fails that message carries the error text so the model can react.

### 11.3 Anthropic

Anthropic's Messages API accepts tool_result blocks with is_error set to true. Its documentation recommends informative error messages so Claude can retry or explain the failure.

### 11.4 LangGraph

LangGraph's prebuilt ToolNode can catch tool exceptions and return them to the model as tool messages instead of stopping the graph.

### 11.5 MCP Python SDK

Version 2 of the MCP Python SDK added ToolError for anticipated failures. It reduces unexpected crashes to a generic message so internal details do not leak to the client.

### 11.6 GitHub

GitHub's official MCP server returns failed operations such as a missing repository as tool errors that the calling agent can read and act on.

### 11.7 Production architecture

A typical production tool validates its arguments first and maps each expected failure to a clear ToolError. It marks temporary failures as retryable. Real crashes are logged with full tracebacks on the server and never shown to the model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an MCP tool that handles three different failure scenarios with clear and distinct error messages.

### 12.2 Step-by-step implementation

1. Build a lookup tool that can fail on an invalid id and a missing record and a downstream timeout.
2. Raise ToolError with its own clear message for each failure and say which ones are temporary.
3. Test each scenario with an in-process Client and print is_error and the message.
4. Add a deliberate bug and confirm the model only sees the generic crash message.
5. Open the server in MCP Inspector and check what each failure looks like there.

### 12.3 Production-ready approach

A production-ready approach covers every realistic failure with a specific ToolError. It marks temporary errors clearly and keeps internal details in server logs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an expected failure that was never caught. The model then sees only Error executing tool and retries blindly or gives up.

### 13.2 Debugging techniques

When a tool returns a confusing error check the server log for the original exception. Then decide whether that case deserves its own ToolError with a clear message.

### 13.3 Monitoring

Track tool errors by tool and by failure type. Track how often the model succeeds on its next call after an error. That shows whether your messages actually help.

### 13.4 Logging

Log every failed tool call with its arguments and the full exception on the server side. Mask personal data in those logs.

### 13.5 Security

Never return stack traces or credentials or internal URLs to the model. Anything in a tool result can end up in the model's reply to a user.

### 13.6 Cost optimization

Clear errors cut wasted retries. Each blind retry costs another model call and another tool call.

---

## 14. Summary

### 14.1 Key takeaways

- Tool errors should come back as clear results with isError true and not as crashes.
- Specific and actionable messages let the model recover or explain the problem.
- In the MCP Python SDK 2.x raise ToolError for anticipated failures. Other exceptions reach the model only as a generic message.

### 14.2 Important points to remember

- A vague message gives the model little to work with while a specific one enables a helpful reply.
- Say clearly whether a failure is temporary.
- Keep internal details out of error messages.
- Function calling with OpenAI or Anthropic follows the same idea with tool messages or is_error tool results.

### 14.3 Quick revision

Tool error handling catches expected failures and returns clear isError results that let the model retry or explain instead of getting stuck. In the MCP Python SDK 2.x use ToolError for anticipated failures. Apply the same message style when you send tool results through OpenAI or Anthropic function calling.

