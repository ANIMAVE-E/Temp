# Batching in MCP

*AI Engineer › Deployment & LLMOps › Inference Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/batching

The previous lesson covered error responses. This lesson covers batching a JSON-RPC 2.0 feature that sends several messages together as one array. MCP supported it only in its 2025-03-26 revision and removed it again in 2025-06-18. So this lesson explains how batching works and what current MCP clients do instead.

![Request 1 2 and 3 sent together using one round trip](../images/batching/1785824651813-531796225.png)

*This diagram shows batching sending multiple requests in one round trip.*

---

## 1. Introduction

### 1.1 What is it?

Batching is sending several JSON-RPC requests or notifications together as a single JSON array. The receiver replies with one array that holds a response for every request in the batch. Notifications inside the batch get no response entry.

### 1.2 Why does it exist?

Batching exists in JSON-RPC 2.0 to cut network overhead when a client has several independent requests ready at the same time. Over plain HTTP one POST carrying an array costs one round trip instead of several.

### 1.3 Why should you learn it?

You need to understand batching for two reasons. You may still meet it in MCP servers and logs from the 2025-03-26 era. And you need to know why current MCP revisions reject it and how concurrent requests give a client almost the same benefit.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Making three separate trips to the grocery store for three separate items wastes far more time than making one trip and buying all three at once. Batching works the same way combining several independent requests into one network trip instead of several separate ones.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A client needing results from three independent tools would otherwise pay the network latency cost three separate times. Plain JSON-RPC batching sends all three in one round trip. Current MCP gets a similar result differently: the client sends all three requests back to back without waiting and the responses come back as soon as each one is ready.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Over a high latency network connection unnecessary separate round trips can add up to meaningfully worse performance especially for many small independent requests.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Batch request | An array of request and notification objects sent together |
| Batch response | An array of the responses for the requests in the batch matched by id in any order |
| Round trip | One full send-and-receive cycle over the network |
| MCP status | Added in the 2025-03-26 revision and removed in 2025-06-18. Current revisions do not support batches |

### 3.2 Fundamental principles

Without batching three independent requests each require their own separate round trip adding latency three times over.

![Request 1 request 2 and request 3 each requiring their own separate round trip](../images/batching/1785822659834-273739334.png)

*This unbatched pattern is exactly what batching is designed to improve on especially when several independent requests could just as easily be sent together.*

### 3.3 Important components

- The batch request array covered in this lesson as multiple requests sent together.
- The batch response array covered here as the matched set of corresponding replies.
- Round trip reduction covered here as the core performance benefit batching provides.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client identifies several independent requests it needs to send at the same time.
> - In plain JSON-RPC it packages them into a single JSON array and sends the array in one transmission.
> - The server processes each request in the batch in any order and returns an array of responses each identified by its original id.
> - In current MCP revisions the client skips the array. It sends each request as its own message right away and matches each response by id as it arrives.

### 4.2 Internal processing

With batching requests 1 2 and 3 are sent together as one array using just one round trip and the server returns responses 1 2 and 3 together as one array too.

![Request 1 2 and 3 sent as one array using one round trip with the server returning response 1 2 and 3 as one array](../images/batching/1785822661605-990113644.png)

*This single round trip is exactly the performance benefit batching provides compared to the three separate round trips shown in the unbatched version.*

### 4.3 Data flow

A batch response array still identifies each individual response by its matching id letting the client correctly correlate each result back to its originating request.

![A batch response containing the response for id 1 id 2 and id 3](../images/batching/1785822663950-781064688.png)

*This id-based matching already covered in the message ids lesson is exactly what still applies inside a batch ensuring each response correctly correlates to its original request even when sent together.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In plain JSON-RPC batching fits many independent calls sent at once but it is a poor fit for a sequential chain where each request depends on the previous result. The same rule applies to concurrent requests in current MCP: only independent calls can run in parallel.

![Many independent discovery calls as a good fit for batching and one sequential dependent chain as a poor fit for batching](../images/batching/1785822665744-656388709.png)

*This distinction is exactly what determines whether batching actually helps a given scenario since dependent requests cannot be usefully batched together in the first place.*

### 5.2 Component interaction

- The next lesson covers streaming sending data incrementally over time a different optimization approach than batching.
- This connects directly to message ids covered earlier in this module since id matching is what makes both batches and concurrent requests work.
- It also connects to the Streamable HTTP transport covered in Module 5 which in the 2025-03-26 revision could carry a JSON array of messages in one POST body.

### 5.3 Scalability considerations

A JSON-RPC batch reduces round trips but one very large batch is a big single payload and the client may wait for the whole array. Concurrent separate requests avoid this since each response can be used as soon as it arrives.

### 5.4 Where it fits in production

Production MCP systems on current protocol versions do not send JSON-RPC batches. They send independent requests concurrently over one session and match the responses by id which gives most of the latency benefit.

---

## 6. Examples

### 6.1 Beginner example

A JSON-RPC batch from the MCP 2025-03-26 era that carries two independent tool calls in one array.

```json
[
  {"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "task_status", "arguments": {"task": "build"}}},
  {"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "task_status", "arguments": {"task": "test"}}}
]
```

A server speaking 2025-06-18 or later does not accept this array. It expects each message on its own.

### 6.2 Intermediate example

Matching a batch response back to its requests by id. The response array arrives in a different order and contains an error for one request while the notification in the batch gets no response at all.

```python
batch_request = [
    {"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "task_status", "arguments": {"task": "build"}}},
    {"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "task_status", "arguments": {"task": "test"}}},
    {"jsonrpc": "2.0", "method": "notifications/progress", "params": {"progressToken": "t1", "progress": 1}},
]

batch_response = [
    {"jsonrpc": "2.0", "id": 2, "error": {"code": -32602, "message": "Unknown tool"}},
    {"jsonrpc": "2.0", "id": 1, "result": {"content": [{"type": "text", "text": "build: done"}]}},
]


def match_batch_responses(requests, responses):
    by_id = {response["id"]: response for response in responses}
    return {r["id"]: by_id.get(r["id"]) for r in requests if "id" in r}


for request_id, response in match_batch_responses(batch_request, batch_response).items():
    outcome = "error" if "error" in response else "result"
    print(request_id, outcome)

# Output:
# 1 result
# 2 error

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> On a current MCP version a client that needs the status of five background tasks sends five tools/call requests back to back without waiting and then awaits all five responses. It gets close to the speed of one round trip without using a batch.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable illustration of the current MCP way to get the benefit of batching. It calls the same slow tool three times one by one and then three times concurrently using the official Python SDK 2.x.

```python
import asyncio
import time

from mcp.client import Client
from mcp.server import MCPServer

mcp = MCPServer("status-server")


@mcp.tool()
async def task_status(task: str) -> str:
    await asyncio.sleep(0.5)
    return f"{task}: done"


async def main():
    tasks = ["build", "test", "deploy"]
    async with Client(mcp) as client:
        start = time.perf_counter()
        for task in tasks:
            await client.call_tool("task_status", {"task": task})
        print(f"one by one: {time.perf_counter() - start:.1f}s")

        start = time.perf_counter()
        results = await asyncio.gather(
            *(client.call_tool("task_status", {"task": task}) for task in tasks)
        )
        print(f"concurrent: {time.perf_counter() - start:.1f}s")
        for result in results:
            print(result.content[0].text)


asyncio.run(main())

# Output (timings are approximate):
# one by one: 1.5s
# concurrent: 0.5s
# build: done
# test: done
# deploy: done

```

### 7.2 Code explanation

- Each call_tool is a separate tools/call request. Over a real transport such as stdio or Streamable HTTP each one travels as its own JSON-RPC message with its own id so no array is ever sent. (Client(mcp) with an in-process server skips the JSON framing but the calls are still separate.)
- asyncio.gather starts all three calls before any of them finishes so the total time is close to one call instead of three.
- The SDK matches each response to its request by id and gather returns the results in the order the calls were made.

### 7.3 Best coding practices

- Only run requests concurrently when they are genuinely independent since a dependent chain must wait for each result.
- Always match responses to requests by id and never assume a fixed order whether the messages came in a batch or one by one.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs which send each request as its own message and let you run several at once with normal async tools like asyncio.gather.
- General JSON-RPC libraries which still implement array batching for systems outside MCP that support it.

### 8.2 Frameworks

Agent frameworks often run several independent tool calls in parallel when the model asks for multiple actions in one turn. Over MCP these become concurrent tools/call requests not a JSON-RPC batch.

### 8.3 Tools

MCP Inspector shows each request and response separately which helps you confirm that concurrent calls are matched to the right results.

### 8.4 When to use each

Use concurrent requests when you have several independent calls to make. Use JSON-RPC batching only with a server that explicitly speaks the 2025-03-26 revision or with non-MCP JSON-RPC systems that support it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Batching and concurrent requests both reduce the waiting caused by network round trips for independent calls.
- They can meaningfully improve latency especially over high-latency connections such as a remote server across regions.

### 9.2 Drawbacks

- A JSON-RPC batch is rejected by MCP servers on 2025-06-18 or later so it breaks compatibility.
- Neither batching nor concurrency helps a sequential chain where each call needs the previous result.

### 9.3 Trade-offs

MCP dropped batching because it added complexity for SDK authors and transports while concurrent requests over one session already gave most of the speed benefit.

### 9.4 Common mistakes

- Sending a JSON array of requests to a server that negotiated 2025-06-18 or later.
- Assuming responses arrive in the same order as the requests instead of matching by id.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice on current MCP versions is to send independent requests concurrently and never to rely on JSON-RPC batches.

### 10.2 Optimization techniques

Fire off discovery or bulk read calls such as tools/list resources/list and prompts/list together when a session starts instead of awaiting each one in turn.

### 10.3 Performance recommendations

Measure the real gain in your deployment since the benefit of concurrency depends on network latency and on how many requests the server handles in parallel.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic created MCP in November 2024 and maintains the specification. Its changelog for the 2025-06-18 revision lists the removal of JSON-RPC batching support which is why current hosts like Claude Desktop send every request separately.

### 11.2 OpenAI

The OpenAI Agents SDK connects agents to MCP servers through standard client sessions. When a model asks for several tools in one turn each one becomes its own tools/call request.

### 11.3 Google

Google co-maintains the official Go SDK for MCP. Go programs get the batching benefit naturally by issuing calls from several goroutines over one session.

### 11.4 Microsoft

Microsoft co-maintains the official C# SDK and GitHub Copilot in VS Code can use MCP servers in agent mode. In C# the same pattern uses several async calls awaited together.

### 11.5 Amazon

AWS Labs publishes open source MCP servers for AWS services on GitHub. A client that needs many independent reads from such a server sends them concurrently rather than as one batch.

### 11.6 Block

Block built its open source agent Goose around MCP extensions. Goose talks to many extension servers and keeps each request a separate message matched by id.

### 11.7 Production architecture

A typical production system sends independent requests concurrently and only batches when it talks plain JSON-RPC to a non-MCP service that supports arrays.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a client that calls three independent tools concurrently and correctly matches each response back to its request.

### 12.2 Step-by-step implementation

1. Build a server exposing three independent tools that each take some time.
2. Call them one by one and record the total time.
3. Call them concurrently with asyncio.gather and record the total time again.
4. Confirm each result matches its request and compare the two timings.

### 12.3 Production-ready approach

A production-ready approach sends only genuinely independent calls concurrently caps how many run at once and always matches responses by id.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is code written for the 2025-03-26 revision that still sends JSON arrays. After upgrading to a newer protocol version the server rejects those messages.

### 13.2 Debugging techniques

When concurrent results seem mixed up verify that matching uses the id and not the order in which responses arrived.

### 13.3 Monitoring

Track how many requests are in flight at once and the overall latency of each user action to confirm concurrency is actually helping.

### 13.4 Logging

Log each request and its response with the shared id during debugging so correlation issues are easy to spot.

### 13.5 Security

Limit how many concurrent requests one client may send since a flood of parallel calls can overload a server just like a huge batch could.

### 13.6 Cost optimization

Running independent calls concurrently cuts the time users wait which matters most for chatty discovery and read operations.

---

## 14. Summary

### 14.1 Key takeaways

- JSON-RPC batching sends several messages together as one array and the responses come back as one array matched by id.
- MCP supported batching only in the 2025-03-26 revision and removed it in 2025-06-18.
- Current MCP clients send independent requests concurrently which gives most of the same benefit.

### 14.2 Important points to remember

- Never assume responses arrive in request order and always match by id.
- Only independent calls can be batched or run concurrently and dependent chains must stay sequential.
- The next lesson covers streaming sending data incrementally over time.

### 14.3 Quick revision

Batching sends several JSON-RPC messages together as one array with responses matched back by id. MCP added it in 2025-03-26 and removed it in 2025-06-18 so current clients send independent requests concurrently instead. The next lesson covers streaming sending data incrementally over time a different optimization approach.

