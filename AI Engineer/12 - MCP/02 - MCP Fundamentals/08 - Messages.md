# MCP Messages

*AI Engineer › MCP › MCP Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/messages

The previous lesson covered context and how information flows through an MCP session. This lesson looks at the messages that carry that information. Every tool call and resource read and prompt request travels as a message with a fixed shape.

![Request response and notification as the three MCP message types](../images/messages/1785824529074-16246.png)

*This diagram shows the three message types covered in this lesson.*

---

## 1. Introduction

### 1.1 What is it?

A message is one JSON object sent between an MCP client and an MCP server. MCP uses JSON-RPC 2.0 for its messages. There are three kinds. A request asks the other side to do something and expects an answer. A response is that answer. A notification is a one way message that expects no answer.

Each message is plain JSON text. Over the stdio transport every message is one line ending with a newline. Over Streamable HTTP each message travels in the body of an HTTP POST or as an event in a server sent event stream. The transport changes but the message shape stays the same.

### 1.2 Why does it exist?

Clients and servers are written by different teams in different languages. They can only work together if both sides agree on the exact shape of every message. JSON-RPC gives that agreement. MCP did not invent a new format. It reused a small and well known standard and defined its own method names such as tools/call and resources/read on top of it.

### 1.3 Why should you learn it?

Once you can read raw messages you can debug almost any MCP problem. A tool that never returns or a client that shows the wrong result or a server that rejects a call can all be explained by looking at the messages. Module 4 goes deeper into the protocol and this lesson gives you the base for it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A postal letter has a defined structure: a sender address a recipient address and a body. An MCP message has a similarly defined structure letting any compliant client or server correctly parse and route it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Imagine a client that sends a field called procedure and a server that expects method. Or a server that replies without saying which request it is answering. Both sides would be correct by their own rules and still fail together. A shared message format removes this guesswork for every client and server.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every higher level MCP feature becomes one of these three kinds of message. Listing tools is a request. The tool list is a response. A progress update or a list_changed signal is a notification. Learn the three shapes once and you can read all of MCP.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Request | A message with an id and a method. It expects exactly one response |
| Response | A reply that carries the same id as its request and either a result or an error |
| Notification | A message with a method and no id. No reply is sent |
| id | A string or integer chosen by the sender. In MCP it must not be null and must not be reused for another request in the same session |
| method | The name of the operation such as tools/call or notifications/initialized |
| params | An optional object with the inputs for the method |
| JSON-RPC 2.0 | The message standard MCP is built on. Every message has jsonrpc set to 2.0 |

### 3.2 Fundamental principles

Every MCP message is a request or a response or a notification. You can tell them apart from the fields alone. A method with an id is a request. A method without an id is a notification. An id with a result or an error is a response.

![Request response and notification as the three message types](../images/messages/1785800928571-135336529.png)

*Three message kinds cover all MCP traffic.*

### 3.3 Important components

- The jsonrpc field. It is always the string 2.0.
- The id field. It links a response to its request.
- The method and params fields. They say what to do and with which inputs.
- The result and error fields. A response carries exactly one of the two and never both.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The sender picks a new id and builds a request with a method and params.
> - The receiver does the work and builds a response that copies the same id.
> - If the work succeeds the response has a result. If it fails the response has an error with a code and a message.
> - The sender looks up the id in its table of pending requests and hands the result to the code that is waiting.
> - For events that need no answer either side sends a notification with no id.

### 4.2 Internal processing

Here is the shape of each kind. The request names a method. The response has no method and copies the id. The notification has a method and no id.

```json
// request
{"jsonrpc": "2.0", "id": 2, "method": "tools/call",
 "params": {"name": "get_weather", "arguments": {"city": "Pune"}}}

// success response
{"jsonrpc": "2.0", "id": 2,
 "result": {"content": [{"type": "text", "text": "Pune: 27 C and clear"}], "isError": false}}

// error response
{"jsonrpc": "2.0", "id": 3,
 "error": {"code": -32601, "message": "Method not found"}}

// notification
{"jsonrpc": "2.0", "method": "notifications/initialized"}
```

![A message composed of a jsonrpc version an id for requests and responses and a method result or error](../images/messages/1785800930060-477558632.png)

*Every message has jsonrpc. Requests and responses also have an id.*

### 4.3 Data flow

A client can send several requests before any answer arrives. The server may finish them in any order. The id is what lets the client match each answer to the right question. Both sides can send requests in the classic protocol. A server can ask the client for sampling or elicitation and these use their own ids in the other direction.

![A request with id 1 matched by id to a response with id 1](../images/messages/1785800931539-112632783.png)

*Matching ids pair each response with its request.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A notification is fire and forget. It has no id so the receiver has nothing to reply to. MCP uses notifications for events such as initialized and progress updates and cancelled and list_changed. If a notification is lost nothing waits for it. So it should never carry something that the other side must confirm.

![A notification having no id and no reply expected](../images/messages/1785800933080-707526544.png)

*A notification has no id and gets no reply.*

### 5.2 Component interaction

- The next lesson covers requests in detail. A request is the message kind that expects a response.
- Module 4 MCP Communication Protocol covers JSON-RPC and message ids and error responses and batching in more depth.
- JSON-RPC batching was added to MCP in the 2025-03-26 revision and removed again in 2025-06-18. Current MCP sends one message at a time.
- In the 2026-07-28 revision servers no longer send their own requests to the client. When a server needs input it returns a result that asks for it and the client retries. The three message kinds stay the same.

### 5.3 Scalability considerations

Because of the id table one connection can carry many requests at once. The client does not have to wait for one answer before it sends the next question. This keeps a host responsive when an agent calls several tools in parallel.

### 5.4 Where it fits in production

Every high level call in an SDK such as call_tool or read_resource ends up as a request message and a matching response. When something goes wrong in production the raw messages are the ground truth. Logs and traces should record them in a way you can search.

---

## 6. Examples

### 6.1 Beginner example

Speak MCP by hand. This script starts a small weather server over stdio and writes raw JSON lines to it. It performs the initialize handshake and then calls one tool. The arrows show what was sent and what came back.

The server code used by both examples:

```python
import asyncio

from mcp.server.mcpserver import MCPServer

mcp = MCPServer("weather")

WEATHER = {"Pune": "27 C and clear", "Delhi": "24 C and hazy",
           "Chennai": "31 C and humid", "Kolkata": "28 C and cloudy"}


@mcp.tool()
async def get_weather(city: str, delay: float = 0) -> str:
    """Return today's weather for a city."""
    await asyncio.sleep(delay)
    return f"{city}: {WEATHER.get(city, 'no data')}"


if __name__ == "__main__":
    mcp.run()
```

```python
import json
import subprocess
import sys

server = subprocess.Popen(
    [sys.executable, "m_server.py"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True
)


def send(message):
    line = json.dumps(message)
    print("->", line)
    server.stdin.write(line + "\n")
    server.stdin.flush()


def receive():
    line = server.stdout.readline()
    print("<-", line.strip())
    return json.loads(line)


send({"jsonrpc": "2.0", "id": 1, "method": "initialize",
      "params": {"protocolVersion": "2025-11-25", "capabilities": {},
                 "clientInfo": {"name": "raw-client", "version": "1.0"}}})
receive()
send({"jsonrpc": "2.0", "method": "notifications/initialized"})
send({"jsonrpc": "2.0", "id": 2, "method": "tools/call",
      "params": {"name": "get_weather", "arguments": {"city": "Pune"}}})
receive()
server.stdin.close()
server.wait()
```

```text
-> {"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {"protocolVersion": "2025-11-25", "capabilities": {}, "clientInfo": {"name": "raw-client", "version": "1.0"}}}
<- {"jsonrpc":"2.0","id":1,"result":{"capabilities":{"prompts":{"listChanged":false},"resources":{"listChanged":false,"subscribe":false},"tools":{"listChanged":false}},"protocolVersion":"2025-11-25","serverInfo":{"name":"weather","version":""}}}
-> {"jsonrpc": "2.0", "method": "notifications/initialized"}
-> {"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "get_weather", "arguments": {"city": "Pune"}}}
<- {"jsonrpc":"2.0","id":2,"result":{"content":[{"text":"Pune: 27 C and clear","type":"text"}],"isError":false,"structuredContent":{"result":"Pune: 27 C and clear"}}}
```

The notifications/initialized line got no reply because it has no id. The tools/call response carries id 2 so the client knows which request it answers.

### 6.2 Intermediate example

Send three requests at once and watch the answers come back out of order. The slow Delhi call finishes last. The client still matches every answer correctly because it keeps a table of pending ids.

```python
import json
import subprocess
import sys

server = subprocess.Popen(
    [sys.executable, "m_server.py"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True
)


def send(message):
    server.stdin.write(json.dumps(message) + "\n")
    server.stdin.flush()


def receive():
    return json.loads(server.stdout.readline())


send({"jsonrpc": "2.0", "id": 1, "method": "initialize",
      "params": {"protocolVersion": "2025-11-25", "capabilities": {},
                 "clientInfo": {"name": "raw-client", "version": "1.0"}}})
receive()
send({"jsonrpc": "2.0", "method": "notifications/initialized"})

pending = {}
jobs = [(10, "Delhi", 0.5), (11, "Chennai", 0.0), (12, "Kolkata", 0.2)]
for request_id, city, delay in jobs:
    send({"jsonrpc": "2.0", "id": request_id, "method": "tools/call",
          "params": {"name": "get_weather", "arguments": {"city": city, "delay": delay}}})
    pending[request_id] = city
    print(f"sent id {request_id} for {city}")

while pending:
    reply = receive()
    city = pending.pop(reply["id"])
    print(f"got id {reply['id']} -> {reply['result']['content'][0]['text']} (asked for {city})")

server.stdin.close()
server.wait()
```

```text
sent id 10 for Delhi
sent id 11 for Chennai
sent id 12 for Kolkata
got id 11 -> Chennai: 31 C and humid (asked for Chennai)
got id 12 -> Kolkata: 28 C and cloudy (asked for Kolkata)
got id 10 -> Delhi: 24 C and hazy (asked for Delhi)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Every MCP SDK keeps a map from request id to a waiting future or callback. When a response arrives the SDK looks up the id and resolves the right future. Requests that never get an answer are removed after a timeout. The SDK may also send a notifications/cancelled message so the server can stop the work.

---

## 7. Code Implementation

### 7.1 Complete implementation

A small classifier that applies the rules from this lesson. It reads a raw message and says which kind it is. It also catches the two most common mistakes.

```python
import json


def classify(raw: str) -> str:
    message = json.loads(raw)
    if message.get("jsonrpc") != "2.0":
        return "invalid: jsonrpc must be 2.0"
    has_id = "id" in message
    if "method" in message:
        if not has_id:
            return f"notification {message['method']}"
        if message["id"] is None:
            return "invalid: MCP request ids must not be null"
        return f"request {message['method']} with id {message['id']}"
    if has_id and ("result" in message) != ("error" in message):
        if "error" in message:
            return f"error response for id {message['id']} code {message['error']['code']}"
        return f"result response for id {message['id']}"
    return "invalid: a response needs an id and exactly one of result or error"


samples = [
    '{"jsonrpc": "2.0", "id": 1, "method": "tools/list"}',
    '{"jsonrpc": "2.0", "id": 1, "result": {"tools": []}}',
    '{"jsonrpc": "2.0", "method": "notifications/initialized"}',
    '{"jsonrpc": "2.0", "id": "abc-7", "error": {"code": -32601, "message": "Method not found"}}',
    '{"jsonrpc": "2.0", "id": null, "method": "ping"}',
    '{"jsonrpc": "2.0", "id": 4, "result": {}, "error": {"code": -1, "message": "x"}}',
]
for raw in samples:
    print(classify(raw))
```

```text
request tools/list with id 1
result response for id 1
notification notifications/initialized
error response for id abc-7 code -32601
invalid: MCP request ids must not be null
invalid: a response needs an id and exactly one of result or error
```

### 7.2 Code explanation

- A method with an id is a request. A method without an id is a notification.
- A message with an id and exactly one of result or error is a response.
- JSON-RPC itself allows a null id but MCP forbids it for requests. The classifier flags it.
- A response that has both result and error is invalid in JSON-RPC 2.0.

### 7.3 Best coding practices

- Let the SDK build and parse messages in application code. Hand written JSON is for learning and debugging.
- Never reuse an id while its request is still pending in the same session.
- Never write anything except protocol messages to stdout in a stdio server. A stray print breaks the stream. Send logs to stderr instead.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs for Python and TypeScript and other languages. They build and parse messages and keep the id table for you.
- General JSON-RPC 2.0 libraries. They can parse the envelope but they do not know MCP methods or the lifecycle.

### 8.2 Frameworks

Frameworks such as the OpenAI Agents SDK and LangChain MCP adapters hide messages behind methods like call_tool. You only need raw messages when one of these layers behaves in a way you do not expect.

### 8.3 Tools

MCP Inspector shows the messages exchanged with a server and lets you send requests by hand. For stdio servers you can also wrap the server command in a small script that copies every line to a log file.

### 8.4 When to use each

Use SDK methods for normal development. Use Inspector or raw logging when you need to see exactly what was sent. Write raw JSON yourself only when you are testing a server or learning the protocol.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One small standard format lets any compliant client talk to any compliant server.
- Ids allow many requests to be in flight at the same time on one connection.
- The text format is easy to read in logs and to replay in tests.

### 9.2 Drawbacks

- JSON text is larger and slower to parse than a binary format. This rarely matters next to model latency.
- Bad id bookkeeping in a custom client can deliver a result to the wrong caller.
- Lost notifications are silent. Nothing tells the sender that one did not arrive.

### 9.3 Trade-offs

MCP trades a little efficiency for a format that every language can read and that people can debug by eye. For a protocol that sits next to language models this is a good trade because the model call is far slower than the message handling.

### 9.4 Common mistakes

- Reusing an id for a new request while the old one is still pending.
- Waiting for a reply to a notification. It will never come.
- Sending both result and error in one response.
- Printing debug text to stdout in a stdio server so the client receives a line that is not JSON.

---

## 10. Best Practices

### 10.1 Industry standards

Rely on official SDKs to build messages and follow the JSON-RPC 2.0 rules exactly. A message with jsonrpc set to anything other than 2.0 should be rejected.

### 10.2 Optimization techniques

A simple counter that starts at 1 and goes up for every new request is the usual way to make unique ids. Random strings such as UUIDs also work.

### 10.3 Performance recommendations

Send independent requests together instead of one after another. The id table handles the matching. Set a timeout on every pending request so a lost reply does not hold resources for ever.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic created MCP and published it as an open standard in November 2024. The specification defines every message as JSON-RPC 2.0. Claude Desktop and Claude Code talk to servers with these same messages.

### 11.2 OpenAI

The OpenAI Agents SDK and the remote MCP tool in the Responses API both connect to MCP servers. Under the hood they send the same tools/list and tools/call requests as any other client.

### 11.3 Microsoft

VS Code connects to MCP servers from Copilot Chat. Its output panel can show the server log which helps when a connection fails.

### 11.4 Google

Gemini CLI connects to MCP servers over stdio and HTTP. Because the message format is standard the same server works with Gemini CLI and Claude Code without changes.

### 11.5 MCP Inspector

MCP Inspector is the official debugging tool from the MCP project. It shows the messages and results for every request you send to a server.

### 11.6 Official SDKs

The official SDKs all follow the same specification and JSON schema. This is why a Python client can call a TypeScript server and get the same message shapes back.

### 11.7 Production architecture

In a typical production system application code calls SDK methods only. Raw messages are written to debug logs or traces with the method and id and timing so an engineer can replay a failing exchange.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write a raw stdio client that performs the handshake and calls a tool. Then extend it to send several requests at once and match the answers by id.

### 12.2 Step-by-step implementation

1. Write a small MCPServer with one tool and run it with mcp.run().
2. Start it from a client script with subprocess and send the initialize request as one JSON line.
3. Send notifications/initialized and then a tools/call request. Print both directions.
4. Send three tools/call requests with different ids before reading any answer. Match the answers with a dictionary of pending ids.
5. Send a request with an unknown method and check that the error code is -32601.

### 12.3 Production-ready approach

Keep raw message code in tests and debugging tools only. In the application use the SDK and add logging of method and id and duration for every request.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common low level bug is a response whose id matches no pending request. It usually means the client dropped its entry after a timeout or reused an id. Another common bug is a stdio server that prints a debug line to stdout. The client then fails to parse the stream.

### 13.2 Debugging techniques

Capture the raw traffic and check the pairs by id. Look for a request with no response and for a response with no request. For stdio servers check that every line on stdout is valid JSON.

### 13.3 Monitoring

Track the number of pending requests and the time each one waits. A count that keeps growing points to a stuck server or a lost connection.

### 13.4 Logging

Log the id and method and duration and outcome of every request. Keep large params and results out of normal logs and record them only when debugging.

### 13.5 Security

Validate every incoming message against the JSON-RPC rules before acting on it. Reject unknown methods with -32601 and bad params with -32602. Set a size limit on messages so one huge line cannot exhaust memory.

### 13.6 Cost optimization

Message handling costs almost nothing. The real cost of a message bug is indirect. A lost response can make an agent retry a tool call and spend model tokens again.

---

## 14. Summary

### 14.1 Key takeaways

- Every MCP message is a request or a response or a notification built on JSON-RPC 2.0.
- A request and its response share the same id.
- A notification has no id and never gets a reply.

### 14.2 Important points to remember

- A response has exactly one of result or error.
- MCP ids must not be null and must not be reused within a session.
- Over stdio every message is one line of JSON.
- The next lesson covers requests in detail.

### 14.3 Quick revision

MCP messages follow JSON-RPC 2.0. A request has an id and a method. A response copies the id and carries a result or an error. A notification has a method and no id. Ids let many requests share one connection. The next lesson covers requests in detail.

