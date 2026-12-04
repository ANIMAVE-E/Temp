# Server-Sent Events (SSE)

*AI Engineer › MCP › Transport Mechanisms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/server-sent-events-sse

The previous lesson covered Streamable HTTP where a server may answer a request with a stream of events. This lesson looks at that stream format itself: Server-Sent Events or SSE. It also covers the older MCP transport named HTTP with SSE which you will still meet in many existing servers and clients.

![A client sending one request and a server streaming events back](../images/server-sent-events-sse/1785824671888-453630551.png)

*Server-Sent Events carry updates one way from server to client.*

---

## 1. Introduction

### 1.1 What is it?

Server-Sent Events is a standard web format for a server to push a series of messages to a client over one HTTP response that stays open. The response has the content type text/event-stream. Each event is a few plain text lines such as event: and data: followed by a blank line. Data flows one way only from server to client. The client sends anything it needs to through separate normal HTTP requests.

### 1.2 Why does it exist?

Plain HTTP gives one request and one response. Some work produces results bit by bit: a long tool call that reports progress or a model that streams tokens. SSE lets the server send each piece as soon as it is ready while still using ordinary HTTP that proxies and load balancers and firewalls already understand. It is much simpler than a WebSocket when only the server needs to push.

### 1.3 Why should you learn it?

SSE appears in MCP in two places. Streamable HTTP (the current remote transport) uses an SSE stream whenever the server wants to send progress notifications or several messages before the final result. The older HTTP with SSE transport from the 2024-11-05 spec used a long lived SSE stream for every server message. Many hosted servers and clients still support it for backward compatibility so you need to recognise it when debugging.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A radio broadcast continuously sends updates to listeners who never need to talk back over the same channel to receive them. SSE works similarly letting a server continuously stream updates to a client without needing full two-way communication over that same connection.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An MCP server imports a month of sales files into a warehouse and each import takes two minutes. Without streaming the user stares at a spinner and the client may give up before the result arrives. With SSE the server sends a progress event after each file and the host can show 1 of 3 and 2 of 3 and then the final row count.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A WebSocket would also work but it needs a protocol upgrade and its own handling in every proxy and gateway. MCP's pattern is a client request followed by server updates so a one way stream over normal HTTP is enough and far easier to run.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Event stream | An HTTP response with content type text/event-stream that stays open and carries events over time |
| data field | A line starting with data: that carries the event payload. In MCP the payload is one JSON-RPC message |
| event field | An optional line naming the event type. The default type is message |
| id field | An optional event id. After a reconnect the client sends the last id it saw in the Last-Event-ID header |
| retry field | An optional hint telling the client how many milliseconds to wait before reconnecting |
| Blank line | An empty line marks the end of one event |
| One way | Events flow only from server to client on this response. The client talks back with separate requests |

### 3.2 Fundamental principles

A client sends one HTTP request. The server replies with status 200 and content type text/event-stream and then keeps writing events into the open response body. The client reads them one at a time as they arrive.

![A client sending one HTTP request and the server sending a stream of events event event event over time](../images/server-sent-events-sse/1785823465549-180483708.png)

*One request and then a stream of events from the server.*

### 3.3 Important components

- The event stream: the open HTTP response that carries every event.
- The fields inside each event: data and optionally event and id and retry.
- The one way direction which is the key difference from a WebSocket.
- Last-Event-ID which lets a client that lost the connection ask the server to resume from where it stopped.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client sends an HTTP request with the header Accept: text/event-stream.
> - The server replies with status 200 and content type text/event-stream but does not finish the response.
> - Each time it has something to send the server writes an event: optional id and event lines then one or more data lines then a blank line.
> - The client parses each event as soon as the blank line arrives and acts on it.
> - The server closes the stream when the work is done. If the connection drops early the client can reconnect and send Last-Event-ID.

### 4.2 Internal processing

A WebSocket is a two way channel that starts with an HTTP upgrade and then speaks its own framing protocol. SSE stays plain HTTP and sends only from server to client. That makes it simpler to build and easier to pass through existing web infrastructure.

![WebSocket as bidirectional and more complex compared with SSE as one way server to client and simpler](../images/server-sent-events-sse/1785823467361-137284667.png)

*A WebSocket is two way. SSE is one way and stays plain HTTP.*

### 4.3 Data flow

On the wire an event is plain UTF-8 text. Here is one MCP progress notification sent as an SSE event:

```text
event: message
data: {"jsonrpc":"2.0","method":"notifications/progress","params":{"progressToken":"t1","progress":2,"total":3}}

```

The blank line after the data line ends the event. Lines beginning with a colon are comments that clients ignore. Servers often send one every few seconds to stop proxies from closing an idle stream.

![An SSE stream with a data colon event payload field newline separated events and standard HTTP with no special protocol](../images/server-sent-events-sse/1785823469430-941800116.png)

*Each event is plain text lines ending with a blank line.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In Streamable HTTP the client POSTs a JSON-RPC request to the server's single endpoint. For a quick call the server may reply with plain JSON. For a long call it replies with an SSE stream that carries progress notifications and then the final response after which the stream ends.

The older HTTP with SSE transport worked differently. The client first opened a long lived GET stream on an /sse endpoint. The server's first event was named endpoint and gave a URL for posting messages. The client then sent every request as a POST to that URL and the server answered 202 Accepted. The real JSON-RPC responses came back over the SSE stream. Streamable HTTP replaced this design in the 2025-03-26 spec because it needed two endpoints and a stream that had to stay open for the whole session.

![A client sending a request via normal HTTP POST and the server streaming progress and the final response via SSE](../images/server-sent-events-sse/1785823471363-611353434.png)

*The client posts a request and the server streams progress and then the result.*

### 5.2 Component interaction

- The previous lesson on HTTP transport showed that a Streamable HTTP reply can be an SSE stream. This lesson explains what is inside that stream.
- Progress notifications from Module 4 are the most common thing carried in an MCP SSE stream.
- The next lesson covers remote MCP servers and how clients reach and authenticate with them across the network.
- The reconnection strategies lesson later in this module builds on the Last-Event-ID idea introduced here.

### 5.3 Scalability considerations

Each open SSE stream holds a connection and a little memory on the server. An async server such as uvicorn can hold thousands of idle streams but long lived streams still limit how quickly you can drain and restart instances. The old HTTP with SSE transport kept one stream open per session for hours and also needed sticky routing because the POST had to reach the instance holding the stream. Streamable HTTP mostly opens a stream only for the length of one request which is much easier to scale.

### 5.4 Where it fits in production

In production SSE is used for streaming progress and results from remote MCP servers over Streamable HTTP. Servers that must support older clients often expose the legacy /sse endpoint as well.

---

## 6. Examples

### 6.1 Beginner example

First see the raw format without MCP. This small Starlette app streams three progress events and a result for a pretend import job. Save it as sse_server.py and run it.

```python
import asyncio
import json

import uvicorn
from starlette.applications import Starlette
from starlette.responses import StreamingResponse
from starlette.routing import Route

FILES = ["jan.csv", "feb.csv", "mar.csv"]


def sse_event(data: dict, event: str | None = None, event_id: int | None = None) -> str:
    lines = []
    if event_id is not None:
        lines.append(f"id: {event_id}")
    if event is not None:
        lines.append(f"event: {event}")
    lines.append(f"data: {json.dumps(data)}")
    return "\n".join(lines) + "\n\n"


async def import_sales(request):
    async def events():
        for i, name in enumerate(FILES, start=1):
            await asyncio.sleep(0.5)
            yield sse_event({"done": i, "total": len(FILES), "file": name}, "progress", i)
        yield sse_event({"rows_imported": 1250}, "result", len(FILES) + 1)

    return StreamingResponse(
        events(),
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache"},
    )


app = Starlette(routes=[Route("/import", import_sales)])

if __name__ == "__main__":
    uvicorn.run(app, host="127.0.0.1", port=8001)
```

Now read the stream with curl. The -N flag turns off buffering so each event prints as soon as it arrives about half a second apart:

```bash
curl -N -i http://127.0.0.1:8001/import
```

```text
HTTP/1.1 200 OK
server: uvicorn
cache-control: no-cache
content-type: text/event-stream; charset=utf-8
transfer-encoding: chunked

id: 1
event: progress
data: {"done": 1, "total": 3, "file": "jan.csv"}

id: 2
event: progress
data: {"done": 2, "total": 3, "file": "feb.csv"}

id: 3
event: progress
data: {"done": 3, "total": 3, "file": "mar.csv"}

id: 4
event: result
data: {"rows_imported": 1250}
```

### 6.2 Intermediate example

Now the legacy MCP HTTP with SSE transport. SDK 2 still supports it on both sides. Save this server as legacy_server.py and run it.

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("weather")


@mcp.tool()
def forecast(city: str) -> str:
    """Return a short forecast for a city."""
    return f"{city}: 31 C and humid"


if __name__ == "__main__":
    mcp.run(transport="sse", host="127.0.0.1", port=8002)
```

Open its SSE endpoint with curl and look at the first event:

```bash
curl -N -i http://127.0.0.1:8002/sse
```

```text
HTTP/1.1 200 OK
server: uvicorn
cache-control: no-store
connection: keep-alive
x-accel-buffering: no
content-type: text/event-stream; charset=utf-8
transfer-encoding: chunked

event: endpoint
data: /messages/?session_id=ecfcdbd2ff9e45dd8ffdbfe72c84d547
```

That endpoint event tells the client where to POST its messages. The session id ties those POSTs to this open stream. The SDK's sse_client does all of this for you:

```python
import asyncio

from mcp import ClientSession
from mcp.client.sse import sse_client


async def main():
    async with sse_client("http://127.0.0.1:8002/sse") as (read, write):
        async with ClientSession(read, write) as session:
            await session.initialize()
            result = await session.call_tool("forecast", {"city": "Chennai"})
            print(result.content[0].text)


asyncio.run(main())
```

```text
Chennai: 31 C and humid
```

The server log shows a GET /sse that stays open and then each client message as POST /messages/?session_id=... answered with 202 Accepted. The actual results travelled back over the stream.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A data team's MCP server exposes an import_sales tool. When a host calls it over Streamable HTTP the server answers with an SSE stream. It sends a progress notification after each file and then the final result. The host shows a live progress bar and the call never sits silent long enough to hit a timeout.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete client for the import stream from section 6.1. It uses httpx with the httpx-sse helper which parses events for you. Run it while sse_server.py is running.

```python
import asyncio
import json

import httpx
from httpx_sse import aconnect_sse


async def main():
    async with httpx.AsyncClient(timeout=None) as client:
        async with aconnect_sse(client, "GET", "http://127.0.0.1:8001/import") as source:
            async for sse in source.aiter_sse():
                payload = json.loads(sse.data)
                print(sse.id, sse.event, payload)
                if sse.event == "result":
                    break


asyncio.run(main())
```

```text
1 progress {'done': 1, 'total': 3, 'file': 'jan.csv'}
2 progress {'done': 2, 'total': 3, 'file': 'feb.csv'}
3 progress {'done': 3, 'total': 3, 'file': 'mar.csv'}
4 result {'rows_imported': 1250}
```

### 7.2 Code explanation

- sse_event builds one event. id and event lines are optional and the blank line at the end closes the event.
- json.dumps makes the payload valid JSON. Hand built strings with single quotes are a common bug because they are not JSON.
- media_type text/event-stream tells the client to treat the body as an event stream. Cache-Control: no-cache stops caches from holding it back.
- On the client aconnect_sse opens the request and aiter_sse yields each parsed event with its id and event and data.
- timeout=None stops httpx from cutting the stream when it goes quiet between events. A real client should set a sensible read timeout instead.

### 7.3 Best coding practices

- Always serialise data with a JSON library and end every event with a blank line.
- Send a comment line or a ping every 15 to 30 seconds on streams that may sit idle so proxies do not close them.
- Give events ids when the stream must survive reconnects so the client can send Last-Event-ID.
- Close the stream once the final result is sent.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs. In Python Streamable HTTP uses SSE internally and mcp.client.sse.sse_client plus run(transport="sse") cover the legacy transport.
- sse-starlette and Starlette's StreamingResponse on the server side in Python.
- httpx-sse in Python and the browser's built in EventSource in JavaScript for reading streams.

### 8.2 Frameworks

MCPServer in SDK 2 (FastMCP in SDK 1.x) can serve the legacy transport with run(transport="sse"). New servers should use transport="streamable-http" and add the legacy endpoint only if older clients need it.

### 8.3 Tools

curl -N shows the raw stream exactly as sent. The browser's developer tools show event streams in the network tab. MCP Inspector can connect to both Streamable HTTP and legacy SSE servers.

### 8.4 When to use each

Use SSE when only the server needs to push updates during a request. Use a WebSocket only when both sides must send freely at any time. For new MCP servers choose Streamable HTTP and let it decide when to stream.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Plain HTTP with no upgrade handshake so it works through most proxies and gateways.
- Very simple text format that is easy to read and debug with curl.
- Built in ideas for resuming (id and Last-Event-ID) and reconnect timing (retry).

### 9.2 Drawbacks

- One way only. The client needs separate requests to send anything.
- Long open streams hold server connections and some proxies buffer or cut them.
- Under HTTP/1.1 browsers allow only about six connections per site so many open streams can block other requests.

### 9.3 Trade-offs

SSE gives up two way messaging for simplicity and compatibility with normal web infrastructure. That fits MCP well because the client already sends its messages as ordinary POST requests.

### 9.4 Common mistakes

- Sending payloads that are not valid JSON such as Python dict strings with single quotes.
- Forgetting the blank line so the client never sees the event end.
- Leaving proxy buffering on so events arrive all at once at the end.
- Building a new server on the deprecated HTTP with SSE transport instead of Streamable HTTP.

---

## 10. Best Practices

### 10.1 Industry standards

Current MCP servers use Streamable HTTP and stream with SSE only when needed. The legacy /sse plus /messages pair is kept only for backward compatibility.

### 10.2 Optimization techniques

Send progress events at a steady useful rate such as once per file or once per second rather than for every tiny step. Turn off response buffering in nginx (the SDK sends X-Accel-Buffering: no for this reason) and in any API gateway.

### 10.3 Performance recommendations

Close each stream as soon as its final message is sent. Prefer short streams tied to one request over one long stream per session.

---

## 11. Real Company Usage

### 11.1 Google

Gemini CLI can connect to a legacy SSE server through a url setting and to a Streamable HTTP server through httpUrl in its settings file.

### 11.2 OpenAI

OpenAI's Responses API remote MCP tool and the Agents SDK can connect to servers over Streamable HTTP or the older SSE transport. The Agents SDK has separate MCPServerSse and MCPServerStreamableHttp classes.

### 11.3 Anthropic

Anthropic's MCP connector in the Messages API accepts remote servers over Streamable HTTP or SSE. Anthropic's API also streams model output to clients using Server-Sent Events.

### 11.4 Cloudflare

Cloudflare's guides for hosting remote MCP servers on Workers have supported both the legacy SSE endpoint and Streamable HTTP so that older clients keep working.

### 11.5 Amazon

Amazon Bedrock AgentCore Runtime hosts MCP servers that speak Streamable HTTP so any streamed replies from those servers use SSE.

### 11.6 Microsoft

VS Code supports remote MCP servers of type http and falls back to the legacy SSE transport when a server only offers that.

### 11.7 Production architecture

A typical production server exposes one Streamable HTTP endpoint that streams with SSE for long calls. It may keep a legacy /sse endpoint for old clients. Proxy buffering is turned off on the stream routes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build the import job stream from section 6 and a client that shows progress as it arrives. Then connect to an MCP server over the legacy SSE transport and watch its traffic.

### 12.2 Step-by-step implementation

1. Build the Starlette endpoint that streams progress events and a result.
2. Read it with curl -N and check each event arrives on its own.
3. Write the httpx-sse client and stop when the result event arrives.
4. Run the legacy MCP server and find the endpoint event with curl.
5. Call a tool with sse_client and match each POST in the server log to the response on the stream.

### 12.3 Production-ready approach

A production ready stream uses valid JSON in every event and gives events ids. It sends keep alive comments on idle streams and closes the stream after the final result. It runs behind a proxy with buffering turned off.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are events that all arrive at once at the end because a proxy buffered the response and payloads that fail to parse because they are not real JSON. Another is a stream that never closes after the work is done.

### 13.2 Debugging techniques

Hit the endpoint directly with curl -N -i. Check the content type is text/event-stream and that events arrive one by one. If they arrive together the buffering is in a proxy or in your server code. For the legacy transport check that the endpoint event arrives first and that POSTs to the messages URL return 202.

### 13.3 Monitoring

Track the number of open streams and how long each stays open. A count that only goes up points to streams that are never closed.

### 13.4 Logging

Log when each stream opens and closes along with the session id and the number of events sent. Do not log the full payload of every event in production.

### 13.5 Security

Protect SSE endpoints with the same authentication as any other MCP endpoint. Browser EventSource cannot send custom headers so a browser client needs cookies or a short lived token. Never put a long lived secret in the URL.

### 13.6 Cost optimization

Close streams promptly and avoid one long stream per idle session. Short request scoped streams let instances scale down when traffic is low.

---

## 14. Summary

### 14.1 Key takeaways

- SSE streams events from server to client over one open HTTP response with content type text/event-stream.
- Each event is plain text lines (data and optionally event and id and retry) ended by a blank line.
- Streamable HTTP uses an SSE stream for progress and multi message replies. The older HTTP with SSE transport used a long lived /sse stream plus a POST endpoint.

### 14.2 Important points to remember

- SSE is one way. Clients send through separate POST requests.
- The legacy HTTP with SSE transport is deprecated since the 2025-03-26 spec but still widely supported.
- Turn off proxy buffering and send keep alive comments on idle streams.
- The next lesson covers remote MCP servers.

### 14.3 Quick revision

SSE is a simple text format for one way streaming over HTTP. MCP uses it inside Streamable HTTP for progress and multi part replies and used it for every server message in the older HTTP with SSE transport. The next lesson covers remote MCP servers and how clients reach them across the network.

