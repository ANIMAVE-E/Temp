# Request-Response Flow

*AI Engineer › MCP › MCP Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/request-response-flow

The previous lesson covered state management: tracking data across a session. This lesson goes back to the server dispatcher you met in the server architecture lesson and follows a request through the whole request-response flow in much more detail.

![A client request passing through transport a dispatcher and a handler](../images/request-response-flow/1785824638206-425864649.png)

*This diagram shows the request-response flow through a server.*

---

## 1. Introduction

### 1.1 What is it?

Request-response flow is the complete detailed path a request takes: from the client through the transport into the server dispatcher through any middleware into a handler and back again as a response.

### 1.2 Why does it exist?

Understanding this full flow in detail is essential for debugging exactly where in the pipeline a request is failing or slowing down.

### 1.3 Why should you learn it?

This detailed flow is what you actually trace when debugging a real production issue, which makes it one of the most practically useful topics in this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A package moving through a shipping network passes through several distinct checkpoints sorting customs and delivery before reaching its destination. A request moves through a similarly distinct set of checkpoints transport dispatch middleware and handler before a response comes back.

### 2.2 Business problem

> 💡 **Business problem**
> 
> When a tool call is slow or failing a team needs to know exactly which stage of this pipeline is the actual bottleneck or point of failure rather than guessing across the whole system.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A precise mental model of this full flow turns vague debugging guesswork into a systematic process of checking each stage in order.

---

## 3. Core Concepts

### 3.1 Key terminology

| Stage | What Happens |
|---|---|
| Transport | The raw bytes of the request arrive at the server |
| Dispatcher | Reads the method and routes to the correct handler |
| Middleware | Optional steps like validation auth and logging before the handler runs |
| Handler | The actual capability logic tool resource or prompt implementation |

### 3.2 Fundamental principles

A request travels from the client through the transport into the server dispatcher into a handler through backend logic and finally back along the response path to the client.

![A client sending a request through transport to the server dispatcher to a handler to backend logic and back along the response path to the client](../images/request-response-flow/1785801812843-935571503.png)

*This full path is exactly what happens end to end for every single request in a production MCP system.*

### 3.3 Important components

- The dispatcher already introduced in server architecture covered here in more technical depth.
- Middleware covered here as optional steps that run before the actual handler.
- The handler covered here as where the real capability logic executes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The dispatcher receives a parsed request and identifies its target handler based on the method.
> - Any configured middleware runs first such as validation authentication or logging.
> - The handler executes calling into backend logic as needed.
> - The result or any error gets wrapped into a response and sent back along the transport to the client.

### 4.2 Internal processing

Before a handler runs a request commonly passes through middleware stages like validation an authentication check and logging.

![A request passing through validation an auth check and logging before reaching the handler](../images/request-response-flow/1785801814342-891163444.png)

*This middleware chain is exactly what lets cross-cutting concerns covered further in Module 12 Authentication and Security be handled consistently without duplicating logic in every individual handler.*

### 4.3 Data flow

A well built dispatcher handles several requests at the same time instead of strictly one after another. Because a fast request can finish before a slow one that arrived earlier, responses go back in completion order and the client pairs each one with its request through the id field.

![Request 1 request 2 and request 3 all being handled concurrently by the dispatcher](../images/request-response-flow/1785801815754-171396509.png)

*This concurrent handling is exactly what lets a server stay responsive under real production load with multiple simultaneous requests.*

Errors also take two different paths in MCP, and mixing them up is a common beginner mistake. A protocol error means the request itself could not be processed: an unknown method, invalid parameters or a crash inside the server. It comes back as a JSON-RPC error object with a numeric code. A tool execution error means the tool ran but failed, for example an order id that does not exist. For tools/call that comes back as a normal result with isError set to true, so the model can read the message and try something else.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

When a handler throws an unexpected exception the dispatcher catches it and turns it into a JSON-RPC error with code -32603 (Internal error). It should not copy the raw exception text into the reply, because stack details can leak file paths or secrets. The full error goes to the server log instead.

![A handler throwing an error the dispatcher catching and wrapping it and an error response being sent to the client](../images/request-response-flow/1785801817285-697808920.png)

*This error path ensures a failing handler produces a well formed error response, as covered in the responses lesson of Module 2, instead of crashing the whole server.*

### 5.2 Component interaction

- The next lesson covers multi-server architecture: hosts that manage many servers at once.
- This builds on the server architecture lesson earlier in this module, which introduced the dispatcher at a higher level.
- The error-responses lesson in Module 4 MCP Communication Protocol covers JSON-RPC error codes in depth.

### 5.3 Scalability considerations

Concurrent request handling is essential for a server to scale since sequential processing would create a bottleneck under real load.

### 5.4 Where it fits in production

Every single request handled by a production MCP server travels through this exact detailed flow making it the most fundamental execution path in the entire system.

---

## 6. Examples

### 6.1 Beginner example

Here is the real flow with the Python SDK 2.x. The SDK is the dispatcher: it reads tools/call, finds the order_status function and wraps whatever happens into a result. Three calls show the three outcomes: success, an expected tool failure raised with ToolError, and a tool that does not exist.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

server = MCPServer("orders")
ORDERS = {"A101": "shipped", "A102": "packed"}


@server.tool()
def order_status(order_id: str) -> str:
    """Return the delivery status of an order."""
    if order_id not in ORDERS:
        raise ToolError(f"No order with id {order_id}")
    return ORDERS[order_id]


async def main() -> None:
    async with Client(server) as client:
        ok = await client.call_tool("order_status", {"order_id": "A101"})
        print("ok:", ok.is_error, ok.content[0].text)

        failed = await client.call_tool("order_status", {"order_id": "Z999"})
        print("tool error:", failed.is_error, failed.content[0].text)

        try:
            unknown = await client.call_tool("cancel_order", {"order_id": "A101"})
            print("unknown tool:", unknown.is_error, unknown.content[0].text)
        except Exception as err:
            print("protocol error:", type(err).__name__, err)


asyncio.run(main())
```

```text
ok: False shipped
tool error: True Error executing tool order_status: No order with id Z999
unknown tool: True Unknown tool: cancel_order
```

ToolError is the way to report a failure you expected, and its message reaches the model. If a tool raises any other exception, the SDK treats it as a crash, logs the traceback on the server and sends only a generic message to the client.

### 6.2 Intermediate example

Section 7 builds the same flow by hand with middleware so you can see every stage. Authentication is worth one note here. For a Streamable HTTP server, authentication usually happens before dispatch at the HTTP layer: a missing or bad bearer token gets an HTTP 401 and the JSON-RPC dispatcher never sees the request. Validation, logging and timing are the steps that run as middleware around the dispatcher.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production server records how long each stage takes for every request: transport, middleware and handler. When latency jumps after a release, the per stage numbers show at once whether a new validation step or a slow database call in one handler is responsible.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small JSON-RPC dispatcher written by hand. It runs two middleware steps, routes by method, returns proper JSON-RPC errors with standard codes, and handles five requests concurrently. Watch the order of the replies in the output.

```python
import asyncio
import json
import time

INVALID_REQUEST = -32600
METHOD_NOT_FOUND = -32601
INVALID_PARAMS = -32602
INTERNAL_ERROR = -32603


class RpcError(Exception):
    def __init__(self, code: int, message: str) -> None:
        super().__init__(message)
        self.code = code


async def validate(request: dict) -> dict:
    if request.get("jsonrpc") != "2.0" or "method" not in request:
        raise RpcError(INVALID_REQUEST, "Invalid Request")
    request.setdefault("params", {})
    return request


async def log_request(request: dict) -> dict:
    print(f"-> id={request['id']} {request['method']}")
    return request


async def get_weather(params: dict) -> dict:
    if "city" not in params:
        raise RpcError(INVALID_PARAMS, "city is required")
    await asyncio.sleep(0.2)
    return {"city": params["city"], "temp_c": 31}


async def run_report(params: dict) -> dict:
    await asyncio.sleep(0.5)
    return {"rows": 120}


async def crash(params: dict) -> dict:
    return {"value": 1 / 0}


HANDLERS = {"weather/get": get_weather, "report/run": run_report, "debug/crash": crash}
MIDDLEWARE = [validate, log_request]


async def dispatch(request: dict) -> dict:
    start = time.perf_counter()
    request_id = request.get("id")
    try:
        for step in MIDDLEWARE:
            request = await step(request)
        handler = HANDLERS.get(request["method"])
        if handler is None:
            raise RpcError(METHOD_NOT_FOUND, f"Method not found: {request['method']}")
        reply = {"jsonrpc": "2.0", "id": request_id, "result": await handler(request["params"])}
    except RpcError as err:
        reply = {"jsonrpc": "2.0", "id": request_id,
                 "error": {"code": err.code, "message": str(err)}}
    except Exception:
        reply = {"jsonrpc": "2.0", "id": request_id,
                 "error": {"code": INTERNAL_ERROR, "message": "Internal error"}}
    print(f"<- id={request_id} after {time.perf_counter() - start:.1f} s")
    return reply


async def main() -> None:
    requests = [
        {"jsonrpc": "2.0", "id": 1, "method": "report/run"},
        {"jsonrpc": "2.0", "id": 2, "method": "weather/get", "params": {"city": "Bhopal"}},
        {"jsonrpc": "2.0", "id": 3, "method": "weather/get", "params": {}},
        {"jsonrpc": "2.0", "id": 4, "method": "orders/delete"},
        {"jsonrpc": "2.0", "id": 5, "method": "debug/crash"},
    ]
    start = time.perf_counter()
    replies = await asyncio.gather(*(dispatch(r) for r in requests))
    print(f"all five done in {time.perf_counter() - start:.1f} s")
    for reply in replies:
        print(json.dumps(reply))


asyncio.run(main())
```

```text
-> id=1 report/run
-> id=2 weather/get
-> id=3 weather/get
<- id=3 after 0.0 s
-> id=4 orders/delete
<- id=4 after 0.0 s
-> id=5 debug/crash
<- id=5 after 0.0 s
<- id=2 after 0.2 s
<- id=1 after 0.5 s
all five done in 0.5 s
{"jsonrpc": "2.0", "id": 1, "result": {"rows": 120}}
{"jsonrpc": "2.0", "id": 2, "result": {"city": "Bhopal", "temp_c": 31}}
{"jsonrpc": "2.0", "id": 3, "error": {"code": -32602, "message": "city is required"}}
{"jsonrpc": "2.0", "id": 4, "error": {"code": -32601, "message": "Method not found: orders/delete"}}
{"jsonrpc": "2.0", "id": 5, "error": {"code": -32603, "message": "Internal error"}}
```

### 7.2 Code explanation

- validate and log_request are middleware. Each takes the request and returns it, or raises RpcError to stop the request early.
- An unknown method gets -32601, missing parameters get -32602, and an unexpected crash gets -32603 with a generic message. Every reply carries jsonrpc 2.0 and the original id.
- asyncio.gather runs all five requests together. Request 1 started first but finished last, and the whole batch took about 0.5 seconds instead of 0.7 seconds one after another.
- The timing line printed for each request is the simplest form of per stage instrumentation.

### 7.3 Best coding practices

- Keep middleware focused on cross-cutting concerns leaving actual capability logic to the handler itself.
- Always catch handler errors at the dispatcher level ensuring a clean well-formed error response every time.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs, such as MCPServer in the Python SDK 2.x (called FastMCP in version 1), which handle dispatch, argument validation and error wrapping for you.
- ASGI middleware from Starlette, which the Python SDK uses under its HTTP transport for things like bearer token checks.

### 8.2 Frameworks

Because the Python SDK's HTTP transport is a Starlette app, ordinary ASGI middleware can add request ids, timing or rate limits in front of the MCP endpoint.

### 8.3 Tools

Distributed tracing tools such as OpenTelemetry can record a span for each stage of a request, from the HTTP layer down to the tool handler, and show the whole path in a trace viewer.

### 8.4 When to use each

Rely on the SDK's built in dispatch for most servers. Add your own middleware only for cross cutting needs such as timing, request ids or rate limits.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A well-defined flow makes debugging systematic rather than guesswork.
- Middleware lets cross-cutting concerns be handled consistently without duplicating logic across every handler.

### 9.2 Drawbacks

- Too many middleware stages can add noticeable latency to every single request.
- A poorly designed dispatcher can become a bottleneck if it does not handle requests concurrently.

### 9.3 Trade-offs

Adding middleware trades a small amount of per-request overhead for much more consistent centralized handling of cross-cutting concerns.

### 9.4 Common mistakes

- Letting a handler error crash the entire server instead of being caught and wrapped into a proper error response.
- Processing requests strictly sequentially instead of concurrently creating an unnecessary bottleneck.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always wraps handler execution in error handling at the dispatcher level never letting one failure crash the whole server.

### 10.2 Optimization techniques

Keep middleware stages lightweight and fast since they run on the critical path of every single request.

### 10.3 Performance recommendations

Process independent requests concurrently rather than sequentially maximizing throughput under real load.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini CLI shows each MCP tool call and its result or error in the terminal, which is a handy way to watch the request-response flow from the client side.

### 11.2 OpenAI

The OpenAI Agents SDK has built in tracing that records MCP tool listing and tool calls as spans, so you can see how long each call took.

### 11.3 Meta

Meta has not published details of its MCP servers. Any large deployment would instrument each stage of the flow in the way this lesson describes.

### 11.4 Netflix

Netflix has not published MCP specific details. Its engineering blog does describe heavy use of distributed tracing across services, which is the same idea applied here.

### 11.5 Amazon

AWS X-Ray and CloudWatch can trace requests through services that host MCP servers on AWS, stage by stage.

### 11.6 Microsoft

VS Code writes an output log for every MCP server, where you can see the requests it sends and the errors that come back.

### 11.7 Production architecture

A typical production server instruments every stage of this flow with timing and logging making performance and error debugging systematic rather than guesswork.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server with a middleware chain and instrument each stage with timing logs to trace a request's full path.

### 12.2 Step-by-step implementation

1. Build a dispatcher with two middleware stages validation and logging.
2. Add timing instrumentation around each stage.
3. Trigger a request and confirm the timing logs show its full path clearly.
4. Introduce a deliberate handler error and confirm it produces a proper error response rather than a crash.

### 12.3 Production-ready approach

A production-ready approach instruments every stage of the request-response flow making performance issues and failures easy to trace precisely.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a slow middleware step that adds latency to every request without being measured on its own. Another is raising a plain exception for an expected tool failure, so the model only sees a generic error message instead of a useful one.

### 13.2 Debugging techniques

When a request is slow measure each stage of the flow individually transport dispatch middleware and handler to isolate the actual bottleneck.

### 13.3 Monitoring

Track latency broken down by stage not just total request time to identify exactly where slowdowns occur.

### 13.4 Logging

Log entry and exit timestamps for each stage of the flow enabling precise stage-by-stage debugging.

### 13.5 Security

Place authentication and validation middleware early in the flow rejecting invalid or unauthorized requests before they reach expensive handler logic.

### 13.6 Cost optimization

Reject invalid requests as early as possible in the flow avoiding wasted processing on requests that were never going to succeed.

---

## 14. Summary

### 14.1 Key takeaways

- Request-response flow traces a request through transport dispatch middleware handler and back.
- Middleware handles cross-cutting concerns consistently without duplicating logic in every handler.
- A well-built dispatcher processes requests concurrently and handles errors gracefully.

### 14.2 Important points to remember

- Instrumenting each stage individually is essential for systematic performance and error debugging.
- Always wrap handler execution in error handling at the dispatcher level.
- The next lesson covers multi-server architecture examining hosts managing many servers at scale.

### 14.3 Quick revision

Request-response flow traces a request through transport dispatch optional middleware and a handler with the dispatcher handling concurrency and errors gracefully throughout. The next lesson covers multi-server architecture examining hosts managing many servers at scale.

