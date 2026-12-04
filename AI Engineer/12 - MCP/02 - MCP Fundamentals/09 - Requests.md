# MCP Requests

*AI Engineer › MCP › MCP Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/requests

The previous lesson covered messages and their three kinds. This lesson zooms into requests. A request is the message kind that expects a response.

![A request message made up of an id a method and params](../images/requests/1785824534675-622321489.png)

*This diagram shows the anatomy of a request message.*

---

## 1. Introduction

### 1.1 What is it?

A request is a JSON-RPC message with an id and a method and optional params. The sender expects exactly one response with the same id. The response is either a result or an error.

Both sides of an MCP connection can send requests. Most come from the client. Examples are tools/list and tools/call and resources/read and prompts/get. In the classic protocol a server can also send requests to the client. Examples are sampling/createMessage to ask the host's model for a completion and elicitation/create to ask the user a question.

### 1.2 Why does it exist?

Some actions need an answer. A client that calls a tool must know whether it worked and what it returned. A notification cannot give that guarantee because nobody replies to it. A request makes the answer part of the contract. Every request ends in a result or an error or a timeout on the caller's side.

### 1.3 Why should you learn it?

Requests are the messages you will see most in real MCP traffic. When an agent behaves oddly the first step is usually to look at which requests it sent and what came back. Knowing the common methods and their params makes that quick.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Asking a librarian a specific question and waiting for their answer is like sending a request you expect a direct reply back. A notification covered in the previous lesson is more like leaving a note on a bulletin board with no expectation of a direct reply.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application needs a definite answer when it calls a tool not just a hope that the action happened. A request expecting a matching response guarantees the caller knows exactly what happened including any errors.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Discovery and invocation and reading all happen through requests. Listing tools is a request. Calling one is a request. Reading a file exposed as a resource is a request. Notifications only report events around them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Field | Meaning |
|---|---|
| jsonrpc | Always the string 2.0 |
| id | A string or integer chosen by the sender. Unique among its requests in the session and never null |
| method | The operation to perform such as tools/call |
| params | An optional object with the inputs. Its shape depends on the method |
| params._meta | Optional metadata. A progressToken here asks the receiver to send progress notifications |
| cursor | A param on list methods. It asks for the next page of a long list |

### 3.2 Fundamental principles

A request is built from an id and a method and params. The method decides what the params must look like. A tools/call request needs a tool name and arguments. A resources/read request needs a uri. A prompts/get request needs a prompt name and argument values.

![A request composed of an id a method and params](../images/requests/1785801007795-372475384.png)

*Every request has an id and a method and usually params.*

### 3.3 Important components

- The id links the request to its response.
- The method names the operation.
- The params carry the inputs. The _meta field inside params carries extras such as a progress token.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client builds a request with a fresh id and a method and params.
> - It records the id in a table of pending requests and starts a timer.
> - It sends the request over the transport. That is one JSON line on stdio or an HTTP POST on Streamable HTTP.
> - The server routes the request by method name. Unknown methods get error code -32601.
> - The server sends back a response with the same id. Progress notifications may arrive before it if the request carried a progressToken.
> - The client removes the id from its table and returns the result to the caller. If the timer fires first the client gives up and may send notifications/cancelled.

### 4.2 Internal processing

These are the requests a client can send to a server in the 2025-11-25 revision of the protocol.

| Method | Purpose |
|---|---|
| initialize | Start the session and agree on version and capabilities |
| ping | Check that the other side is alive |
| tools/list and tools/call | Discover tools and run one |
| resources/list and resources/read | Discover resources and read one |
| resources/templates/list | Discover parameterised resource URIs |
| resources/subscribe and resources/unsubscribe | Ask for updates when a resource changes |
| prompts/list and prompts/get | Discover prompts and fill one in |
| completion/complete | Get autocomplete suggestions for an argument |
| logging/setLevel | Choose how much log output the server sends |

![tools list tools call and resources read as common request methods](../images/requests/1785801009280-621937992.png)

*Common request methods in real MCP traffic.*

### 4.3 Data flow

A request is built by the client and sent over the transport. The server processes it and answers with a response. Long running requests can produce progress notifications on the way.

![A client building a request sending it over the transport the server processing it and the server sending a response](../images/requests/1785801010794-754031659.png)

*From request to response.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A request that never gets a response would block its caller for ever. Every client therefore sets a timeout. When it fires the client treats the request as failed. It should also send a notifications/cancelled message with the request id. Then the server can stop the work and free its resources.

![A request sent waiting for a response either succeeding when the response arrives or resulting in a timeout error if too much time elapses](../images/requests/1785801012332-913723197.png)

*A request either gets a response or times out.*

### 5.2 Component interaction

- The next lesson covers responses. A response is the reply that completes a request.
- Module 4 MCP Communication Protocol covers request messages and message ids and error responses in more depth.
- Module 5 has a topic on timeouts that explains how long a client should wait.
- In the 2026-07-28 revision every request carries the protocol version and client capabilities in params._meta. The initialize and ping and logging/setLevel and subscribe requests are gone. New server/discover and subscriptions/listen requests replace them.

### 5.3 Scalability considerations

Many requests can be in flight on one connection at the same time. Each is tracked by its own id. The server may answer them in any order.

### 5.4 Where it fits in production

In production every tool call and resource read and discovery step is a request. Requests are also the unit you measure. Latency and error rate per method are the first numbers to watch on an MCP server.

---

## 6. Examples

### 6.1 Beginner example

A raw tools/list request. The script starts a server over stdio and does the handshake. It then sends tools/list and prints what came back. The server it talks to is shown first.

```python
import asyncio

from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("reports")


@mcp.tool()
def get_weather(city: str) -> str:
    """Return today's weather for a city."""
    return f"{city}: 27 C and clear"


@mcp.tool()
async def build_report(pages: int, ctx: Context) -> str:
    """Build a report one page at a time."""
    for page in range(1, pages + 1):
        await asyncio.sleep(0.1)
        await ctx.report_progress(page, pages, f"page {page} done")
    return f"report with {pages} pages ready"


@mcp.tool()
async def slow_lookup(seconds: float) -> str:
    """Pretend to call a slow backend."""
    await asyncio.sleep(seconds)
    return "finished"


if __name__ == "__main__":
    mcp.run()
```

```python
import json
import subprocess
import sys

server = subprocess.Popen(
    [sys.executable, "reports_server.py"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True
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

reply = request({"jsonrpc": "2.0", "id": 2, "method": "tools/list"})
print("reply id:", reply["id"])
for tool in reply["result"]["tools"]:
    print(tool["name"], "needs", tool["inputSchema"]["required"])
print("more pages:", "nextCursor" in reply["result"])
server.stdin.close()
server.wait()
```

```text
reply id: 2
get_weather needs ['city']
build_report needs ['pages']
slow_lookup needs ['seconds']
more pages: False
```

The reply has the same id 2. It has no nextCursor so this is the full list. A server with many tools can split the list into pages. The client then sends tools/list again with the cursor it received.

### 6.2 Intermediate example

A tools/call request with a progress token. The params carry the tool name and arguments. The _meta field asks the server to report progress. The server sends notifications/progress messages before the final response. Then an unknown method shows the error path.

```python
import json
import subprocess
import sys

server = subprocess.Popen(
    [sys.executable, "reports_server.py"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True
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

send({"jsonrpc": "2.0", "id": 2, "method": "tools/call",
      "params": {"name": "build_report", "arguments": {"pages": 3},
                 "_meta": {"progressToken": "report-1"}}})
while True:
    message = receive()
    if message.get("method") == "notifications/progress":
        p = message["params"]
        print(f"progress {p['progress']}/{p['total']} token={p['progressToken']} {p['message']}")
    else:
        print("response id", message["id"], "->", message["result"]["content"][0]["text"])
        break

send({"jsonrpc": "2.0", "id": 3, "method": "tools/explode", "params": {}})
print("unknown method ->", receive()["error"])
server.stdin.close()
server.wait()
```

```text
progress 1/3 token=report-1 page 1 done
progress 2/3 token=report-1 page 2 done
progress 3/3 token=report-1 page 3 done
response id 2 -> report with 3 pages ready
unknown method -> {'code': -32601, 'message': 'Method not found', 'data': 'tools/explode'}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production client gives every request a timeout. It sends independent requests together and lets the id table match the answers. When the user presses stop it sends notifications/cancelled for the pending ids. So the server stops expensive work that nobody will read.

---

## 7. Code Implementation

### 7.1 Complete implementation

The same ideas with the Python SDK. Client(mcp) connects in memory. Three requests are sent together and finish in about the time of the slowest one. A fourth request has a one second timeout and fails. It imports the server from reports_server.py shown in 6.1.

```python
import asyncio
import time

from mcp import Client
from mcp.shared.exceptions import MCPError

from reports_server import mcp


async def main():
    async with Client(mcp, read_timeout_seconds=5) as client:
        start = time.perf_counter()
        results = await asyncio.gather(
            client.call_tool("slow_lookup", {"seconds": 0.5}),
            client.call_tool("slow_lookup", {"seconds": 0.5}),
            client.call_tool("get_weather", {"city": "Jaipur"}),
        )
        took = time.perf_counter() - start
        print([r.content[0].text for r in results], f"in about {took:.1f} s")

        try:
            await client.call_tool("slow_lookup", {"seconds": 3}, read_timeout_seconds=1)
        except MCPError as exc:
            print("timed out:", exc.error.code, exc.error.message)


asyncio.run(main())
```

```text
['finished', 'finished', 'Jaipur: 27 C and clear'] in about 0.5 s
timed out: -32001 Timed out after 1s waiting for 'tools/call'
```

### 7.2 Code explanation

- asyncio.gather sends three tools/call requests at once. Each gets its own id so the answers are matched correctly.
- The two slow calls run at the same time. The total is about 0.5 s and not 1 s.
- read_timeout_seconds on the Client sets a default timeout. The same argument on call_tool overrides it for one request.
- When the timeout fires the SDK raises MCPError with code -32001 and a message that names the method.

### 7.3 Best coding practices

- Set a timeout on every request. Pick it per method because a tool that builds a report needs longer than tools/list.
- Send independent requests together instead of one after another.
- Use a progress token for long work so the user sees that something is happening.
- Use SDK methods to build requests. Write raw JSON only in tests and debugging tools.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs. They turn methods like call_tool and read_resource into requests and handle ids and timeouts.
- General JSON-RPC libraries. They handle the envelope but know nothing about MCP methods.

### 8.2 Frameworks

Agent frameworks such as the OpenAI Agents SDK and LangChain MCP adapters and LangGraph send these requests for you. When the model picks a tool the framework sends tools/call and passes the result back to the model.

### 8.3 Tools

MCP Inspector lets you send any request to a server and see the response. It is the fastest way to check a request by hand.

### 8.4 When to use each

Use SDK methods for normal work. Use Inspector to try a request by hand. Use a raw client like the one in 6.1 when you need to see every byte.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Every operation ends with a clear answer. It succeeds or it fails with an error code.
- Ids let many requests share one connection.
- Progress tokens and cancellation make long work visible and stoppable.

### 9.2 Drawbacks

- A request with no timeout can block its caller when the server stops answering.
- Each request costs a round trip. Chatty clients that make many small requests feel slow on remote servers.

### 9.3 Trade-offs

Requests trade the added latency of waiting for a response for the certainty of knowing exactly what happened.

### 9.4 Common mistakes

- Sending a request without a timeout.
- Reusing an id while the earlier request with that id is still pending.
- Calling tools one after another when they do not depend on each other.
- Forgetting to follow nextCursor and treating the first page of tools/list as the whole list.

---

## 10. Best Practices

### 10.1 Industry standards

Set timeouts on every request and cancel work the user no longer needs. Log the method and id and duration of each request.

### 10.2 Optimization techniques

Reduce round trips by sending independent requests together. Do not rely on JSON-RPC batching. It was added in the 2025-03-26 revision and removed again in 2025-06-18. Clients can also cache tools/list results and refresh them when a list_changed notification arrives.

### 10.3 Performance recommendations

Use asyncio.gather or the equivalent in your language to run independent requests at the same time. Keep each request small. Pass only the arguments the tool needs.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Code and Claude Desktop send tools/list when they connect to a server. They send tools/call each time Claude decides to use a tool.

### 11.2 OpenAI

The OpenAI Agents SDK lists tools from its connected MCP servers and sends tools/call when the agent uses one. It can cache the tool list to avoid repeating the tools/list request.

### 11.3 Microsoft

VS Code agent mode lists tools from every configured MCP server and asks the user to confirm before it runs a tool call.

### 11.4 Google

Gemini CLI discovers tools from configured MCP servers at startup with tools/list. It runs them with tools/call. Its settings let you set a timeout per server.

### 11.5 GitHub

The official GitHub MCP server exposes many tools for issues and pull requests and repositories. Each action an agent takes there is one tools/call request.

### 11.6 AWS

AWS publishes open source MCP servers in its awslabs/mcp repository. Clients reach them with the same request methods as any other server.

### 11.7 Production architecture

A typical production client keeps a table of pending requests by id. Each entry has a timer. On completion or timeout the entry is removed and metrics are recorded per method.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a client that sends requests with timeouts and handles success and failure and concurrency.

### 12.2 Step-by-step implementation

1. Write a server with one fast tool and one slow tool.
2. Call the fast tool and print the result.
3. Call the slow tool with a short timeout and catch the MCPError.
4. Send three requests with asyncio.gather and confirm each answer matches its request.
5. Add a progress token to a long call and print every progress notification.

### 12.3 Production-ready approach

For production give every method a sensible timeout and handle the failure path in code. Show progress for long work and cancel requests the user abandons.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a missing or very long timeout. The app hangs when a server stops answering. Another bug is reading only the first page of a list because nextCursor was ignored.

### 13.2 Debugging techniques

When a request seems to hang check three things. Was a timeout set. Did the server receive the request. Did the server write anything else to stdout that broke the stream. MCP Inspector and the server log answer most of these.

### 13.3 Monitoring

Track latency and error rate and timeout rate per method. A rise in tools/call timeouts for one tool usually means its backend is slow.

### 13.4 Logging

Log the id and method and duration and outcome of every request. Leave large params out of normal logs.

### 13.5 Security

On the server treat every param as untrusted input. Validate tool arguments against the input schema before using them. Enforce limits on sizes and rates so one client cannot overload the server.

### 13.6 Cost optimization

Concurrent requests cut waiting time. Caching tools/list avoids repeating discovery on every turn. Cancelling abandoned work saves backend compute.

---

## 14. Summary

### 14.1 Key takeaways

- A request has an id and a method and optional params and expects exactly one response.
- Most requests go from client to server. In the classic protocol servers can also send sampling and elicitation requests.
- Every request needs a timeout and long ones benefit from progress and cancellation.

### 14.2 Important points to remember

- The id matches a response to its request.
- List methods are paged with a cursor.
- JSON-RPC batching is no longer part of MCP.
- The next lesson covers responses.

### 14.3 Quick revision

A request is an id and a method and params. It expects one response with a result or an error. Clients set a timeout on every request and send independent requests together. The next lesson covers responses and how a request is completed.

