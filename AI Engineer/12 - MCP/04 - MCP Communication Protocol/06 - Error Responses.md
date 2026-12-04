# Error Responses in MCP

*AI Engineer › MCP › MCP Communication Protocol* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/error-responses

The previous lesson covered message ids. This lesson covers error responses specifically within MCP going beyond the generic JSON-RPC error structure covered in the response messages lesson to examine MCP-specific failure patterns.

![Errors split into protocol level and application level](../images/error-responses/1785824650349-734795572.png)

*This diagram shows the two error levels covered in this lesson.*

---

## 1. Introduction

### 1.1 What is it?

MCP has two distinct levels of errors: protocol-level errors using standard JSON-RPC error codes and application-level errors like a failed tool execution communicated differently within a successful response.

### 1.2 Why does it exist?

Distinguishing these two error levels matters because a protocol-level error means the request itself was malformed while an application-level error means the request was valid but the actual operation failed.

### 1.3 Why should you learn it?

Confusing these two error levels is a common source of bugs so understanding the distinction clearly is essential for building reliable MCP clients and servers.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant order can fail in two very different ways: the order form itself might be filled out incorrectly or the form might be perfectly valid but the kitchen runs out of the requested dish. MCP's two error levels work the same way a malformed request versus a valid request that still could not be fulfilled.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application needs to know whether a failed tool call means the request itself was wrong worth fixing and retrying differently or whether the underlying operation genuinely could not succeed worth explaining to the user instead.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Treating every failure the same way without distinguishing protocol from application errors leads to poor error handling and confusing behavior for the end user.

---

## 3. Core Concepts

### 3.1 Key terminology

| Error Level | Meaning |
|---|---|
| Protocol-level error | The request itself was malformed using a standard JSON-RPC error code |
| Application-level error | The request was valid but the actual tool execution failed |
| isError flag | Marks a tool result as representing an application-level failure |

### 3.2 Fundamental principles

Protocol-level errors use standard JSON-RPC error codes while application-level errors like a failed tool execution are communicated differently within an otherwise successful response.

![Errors split into protocol level using standard JSON-RPC codes and application level covering tool execution failures](../images/error-responses/1785822573895-859587546.png)

*This split is exactly the key distinction this lesson is built around and confusing the two is one of the most common mistakes in MCP client and server implementations.*

### 3.3 Important components

- Protocol-level errors covered in this lesson as malformed request scenarios.
- Application-level errors covered here as valid requests that still failed to execute successfully.
- The isError flag covered here as how MCP specifically signals an application-level tool failure.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A server receives a request and first checks whether it is well-formed valid JSON-RPC.
> - If malformed it returns a protocol-level error response using a standard code.
> - If well-formed the server attempts to execute the actual operation such as running a tool.
> - If that execution fails the server returns a successful response with isError set to true rather than a protocol-level error.

### 4.2 Internal processing

When a tool call itself fails during execution MCP represents this as isError set to true within the result rather than as a protocol-level error response.

![A tool call failing marked with isError true in the result distinct from a protocol error response](../images/error-responses/1785822575527-542068485.png)

*This distinction is exactly why an AI model can still see and reason about a failed tool call since it arrives as a normal successful response carrying error information not a protocol-level failure.*

### 4.3 Data flow

Under the 2025-11-25 specification an unknown tool name is a protocol error answered with -32602. Failures inside a valid tool call are application-level errors returned with isError true. These include argument values that fail validation (so the model can correct them and try again) a permission being denied by a backend API or a business rule that blocks the action. Some SDKs such as the Python SDK 2.x also report an unknown tool as an isError result so a robust client handles both shapes.

![Invalid arguments tool not found and permission denied as common MCP error scenarios](../images/error-responses/1785822577270-411282569.png)

*These are common failures a well-built MCP server must report clearly. Bad argument values and denied permissions come back as tool results with isError true so the model can read them while malformed requests get a JSON-RPC error.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When a client receives an error it needs to decide whether the failure is retryable retrying with backoff or whether it should be surfaced directly to the user or AI model instead.

![A client receiving an error deciding whether it is retryable and retrying with backoff or surfacing it to the user or AI model](../images/error-responses/1785822578775-196612098.png)

*This recovery decision is exactly what a well-built client needs to make for every error it encounters whether protocol-level or application-level.*

### 5.2 Component interaction

- The next lesson covers batching which bundled several requests into one array in the 2025-03-26 revision and was removed later.
- This connects directly to tool results covered in Module 7 MCP Tools where the isError flag is part of every tools/call result.
- It also connects to response messages covered earlier in this module that introduced the standard protocol-level error structure.

### 5.3 Scalability considerations

Besides the five standard JSON-RPC codes MCP defines a few of its own in the -32000 to -32099 server error range. The 2025-11-25 revision uses -32042 when a URL elicitation is required and the 2026-07-28 revision adds codes such as -32022 for an unsupported protocol version. Earlier revisions used -32002 for a resource that was not found while the current Python SDK reports it as -32602 Invalid params. Distinguishing protocol from application errors lets a system apply different retry and recovery logic to each category.

### 5.4 Where it fits in production

Every production MCP client needs to correctly handle both error levels to behave reliably under real-world failure conditions.

---

## 6. Examples

### 6.1 Beginner example

A simple protocol-level error triggered by an invalid method name.

```json
{
  "jsonrpc": "2.0",
  "id": 3,
  "error": {
    "code": -32601,
    "message": "Method not found"
  }
}
```

The client sent a request with the method tool/call instead of tools/call. The server cannot process it at all so there is no result only an error with the standard -32601 code.

### 6.2 Intermediate example

An application-level error where a tool call succeeds at the protocol level but fails during actual execution due to invalid arguments.

```json
{
  "jsonrpc": "2.0",
  "id": 4,
  "result": {
    "content": [{"type": "text", "text": "Date must be in YYYY-MM-DD format. Got 31/12/2026."}],
    "isError": true
  }
}
```

At the protocol level this is a normal successful response with a result. The isError flag and the readable text tell the model that the tool failed and why so it can fix the date and call the tool again.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production AI assistant treats a protocol-level error as a definite client-side bug worth logging urgently while an application-level tool failure like isError true gets shown to the AI model to reason about and potentially retry differently.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable illustration using the official MCP Python SDK 2.x that produces a success an application-level error and a protocol-level error.

```python
import asyncio
import logging

from mcp.client import Client
from mcp.server import MCPServer
from mcp.server.mcpserver.exceptions import ToolError
from mcp.shared.exceptions import MCPError

logging.disable(logging.CRITICAL)

mcp = MCPServer("calculator")


@mcp.tool()
def divide(a: float, b: float) -> float:
    """Divide a by b."""
    if b == 0:
        raise ToolError("Cannot divide by zero. Pass a non zero value for b.")
    return a / b


async def main():
    async with Client(mcp) as client:
        ok = await client.call_tool("divide", {"a": 10, "b": 4})
        print("success:", ok.is_error, ok.content[0].text)

        failed = await client.call_tool("divide", {"a": 10, "b": 0})
        print("application error:", failed.is_error, failed.content[0].text)

        try:
            await client.read_resource("file:///does-not-exist")
        except MCPError as error:
            print("protocol error:", error.code, error.error.message)


asyncio.run(main())

# Output:
# success: False 2.5
# application error: True Error executing tool divide: Cannot divide by zero. Pass a non zero value for b.
# protocol error: -32602 Unknown resource: file:///does-not-exist

```

### 7.2 Code explanation

- Raising ToolError inside the tool tells MCPServer to send a normal tools/call result with isError true and the error text so the model can read it.
- The client sees this as a result object (failed.is_error is True) not as an exception because the request itself was valid.
- Reading a resource that does not exist is a protocol-level failure. Over a real transport it arrives as a JSON-RPC error response and the client raises it as MCPError carrying the code -32602.

### 7.3 Best coding practices

- Use isError for expected application-level failures that the AI model might reasonably need to reason about or retry.
- Reserve protocol-level errors specifically for genuinely malformed or invalid requests.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCPServer in the Python SDK 2.x (the new name of FastMCP) where raising ToolError produces an isError result with your message.
- The official MCP SDKs which raise protocol-level error responses as exceptions on the client side such as MCPError in Python.

### 8.2 Frameworks

Agent frameworks typically surface application-level tool errors directly to the AI model letting it decide how to respond.

### 8.3 Tools

MCP Inspector clearly distinguishes a protocol-level error from an application-level isError result during manual testing.

### 8.4 When to use each

Use isError for any failure the AI model should be able to see and potentially react to and a protocol-level error only for genuinely malformed requests.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Distinguishing error levels lets the AI model reason about application failures directly rather than treating every failure as an opaque crash.
- Protocol-level errors give a clear standard signal for genuinely malformed requests.

### 9.2 Drawbacks

- Developers new to MCP sometimes confuse the two error levels misusing one for the other.
- Application-level errors require careful deliberate handling in every tool implementation.

### 9.3 Trade-offs

This two-level error model trades some added conceptual complexity for much better AI model visibility into and reasoning about application-level failures.

### 9.4 Common mistakes

- Using a protocol-level error for what is actually an application-level tool failure hiding it from the AI model's reasoning.
- Forgetting to set isError on a genuinely failed tool result making it look like a successful call.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses isError consistently for application-level tool failures reserving protocol errors strictly for malformed requests.

### 10.2 Optimization techniques

Write clear actionable error text within isError results since the AI model relies on this text to decide how to proceed.

### 10.3 Performance recommendations

Fail fast at the protocol level for genuinely malformed requests avoiding wasted processing on requests that could never succeed.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic created MCP in November 2024 and its specification defines the split between protocol errors and tool execution errors. Claude hosts pass an isError tool result back to the model so it can explain or retry.

### 11.2 OpenAI

The OpenAI Agents SDK sends MCP tool output including failed results back to the model as the tool call output. This is why a clear isError message matters more than a stack trace.

### 11.3 Google

Google co-maintains the official Go SDK for MCP and Gemini CLI can connect to MCP servers. Both distinguish JSON-RPC errors from tool results that carry isError.

### 11.4 Microsoft

Microsoft co-maintains the official C# SDK and GitHub Copilot in VS Code can use MCP servers in agent mode. A tool failure there shows up as tool output the agent can react to rather than a broken connection.

### 11.5 Amazon

AWS Labs publishes open source MCP servers for AWS services on GitHub. Cloud API failures such as a missing permission are natural application-level errors for tools like these.

### 11.6 Block

Block built its open source agent Goose around MCP extensions. Goose surfaces extension tool failures to its model so it can choose a different approach.

### 11.7 Production architecture

A typical production system applies different appropriately scoped handling and monitoring to protocol-level errors versus application-level tool failures.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a tool that produces both a protocol-level error and an application-level isError result under different failure conditions.

### 12.2 Step-by-step implementation

1. Send a malformed request and confirm the server returns a proper protocol-level error.
2. Send a well-formed request that triggers a deliberate application-level failure inside the tool.
3. Confirm this second case returns a successful response with isError set to true.
4. Write client-side logic that handles each error level appropriately and differently.

### 12.3 Production-ready approach

A production-ready approach handles both error levels explicitly and distinctly never collapsing them into one generic failure path.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is letting an unexpected exception escape a tool. MCPServer still returns isError true but the text can be a generic line such as Error executing tool divide that gives the model nothing to act on. Catch expected failures and raise ToolError with a clear actionable message instead.

### 13.2 Debugging techniques

When investigating an unexpected failure first determine which error level actually occurred before digging further.

### 13.3 Monitoring

Track protocol-level and application-level error rates separately since each points to a very different kind of underlying problem.

### 13.4 Logging

Log the specific error level alongside every failure making post-incident analysis significantly clearer.

### 13.5 Security

Avoid leaking internal implementation details through application-level error text especially for externally facing tools.

### 13.6 Cost optimization

Clear error level distinction reduces wasted engineering time triaging failures that turn out to be simple expected application-level scenarios.

---

## 14. Summary

### 14.1 Key takeaways

- MCP has two error levels: protocol-level for malformed requests and application-level for failed tool executions.
- Application-level failures use isError true within an otherwise successful response.
- This distinction lets the AI model reason about failed tool calls directly.

### 14.2 Important points to remember

- Reserve protocol-level errors strictly for genuinely malformed requests.
- Handle both error levels explicitly and distinctly in both client and server code.
- The next lesson covers batching sending multiple requests together.

### 14.3 Quick revision

MCP distinguishes protocol-level errors for malformed requests from application-level errors marked with isError true for failed tool executions the AI model can still reason about. The next lesson covers batching sending multiple requests together.

