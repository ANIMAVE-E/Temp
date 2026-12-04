# MCP Responses

*AI Engineer › MCP › MCP Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/responses

The previous lesson covered requests. This lesson covers responses. A response is the message that completes a request. It carries either a result or an error.

![A response message carrying either a result or an error](../images/responses/1785824538620-541125665.png)

*This diagram shows the anatomy of a response message.*

---

## 1. Introduction

### 1.1 What is it?

A response is the JSON-RPC message sent back for one request. It copies the request's id. It contains a result when the request succeeded or an error when it failed. It has no method field. That is how you tell it apart from a request.

MCP has two levels of failure and this is the most important idea in the lesson. A protocol error is a JSON-RPC error response. It means the request itself could not be handled. Examples are an unknown method or bad params or an unknown resource. A tool execution error is different. The tools/call request worked at the protocol level but the tool failed. The server sends a normal result with isError set to true and an explanation in the content. The model can read that explanation and try again.

### 1.2 Why does it exist?

The caller needs a clear outcome. Without one a client might act on data that never arrived or keep waiting for an answer that will never come. The result or error rule gives every request exactly one clear ending.

### 1.3 Why should you learn it?

Most bugs in MCP clients come from handling responses badly. A common one is treating a tool result with isError true as a success. Another is crashing on a protocol error that should have been shown to the user. Knowing both failure levels lets you build an agent that recovers well.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Asking a bank teller for your account balance gets you either the number you asked for or a clear explanation of why they cannot provide it. A response works the same way always carrying either the requested result or a clear error explaining what went wrong.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application that cannot tell a successful tool call from a failed one acts on wrong data. Suppose a booking tool fails and the client ignores isError. The model may tell the user that the ticket is booked. A clear response structure and a client that checks it prevent this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every request needs a definite outcome. The response carries that outcome back to the caller. It also carries enough detail for the caller to decide what to do next.

---

## 3. Core Concepts

### 3.1 Key terminology

| Field | Meaning |
|---|---|
| id | Copied from the request so the client can match the two |
| result | Present on success. Its shape depends on the method |
| error | Present on a protocol failure. It has a code and a message and optional data |
| error.code | A number. -32700 parse error. -32600 invalid request. -32601 method not found. -32602 invalid params. -32603 internal error |
| isError | A field inside a tools/call result. true means the tool ran but failed |
| content | The list of text or image or audio or resource items in a tool result |
| structuredContent | An optional JSON object in a tool result for code to read |

### 3.2 Fundamental principles

A response is built from the id of its request plus either a result or an error. Never both. For tools/call the result has its own success flag called isError. So a client must check two things. Did a result arrive. And if it did was isError false.

![A response composed of an id matching the original request a result on success and an error on failure](../images/responses/1785801083594-387749144.png)

*Every response is an id plus a result or an error.*

### 3.3 Important components

- The id links the response to its request.
- The result carries the data on success.
- The error carries a code and a message when the request could not be handled.
- Inside a tool result the isError flag and the content explain a failure the model can act on.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The server finishes processing a request.
> - If the request was handled it builds a response with the same id and a result.
> - If the request could not be handled it builds a response with the same id and an error with a code and a message.
> - For tools/call a tool that fails still produces a result. The result has isError set to true and the content says what went wrong.
> - The client matches the response to its pending request by id. It then checks for an error and for isError before it uses the data.

### 4.2 Internal processing

A server either handles a request and returns a result or cannot handle it and returns an error. The table shows which failures land where in the Python SDK.

| Situation | What the client receives |
|---|---|
| Tool ran and returned a value | result with isError false |
| Tool raised ToolError with a message | result with isError true and your message in content |
| Tool crashed with any other exception | result with isError true and only a generic message. The details stay in the server log |
| Arguments failed the input schema | result with isError true and the validation message |
| Unknown method | error with code -32601 |
| Unknown resource uri | error with code -32602 |

![A server processing a request either succeeding into a response with result or failing into a response with error](../images/responses/1785801085119-662405341.png)

*A request ends in a result or an error.*

### 4.3 Data flow

The client keeps each pending request by id. When a response arrives with that id the client resolves the waiting call. It then decides what the outcome means. A protocol error usually goes to the developer or the user. A tool error usually goes back to the model as the tool's output so it can correct itself.

![A request with id 7 being tracked as pending and a response with id 7 arriving to be matched and resolved](../images/responses/1785801086559-813528908.png)

*Matching by id resolves the right pending request.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A valid response has either a result or an error and never both. A client therefore checks one field first. If error is present it handles the failure. Otherwise it reads the result and for tools/call it also checks isError.

![A response having either a result or an error never both](../images/responses/1785801088093-222479731.png)

*Result or error and never both.*

### 5.2 Component interaction

- The next lesson covers capabilities. Capabilities are the features a client and server agree to support when the connection starts.
- Module 4 MCP Communication Protocol covers response messages and error responses in more depth.
- Module 7 MCP Tools returns to tool results and how tool failures are reported to the model.
- In the 2026-07-28 revision every result also carries a resultType field. complete means a normal result. input_required means the server needs more input and the client should retry with it.

### 5.3 Scalability considerations

Responses are matched by id so a server can answer requests in any order. A slow tool call does not hold back a fast tools/list on the same connection.

### 5.4 Where it fits in production

Every tool call and resource read and discovery step ends with exactly one response. In production you count them by outcome. Success and tool error and protocol error each tell you something different.

---

## 6. Examples

### 6.1 Beginner example

A raw success response. The script calls train_name over stdio and prints the reply exactly as it arrived. The server is shown first.

```python
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

mcp = MCPServer("rail")

TRAINS = {"12951": "Mumbai Rajdhani", "12002": "Bhopal Shatabdi"}


@mcp.tool()
def train_name(number: str) -> str:
    """Return the name of an Indian Railways train by its number."""
    if number not in TRAINS:
        raise ToolError(f"No train with number {number}. Check the 5 digit number.")
    return TRAINS[number]


@mcp.tool()
def fare(distance_km: int) -> str:
    """Estimate a fare. This one has a bug."""
    return f"Rs {1000 // (distance_km - distance_km)}"


if __name__ == "__main__":
    mcp.run()
```

```python
import json
import subprocess
import sys

server = subprocess.Popen(
    [sys.executable, "rail_server.py"],
    stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True,
)


def request(message):
    server.stdin.write(json.dumps(message) + "\n")
    server.stdin.flush()
    if "id" in message:
        return json.loads(server.stdout.readline())


request({"jsonrpc": "2.0", "id": 1, "method": "initialize",
         "params": {"protocolVersion": "2025-11-25", "capabilities": {},
                    "clientInfo": {"name": "raw-client", "version": "1.0"}}})
request({"jsonrpc": "2.0", "method": "notifications/initialized"})

ok = request({"jsonrpc": "2.0", "id": 2, "method": "tools/call",
              "params": {"name": "train_name", "arguments": {"number": "12951"}}})
print(json.dumps(ok))
server.stdin.close()
server.wait()
```

```text
{"jsonrpc": "2.0", "id": 2, "result": {"content": [{"text": "Mumbai Rajdhani", "type": "text"}], "isError": false, "structuredContent": {"result": "Mumbai Rajdhani"}}}
```

The id is 2 like the request. content holds text for the model. structuredContent holds the same value as JSON for code. isError is false.

### 6.2 Intermediate example

The two kinds of failure side by side. The first call names a train that does not exist. The tool raises ToolError so the reply is a normal result with isError true. The second request asks for a resource the server does not have. That is a protocol error with code -32602.

```python
import json
import subprocess
import sys

server = subprocess.Popen(
    [sys.executable, "rail_server.py"],
    stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True,
)


def request(message):
    server.stdin.write(json.dumps(message) + "\n")
    server.stdin.flush()
    if "id" in message:
        return json.loads(server.stdout.readline())


request({"jsonrpc": "2.0", "id": 1, "method": "initialize",
         "params": {"protocolVersion": "2025-11-25", "capabilities": {},
                    "clientInfo": {"name": "raw-client", "version": "1.0"}}})
request({"jsonrpc": "2.0", "method": "notifications/initialized"})

tool_failed = request({"jsonrpc": "2.0", "id": 2, "method": "tools/call",
                       "params": {"name": "train_name", "arguments": {"number": "99999"}}})
print("tool error    :", json.dumps(tool_failed))

protocol_failed = request({"jsonrpc": "2.0", "id": 3, "method": "resources/read",
                           "params": {"uri": "file:///timetable.csv"}})
print("protocol error:", json.dumps(protocol_failed))
server.stdin.close()
server.wait()
```

```text
tool error    : {"jsonrpc": "2.0", "id": 2, "result": {"content": [{"text": "Error executing tool train_name: No train with number 99999. Check the 5 digit number.", "type": "text"}], "isError": true}}
protocol error: {"jsonrpc": "2.0", "id": 3, "error": {"code": -32602, "message": "Unknown resource: file:///timetable.csv", "data": {"uri": "file:///timetable.csv"}}}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production agent loop sends tool errors back to the model as the tool output. The model reads No train with number 99999 and asks the user for the right number. Protocol errors are logged and shown as a connection or configuration problem. Each failure goes to the party that can fix it.

---

## 7. Code Implementation

### 7.1 Complete implementation

A common first attempt wraps call_tool in a try block and treats any return as success. That misses tool errors because they do not raise. This helper handles all three outcomes.

```python
import asyncio

from mcp import Client
from mcp.shared.exceptions import MCPError

from rail_server import mcp


async def call_tool_safely(client, name, arguments):
    try:
        result = await client.call_tool(name, arguments)
    except MCPError as exc:
        return {"ok": False, "kind": "protocol", "code": exc.error.code, "detail": exc.error.message}
    text = result.content[0].text if result.content else ""
    if result.is_error:
        return {"ok": False, "kind": "tool", "detail": text}
    return {"ok": True, "data": text}


async def main():
    async with Client(mcp) as client:
        for args in ({"number": "12002"}, {"number": "99999"}):
            print(await call_tool_safely(client, "train_name", args))
        print(await call_tool_safely(client, "fare", {"distance_km": 700}))
        try:
            await client.read_resource("file:///timetable.csv")
        except MCPError as exc:
            print("read_resource failed:", exc.error.code, exc.error.message)


asyncio.run(main())
```

```text
{'ok': True, 'data': 'Bhopal Shatabdi'}
{'ok': False, 'kind': 'tool', 'detail': 'Error executing tool train_name: No train with number 99999. Check the 5 digit number.'}
{'ok': False, 'kind': 'tool', 'detail': 'Error executing tool fare'}
read_resource failed: -32602 Unknown resource: file:///timetable.csv
```

The fare tool crashes with a ZeroDivisionError. The client sees only Error executing tool fare. The full traceback goes to the server log on stderr. The SDK does this on purpose so internal details do not leak to clients.

### 7.2 Code explanation

- MCPError is raised for protocol errors. exc.error has the code and message.
- A tool failure does not raise. call_tool returns a result and result.is_error is True.
- ToolError on the server lets you choose the message the model sees. Any other exception gives a generic message.
- read_resource and get_prompt have no isError flag. Their failures are protocol errors and raise MCPError.

### 7.3 Best coding practices

- Check for protocol errors and for isError on every tool call.
- Raise ToolError with a message that tells the model how to fix the call. Say which argument was wrong and what a valid value looks like.
- Do not put stack traces or secrets in error messages. Log them on the server instead.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs. The Python SDK raises MCPError for protocol errors and returns tool errors as results with is_error set.
- General JSON-RPC libraries. They handle the result and error envelope but know nothing about isError.

### 8.2 Frameworks

Agent frameworks usually pass tool errors to the model as the tool output so the model can react. Check how your framework treats isError. Some raise an exception instead and you may want to change that.

### 8.3 Tools

MCP Inspector shows the full response for every request. A tool error appears as a normal result with isError true. A protocol error appears as an error object with its code.

### 8.4 When to use each

Use SDK error handling in application code. Look at raw responses when you are unsure whether a failure was a protocol error or a tool error.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Every request gets a clear outcome.
- Standard error codes make protocol failures easy to classify.
- Tool errors as results let the model recover without a human.

### 9.2 Drawbacks

- Clients that ignore isError treat failed tool calls as successes.
- Vague messages such as Something went wrong leave the model and the developer with nothing to act on.

### 9.3 Trade-offs

MCP splits failures into two levels. That adds one more thing to check. In return the model sees the failures it can fix and the developer sees the ones only a developer can fix.

### 9.4 Common mistakes

- Reading result.content without checking is_error.
- Raising a plain exception in a tool and expecting the model to see its message. Use ToolError for messages the model should read.
- Sending a stack trace or a connection string in an error message.
- Retrying a protocol error such as method not found. It will fail the same way every time.

---

## 10. Best Practices

### 10.1 Industry standards

Check for an error before trusting a result. Use the standard JSON-RPC codes for protocol failures and isError for tool failures.

### 10.2 Optimization techniques

Write error messages for the reader who will act on them. A tool error for the model should say what to change. A protocol error for a developer should name the method or uri that failed.

### 10.3 Performance recommendations

Fail fast. If a server already knows a request cannot succeed it should return an error at once instead of letting the client wait for a timeout.

---

## 11. Real Company Usage

### 11.1 Anthropic

The MCP specification from Anthropic separates protocol errors from tool execution errors and says tool errors belong in the result with isError. That lets the model see them and self correct.

### 11.2 OpenAI

The OpenAI Agents SDK passes MCP tool results to the model as tool output. A tool error reaches the model so it can try a different call.

### 11.3 Python SDK

The official Python SDK hides the details of unexpected tool crashes from clients and logs them on the server. Only ToolError messages are passed through. This is the behaviour shown in 7.1.

### 11.4 MCP Inspector

MCP Inspector shows isError results and error objects separately. It is the quickest way to see which level a failure happened at.

### 11.5 GitHub

The official GitHub MCP server returns tool errors such as a missing repository or a permission problem as tool results. The agent can then explain the problem or try another repository.

### 11.6 Coding assistants

Claude Code and VS Code and Cursor all show tool errors in their chat view. The model usually explains the error and tries again in the next step.

### 11.7 Production architecture

A typical production client wraps every tool call in a helper like call_tool_safely. Tool errors go back to the model. Protocol errors go to logs and alerts. Successes go on to the next step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server with a tool that can fail in an expected way and one that can crash. Then write a client that handles every outcome.

### 12.2 Step-by-step implementation

1. Write a tool that raises ToolError for bad input and returns a value for good input.
2. Write a second tool with a bug that raises an unexpected exception.
3. Call both with Client(mcp) and print is_error and the content for each call.
4. Read a resource that does not exist and catch the MCPError. Print its code.
5. Check the server log and confirm the crash traceback appears there and not in the client.

### 12.3 Production-ready approach

In production route each outcome to the right place. Tool errors go to the model. Protocol errors go to monitoring. Count both kinds per tool so you can spot a failing backend early.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is client code that reads the content of a tool result without checking is_error. The failure message is then treated as real data. Another is a tool that raises a plain exception so the model sees only a generic message and cannot fix its call.

### 13.2 Debugging techniques

When the agent behaves strangely after a tool call look at the raw response. Check whether it was an error object or a result with isError true. Then read the server log for the matching request.

### 13.3 Monitoring

Track the rate of tool errors and protocol errors per tool. A rise in one tool usually points to a single backend or a bad schema.

### 13.4 Logging

Log every error with the request id and method and tool name. Log full tracebacks on the server and keep them out of responses.

### 13.5 Security

Do not leak internal details in error messages. Stack traces and file paths and connection strings help attackers. The Python SDK hides crash details by default. Keep that behaviour and send only safe messages with ToolError.

### 13.6 Cost optimization

Clear tool errors save tokens. A model that reads a precise error usually fixes the call in one more step instead of several blind retries.

---

## 14. Summary

### 14.1 Key takeaways

- A response copies the request id and has either a result or an error.
- Protocol errors are JSON-RPC errors with standard codes.
- Tool execution errors are results with isError true so the model can see them.

### 14.2 Important points to remember

- Check for an error and for isError before trusting a tool result.
- Use ToolError for messages the model should read and log crashes on the server.
- The next lesson covers capabilities.

### 14.3 Quick revision

A response completes a request. It carries a result or an error and the same id. Protocol failures use JSON-RPC error codes. Tool failures come back as results with isError true. The next lesson covers capabilities that a client and server agree on when the connection starts.

