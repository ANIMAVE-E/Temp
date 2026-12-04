# JSON-RPC in MCP

*AI Engineer › MCP › MCP Communication Protocol* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/json-rpc

Module 3 covered MCP architecture at a system design level: hosts, servers, communication, transports and multi-server systems. Module 4 now covers the communication protocol itself in full technical depth, starting with JSON-RPC, the message format MCP is built on.

![JSON-RPC 2.0 as lightweight and transport agnostic](../images/json-rpc/1785824642696-282336697.png)

*This diagram shows JSON-RPC the message format MCP is built on.*

---

## 1. Introduction

### 1.1 What is it?

JSON-RPC 2.0 is a small, existing remote procedure call standard that encodes every message as a JSON object. Its specification was published in 2010 and fits on a few pages. MCP uses it as the format for every message it sends, and adds its own method names such as tools/list and tools/call on top.

### 1.2 Why does it exist?

JSON-RPC existed as a proven, well understood standard long before MCP. The Language Server Protocol that powers code editors already used it for client and server messages, and MCP's design openly took inspiration from that protocol.

### 1.3 Why should you learn it?

Every message concept introduced back in Module 2 requests responses and notifications is literally JSON-RPC so understanding this format directly deepens your understanding of everything covered so far.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Building a new house on a foundation type that has been used and proven for decades is far safer than inventing an entirely new construction method. MCP chose JSON-RPC as its foundation for the same reason a proven well-understood standard rather than a risky untested new format.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Inventing a brand new message protocol from scratch would mean building new parsing libraries new tooling and new documentation for every single programming language MCP needed to support. Reusing JSON-RPC meant this work was already done.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Understanding that MCP is built on an existing standard not a bespoke invention explains why so many mature existing tools and libraries can be reused directly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| JSON-RPC | A lightweight remote procedure call protocol encoded in JSON |
| Remote procedure call | Calling a function on another system as if it were local |
| jsonrpc field | The string "2.0" that must appear on every message |
| Request | A message with method and id that expects exactly one response |
| Notification | A message with method and no id, so the receiver never replies |
| Response | A message with the request's id and exactly one of result or error |
| Error object | An object with an integer code, a message string and optional data |

### 3.2 Fundamental principles

JSON-RPC specifically version 2.0 is lightweight transport agnostic and human readable three properties that made it an excellent fit for MCP.

JSON-RPC has only three kinds of message. A request names a method, may carry params and has an id. A notification looks like a request without an id, and no reply is ever sent to it. A response repeats the id of the request it answers and carries either result on success or error on failure, never both. MCP adds a few rules of its own: an id must be a string or an integer and never null, and the same side must not reuse an id within a session.

![JSON-RPC 2.0 as lightweight transport agnostic and human readable](../images/json-rpc/1785822119191-543365001.png)

*These three properties are exactly why JSON-RPC was such a natural fit for MCP a protocol that itself needed to stay simple and support multiple different transports covered back in Module 3.*

### 3.3 Important components

- The jsonrpc version field covered in this lesson as present on every single message.
- The choice to reuse an existing standard covered here as a deliberate design decision.
- The message object shape covered here as the exact structure every message follows.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - MCP's designers needed a message format that was simple well-understood and worked over multiple transports.
> - JSON-RPC 2.0 already satisfied all three requirements having been used successfully in many other systems for years.
> - MCP adopted JSON-RPC directly as its message layer adding MCP-specific method names and parameter shapes on top.
> - This meant existing JSON-RPC parsing logic and tooling could be reused directly by MCP SDK implementations.

### 4.2 Internal processing

MCP chose to build on an existing proven JSON-RPC standard rather than inventing a custom binary protocol from scratch.

![A custom binary protocol compared with the existing proven JSON-RPC and why MCP chose JSON-RPC](../images/json-rpc/1785822125067-479056746.png)

*This decision is exactly why so much existing JSON tooling debugging and parsing infrastructure works directly with MCP traffic with no MCP-specific tooling required at the message level.*

### 4.3 Data flow

Every JSON-RPC message has the jsonrpc field. A request adds method, id and optional params. A response adds the matching id and either result or error. The error object always has a numeric code and a message, and the specification reserves these codes: -32700 parse error, -32600 invalid request, -32601 method not found, -32602 invalid params and -32603 internal error. Codes from -32000 to -32099 are left for server defined errors, and MCP uses some of them for its own cases.

![A JSON-RPC object with a jsonrpc version field an id method and params or a result and error](../images/json-rpc/1785822127555-793776539.png)

*This exact object shape is precisely the structure already introduced in the messages requests and responses lessons back in Module 2 now traced back to its true origin as the JSON-RPC standard.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Because MCP reuses JSON-RPC directly existing JSON-RPC libraries and general JSON tooling can be reused by MCP SDK implementations without needing MCP-specific replacements.

![Existing JSON-RPC libraries and existing JSON tooling both being reused directly by MCP SDKs](../images/json-rpc/1785822129287-24545278.png)

*This reuse is exactly the practical payoff of building on an established standard rather than inventing something entirely new.*

### 5.2 Component interaction

- The next lesson covers request messages, examining their exact anatomy in much greater technical depth than Module 2 did.
- This grounds the messages, requests and responses lessons from Module 2 in their actual JSON-RPC foundation.
- The batching lesson later in this module covers JSON-RPC batches. MCP added batch support in the 2025-03-26 revision and removed it again in 2025-06-18, so current MCP sends one message at a time.

### 5.3 Scalability considerations

Building on a mature standard means JSON-RPC's existing performance characteristics and edge cases are already well understood across the industry.

### 5.4 Where it fits in production

Every single MCP message sent in production across every transport and every server is a JSON-RPC 2.0 message underneath.

---

## 6. Examples

### 6.1 Beginner example

Here is real traffic captured from a small MCP server over stdio. The server is a calculator with one add tool. Save it as server.py, then run the capture script next to it. Lines starting with >> are what the client sent and lines starting with << are what the server answered.

```python
from mcp.server.mcpserver import MCPServer

server = MCPServer("calculator")


@server.tool()
def add(a: int, b: int) -> int:
    """Add two numbers."""
    return a + b


if __name__ == "__main__":
    server.run()
```

```python
import json
import subprocess
import sys

proc = subprocess.Popen([sys.executable, "server.py"], stdin=subprocess.PIPE,
                        stdout=subprocess.PIPE, text=True)


def exchange(message: dict) -> None:
    line = json.dumps(message)
    print(">>", line)
    proc.stdin.write(line + "\n")
    proc.stdin.flush()
    if "id" in message:
        print("<<", proc.stdout.readline().strip())


exchange({"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {
    "protocolVersion": "2025-11-25", "capabilities": {},
    "clientInfo": {"name": "capture", "version": "1.0"}}})
exchange({"jsonrpc": "2.0", "method": "notifications/initialized"})
exchange({"jsonrpc": "2.0", "id": 2, "method": "tools/call",
          "params": {"name": "add", "arguments": {"a": 2, "b": 3}}})
exchange({"jsonrpc": "2.0", "id": 3, "method": "tools/delete"})
proc.stdin.close()
proc.wait()
```

```text
>> {"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {"protocolVersion": "2025-11-25", "capabilities": {}, "clientInfo": {"name": "capture", "version": "1.0"}}}
<< {"jsonrpc":"2.0","id":1,"result":{"capabilities":{"prompts":{"listChanged":false},"resources":{"listChanged":false,"subscribe":false},"tools":{"listChanged":false}},"protocolVersion":"2025-11-25","serverInfo":{"name":"calculator","version":""}}}
>> {"jsonrpc": "2.0", "method": "notifications/initialized"}
>> {"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "add", "arguments": {"a": 2, "b": 3}}}
<< {"jsonrpc":"2.0","id":2,"result":{"content":[{"text":"5","type":"text"}],"isError":false,"structuredContent":{"result":5}}}
>> {"jsonrpc": "2.0", "id": 3, "method": "tools/delete"}
<< {"jsonrpc":"2.0","id":3,"error":{"code":-32601,"message":"Method not found","data":"tools/delete"}}
```

All three message kinds are visible. The notification got no reply. Each response carries the id of its request. The unknown method came back as a standard -32601 error object.

### 6.2 Intermediate example

When you need to check messages by hand, for example in a log file, a few lines of Python can tell you what kind each message is and whether it breaks the rules. Section 7 has that checker.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team sees an MCP connection fail right after start up. They turn on raw message logging and find that the server prints a startup banner to standard output. The client tries to parse that banner as JSON-RPC, fails with a parse error and drops the connection. Knowing what a valid JSON-RPC line looks like makes this a five minute fix.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here are the four message shapes MCP uses, followed by a small checker that classifies a raw message and explains what is wrong with an invalid one.

```json
{"jsonrpc": "2.0", "id": 1, "method": "tools/list", "params": {}}

{"jsonrpc": "2.0", "method": "notifications/initialized"}

{"jsonrpc": "2.0", "id": 1, "result": {"tools": []}}

{"jsonrpc": "2.0", "id": 1, "error": {"code": -32601, "message": "Method not found"}}
```

```python
import json

ERROR_CODES = {
    -32700: "Parse error",
    -32600: "Invalid Request",
    -32601: "Method not found",
    -32602: "Invalid params",
    -32603: "Internal error",
}


def classify(raw: str) -> str:
    try:
        msg = json.loads(raw)
    except json.JSONDecodeError:
        return "invalid: not JSON, a server would answer -32700"
    if not isinstance(msg, dict):
        return "invalid: a single message must be a JSON object"
    if msg.get("jsonrpc") != "2.0":
        return "invalid: jsonrpc must be the string 2.0"
    has_id = "id" in msg
    if has_id and (msg["id"] is None or isinstance(msg["id"], bool)
                   or not isinstance(msg["id"], (str, int))):
        return "invalid: MCP ids must be a string or an integer, never null"
    if "method" in msg:
        if "result" in msg or "error" in msg:
            return "invalid: a request cannot carry result or error"
        return "request" if has_id else "notification"
    if not has_id:
        return "invalid: a response needs the id of its request"
    if ("result" in msg) == ("error" in msg):
        return "invalid: a response needs exactly one of result or error"
    if "result" in msg:
        return "success response"
    code = msg["error"].get("code")
    return f"error response ({ERROR_CODES.get(code, 'server defined error')})"


samples = [
    '{"jsonrpc": "2.0", "id": 1, "method": "tools/list", "params": {}}',
    '{"jsonrpc": "2.0", "method": "notifications/initialized"}',
    '{"jsonrpc": "2.0", "id": 1, "result": {"tools": []}}',
    '{"jsonrpc": "2.0", "id": 2, "error": {"code": -32601, "message": "Method not found"}}',
    '{"id": 3, "method": "tools/list"}',
    '{"jsonrpc": "2.0", "id": null, "method": "tools/list"}',
    '{"jsonrpc": "2.0", "id": 4, "result": {}, "error": {"code": -32603, "message": "x"}}',
    '{"jsonrpc": "2.0", "id": 5, "method": "tools/list"',
]

for raw in samples:
    print(classify(raw))
```

```text
request
notification
success response
error response (Method not found)
invalid: jsonrpc must be the string 2.0
invalid: MCP ids must be a string or an integer, never null
invalid: a response needs exactly one of result or error
invalid: not JSON, a server would answer -32700
```

### 7.2 Code explanation

- The four JSON objects are a request, a notification, a success response and an error response, in that order.
- classify checks the rules in order: valid JSON, an object, the jsonrpc string, a valid id, then whether it is a request, notification or response.
- The presence of id is what separates a request from a notification, so the checker looks for the key itself, not its value.
- A response with both result and error is invalid, and so is one with neither.
- The last sample is cut off, so json.loads fails, which is the case where a real server answers with -32700 Parse error.

### 7.3 Best coding practices

- Rely on the MCP SDK to handle JSON-RPC formatting correctly rather than constructing raw messages by hand.
- When debugging at the protocol level general JSON-RPC knowledge and tooling applies directly since MCP does not modify the base format.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs, which build and parse JSON-RPC 2.0 messages for you. The Python SDK 2.x validates every message with Pydantic models.
- General JSON-RPC libraries in most languages, useful for custom low level tools but rarely needed for MCP work.

### 8.2 Frameworks

Most frameworks hide JSON-RPC completely and expose high level methods such as call_tool that build compliant messages for you.

### 8.3 Tools

MCP Inspector shows every JSON-RPC message a server sends and receives. For stdio servers, logging the raw lines and reading them with a JSON tool such as jq works too, because each line is one complete JSON object.

### 8.4 When to use each

Use the official MCP SDK for all normal development reaching for raw JSON-RPC knowledge only when debugging at the protocol level.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Building on JSON-RPC gave MCP a mature well-tested foundation instead of an unproven custom format.
- Existing JSON tooling and knowledge transfer directly to working with MCP at the protocol level.

### 9.2 Drawbacks

- JSON-RPC's text-based format is somewhat less compact than a binary alternative would be.
- JSON-RPC itself does not define transport requiring MCP to layer its own transport choices on top covered in Module 5.

### 9.3 Trade-offs

Choosing JSON-RPC traded some potential efficiency of a custom binary format for the significant benefit of a proven widely understood standard.

### 9.4 Common mistakes

- Assuming MCP invented its own message format missing the significant reuse of existing JSON-RPC tooling and knowledge.
- Hand-constructing raw JSON-RPC messages instead of relying on the SDK risking subtle formatting mistakes.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice relies on the MCP SDK for message construction treating raw JSON-RPC knowledge as a debugging tool rather than a daily requirement.

### 10.2 Optimization techniques

Reuse existing JSON-RPC debugging and tooling knowledge when troubleshooting MCP connections at a low level.

### 10.3 Performance recommendations

JSON-RPC's text format is fast enough for nearly all MCP use. When throughput matters, the wins come from keeping connections open, sending requests concurrently and keeping tool results small, not from changing the message format.

---

## 11. Real Company Usage

### 11.1 Google

Gemini CLI speaks MCP to every server it connects to, so all of its tool calls to MCP servers travel as JSON-RPC 2.0 messages.

### 11.2 OpenAI

The OpenAI Agents SDK builds on the official MCP Python SDK, so its MCP traffic is the same JSON-RPC 2.0 messages shown in this lesson.

### 11.3 Meta

Meta has not published details of its MCP usage. Any MCP traffic it runs is JSON-RPC 2.0, because the protocol requires it.

### 11.4 Netflix

Netflix has not published MCP specific details. The same reasoning applies: MCP traffic is JSON-RPC 2.0 by definition.

### 11.5 Amazon

JSON-RPC is also common outside AI. Ethereum nodes, for example, expose their standard API over JSON-RPC, which is why the format is familiar to many backend engineers.

### 11.6 Microsoft

Microsoft created the Language Server Protocol, which runs on JSON-RPC and inspired MCP's design. VS Code speaks JSON-RPC both to language servers and to MCP servers.

### 11.7 Production architecture

Every production MCP deployment regardless of company or use case is built on this same standard JSON-RPC 2.0 message format underneath.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Capture raw MCP traffic and confirm it matches the JSON-RPC 2.0 specification exactly.

### 12.2 Step-by-step implementation

1. Connect a client to a simple server and capture the raw messages exchanged.
2. Confirm every message includes the jsonrpc version field set to 2.0.
3. Confirm requests include an id method and params matching the JSON-RPC specification.
4. Confirm responses include a matching id and either a result or an error.

### 12.3 Production-ready approach

A production-ready approach relies on the SDK for JSON-RPC compliant message handling using raw protocol knowledge strictly for debugging.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs from hand built messages are a missing or wrong jsonrpc field, a null id, a reply sent to a notification, and a response that contains both result and error. On stdio, any non JSON text written to standard output shows up on the other side as a parse error.

### 13.2 Debugging techniques

When debugging raw protocol issues validate captured messages against the JSON-RPC 2.0 specification directly.

### 13.3 Monitoring

Standard JSON-based monitoring and logging tools work directly with MCP traffic since no MCP-specific format exists at this layer.

### 13.4 Logging

Log raw JSON-RPC messages when deep protocol-level debugging is needed since this format is exactly what gets sent over the wire.

### 13.5 Security

Validate incoming messages against the JSON-RPC 2.0 structure before processing them rejecting malformed messages early.

### 13.6 Cost optimization

JSON-RPC's reuse of existing tooling reduces the engineering cost of building and maintaining custom MCP debugging infrastructure.

---

## 14. Summary

### 14.1 Key takeaways

- MCP is built directly on JSON-RPC 2.0, a proven remote procedure call standard from 2010.
- There are three message kinds: requests with an id, notifications without one, and responses with either result or error.
- Standard error codes such as -32601 Method not found mean the same thing in every MCP server.
- Current MCP sends one message at a time. JSON-RPC batching was removed in the 2025-06-18 revision.

### 14.2 Important points to remember

- JSON-RPC is lightweight transport agnostic and human readable all properties that suited MCP well.
- Rely on the SDK for message construction using raw JSON-RPC knowledge specifically for debugging.
- The next lesson covers request messages examining their exact anatomy in much greater technical depth.

### 14.3 Quick revision

MCP is built directly on JSON-RPC 2.0 a lightweight proven transport agnostic message format letting MCP reuse existing tooling rather than inventing something new. The next lesson covers request messages examining their exact anatomy in much greater technical depth.

