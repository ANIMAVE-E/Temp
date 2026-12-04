# How to Scale MCP Servers

*AI Engineer › MCP › System Design & Interview Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/how-to-scale-mcp-servers

The previous lesson traced how context flows through an MCP system end to end. Once that context and the servers producing it are handling real traffic the next question interviewers ask is how you scale those servers when one instance is no longer enough.

![Many clients hitting a load balancer that spreads requests across several MCP server instances sharing one session store](../images/how-to-scale-mcp-servers/1785840447972-619199464.png)

*Scaling an MCP server is fundamentally the same problem as scaling any stateful service with a few MCP-specific wrinkles.*

---

## 1. Introduction

### 1.1 What is it?

Scaling an MCP server means running more than one instance of it so it can handle more concurrent clients and requests than a single process could manage. This only applies to remote servers that run over Streamable HTTP. A local stdio server is a subprocess started by each user's host so it never needs a load balancer.

### 1.2 Why does it exist?

It exists because a single MCP server process has a hard ceiling on CPU memory and connection count. Once real usage grows past that ceiling requests queue up or fail unless more capacity is added.

### 1.3 Why should you learn it?

This is a classic system design interview question. It pulls together the Horizontal Scaling and Kubernetes Deployment topics from the Production MCP module and Distributed MCP Architectures from Advanced MCP Concepts into one scaling story with a few MCP specific details that interviewers like to probe.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A single MCP server falls over during a product launch**
> 
> A company ran one MCP server instance for its internal assistant. During a product launch usage spiked the single instance ran out of memory holding too many concurrent sessions and every assistant in the company stopped responding at once.

### 2.2 Business problem

> 💡 **A single point of capacity is a single point of failure**
> 
> Running one server instance means every user shares the same CPU memory and connection limit. Growth in usage directly threatens reliability unless the server can scale out ahead of demand.

### 2.3 Why this concept is needed

> 💡 **Scaling has to be designed not bolted on after an outage**
> 
> Deciding how sessions are shared across instances how load is balanced and when to add or remove capacity are all design decisions that are much cheaper to make before an outage than during one.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Horizontal scaling | Adding more server instances instead of making one instance bigger |
| Vertical scaling | Giving one server instance more CPU or memory |
| Load balancer | The component that spreads incoming requests across instances |
| Sticky session | Routing a client repeatedly to the same instance it started with |
| Shared session store | An external store holding session state so any instance can serve any client |
| Autoscaling | Automatically adding or removing instances based on current load |
| Mcp-Session-Id | The HTTP header a stateful Streamable HTTP server uses to identify a client session on every request |
| Stateless HTTP mode | Running the server without MCP sessions so every request stands alone and any instance can answer it |
| Resumability | Letting a client reconnect and replay missed streamed messages using event IDs stored in an event store |

### 3.2 Fundamental principles

The core principle is statelessness. If a server instance holds no session state itself any instance can handle any request and horizontal scaling becomes straightforward. For MCP there are two kinds of state to think about. Protocol session state is the MCP session tied to the Mcp-Session-Id header and any open streams. Application state is your own data such as a user's cart or usage count. Run the server in stateless HTTP mode where you can so there is no protocol session to share, and keep application state in a shared store keyed by the user from the access token.

### 3.3 Important components

- Load balancer distributing requests across instances. It needs long idle timeouts if the server streams responses
- Server fleet the set of running MCP server instances
- Shared store such as Redis or a database for application state and for event stores when streams must be resumable
- Autoscaler adjusting fleet size based on load
- Health checks removing unhealthy instances from rotation

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Scaling an MCP server step by step**
> 
> - Measure current load: requests per second, CPU, memory, open connections and tool latency
> - Identify the bottleneck. It is often the slow backend a tool calls rather than the MCP server itself
> - Switch to stateless HTTP mode or plan sticky routing on the Mcp-Session-Id header if you need sessions
> - Move application state out of the process into a shared store
> - Add a load balancer in front of multiple server instances with timeouts that allow streamed responses
> - Add health checks so unhealthy instances are removed from rotation
> - Add autoscaling rules based on the measured bottleneck metric
> - Test failover by killing an instance and confirming clients recover cleanly

### 4.2 Internal processing

Internally each instance still processes requests exactly as a single server would following the same JSON-RPC flow from the MCP Communication Protocol module. What changes is that any request might land on any instance. In stateful mode the client sends its Mcp-Session-Id on every request, so either the load balancer routes that ID to the same instance or the session must be rebuilt elsewhere. In stateless mode there is no session to find, so the instance just answers and any data it needs comes from the shared store.

### 4.3 Data flow

![A single server instance under growing traffic hitting a CPU or memory ceiling causing requests to queue or fail](../images/how-to-scale-mcp-servers/1785840449858-317246259.png)

*This is the exact failure mode horizontal scaling is designed to prevent.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

![Growing traffic met with more server instances and a load balancer spreading requests keeping requests fast](../images/how-to-scale-mcp-servers/1785840451539-239871377.png)

### 5.2 Component interaction

The load balancer decides which instance handles each request but should not need to know anything about session content. With stateful servers it may route by the Mcp-Session-Id header to keep a client on one instance. All application data lives in the shared store that every instance reads from and writes to the same way.

### 5.3 Scalability considerations

![Three server instances all reading and writing session state to one Redis session store letting any instance resume any session](../images/how-to-scale-mcp-servers/1785840453271-176235349.png)

*A shared session store is what turns a fleet of servers into one logical service instead of several isolated ones.*

### 5.4 Where it fits in production

![A monitoring loop that adds a server instance when load crosses a threshold and removes an idle one when load drops](../images/how-to-scale-mcp-servers/1785840455019-403573688.png)

*Autoscaling closes the loop so capacity tracks real demand instead of being fixed ahead of time.*

---

## 6. Examples

### 6.1 Beginner example

Running two identical MCP server instances behind a basic round robin load balancer with no shared store is enough to show the idea. It breaks for stateful servers since a request carrying a session ID created on instance A can land on instance B, which does not know that session.

### 6.2 Intermediate example

Switching the server to stateless HTTP mode and moving per user data into Redis lets any instance serve any request. If the server must stream long results, an event store in Redis lets a client reconnect to a different instance and replay the messages it missed.

### 6.3 Real-world production example

> 💡 **A globally distributed MCP server fleet**
> 
> A production setup might run server instances in two regions each behind its own load balancer with a replicated session store so a client can be served from whichever region is closest echoing the Federated MCP Systems and Distributed MCP Architectures ideas from Advanced MCP Concepts.

---

## 7. Code Implementation

### 7.1 Complete implementation

The example below uses the MCP Python SDK 2.x. Two MCPServer instances named pod-a and pod-b stand in for two pods behind a load balancer. Neither keeps data in memory. Both write to one shared SQLite file with a single atomic upsert so parallel calls never lose an update. In production the shared store would be Redis or Postgres and the user ID would come from the access token, not from a tool argument. The demo passes it as an argument only so the file runs without an auth server.

```python
import asyncio
import os
import sqlite3
import tempfile

from mcp import Client
from mcp.server.mcpserver import MCPServer

DB = os.path.join(tempfile.mkdtemp(), "shared.db")
with sqlite3.connect(DB) as conn:
    conn.execute("CREATE TABLE usage (user_id TEXT PRIMARY KEY, calls INTEGER NOT NULL)")


def record_call(user_id: str) -> int:
    with sqlite3.connect(DB, timeout=10) as conn:
        row = conn.execute(
            "INSERT INTO usage VALUES (?, 1) "
            "ON CONFLICT(user_id) DO UPDATE SET calls = calls + 1 RETURNING calls",
            (user_id,),
        ).fetchone()
    return row[0]


def current_calls(user_id: str) -> int:
    with sqlite3.connect(DB) as conn:
        return conn.execute("SELECT calls FROM usage WHERE user_id = ?", (user_id,)).fetchone()[0]


def build_instance(name: str) -> MCPServer:
    server = MCPServer(name)

    @server.tool()
    def track(user_id: str) -> str:
        """Record one call for a user and return the running total."""
        return f"{name} served call {record_call(user_id)}"

    return server


async def main():
    async with Client(build_instance("pod-a")) as a, Client(build_instance("pod-b")) as b:
        for client in [a, b, a]:
            result = await client.call_tool("track", {"user_id": "u-17"})
            print(result.content[0].text)

        calls = [(a if i % 2 else b).call_tool("track", {"user_id": "u-99"}) for i in range(20)]
        await asyncio.gather(*calls)
        print("20 parallel calls across 2 pods, stored total:", current_calls("u-99"))


asyncio.run(main())

```

Running the file prints this output.

```text
pod-a served call 1
pod-b served call 2
pod-a served call 3
20 parallel calls across 2 pods, stored total: 20
```

To run each pod for real you start the same server over Streamable HTTP in stateless mode. This one line is what lets a load balancer send any request to any pod.

```python
server.run(transport="streamable-http", host="0.0.0.0", port=8000, stateless_http=True, json_response=True)
```

### 7.2 Code explanation

record_call does the read and the write in one SQL statement with ON CONFLICT DO UPDATE and RETURNING, so two pods updating the same user at the same moment cannot overwrite each other. The original version of this example did a separate get and set in Redis, which loses updates under parallel load. The first three calls alternate between pods and the count keeps rising, which shows no pod holds its own copy. Then 20 calls run in parallel across both pods and the stored total is exactly 20. With Redis the same idea is an INCR command or a Lua script. stateless_http=True turns off MCP sessions and json_response=True returns plain JSON instead of an event stream, which makes each request short and easy to balance.

### 7.3 Best coding practices

- Never store user or session data in local process memory once scaling out is a possibility
- Make every read modify write in the shared store atomic, for example Redis INCR or a single SQL upsert
- Set expiry on session keys so abandoned sessions do not accumulate forever
- Key application state by the user from the access token, never by an ID the model passes in
- Health check the shared store itself, not just the server instances

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Redis or Memcached client libraries for shared session storage
- MCP Python SDK and TypeScript SDK for the server implementation itself

### 8.2 Frameworks

- Kubernetes with the Horizontal Pod Autoscaler for running and autoscaling a fleet of server instances
- Serverless platforms such as Cloud Run, AWS Lambda and Azure Functions which scale stateless MCP servers automatically

### 8.3 Tools

- Load testing tools like k6 or Locust to find the actual per-instance ceiling
- Monitoring tools like Prometheus and Grafana to watch load and trigger autoscaling

### 8.4 When to use each

Use a simple shared session store and a basic load balancer for a first scaling pass. Bring in Kubernetes and full autoscaling once traffic is variable enough that manually managing instance count becomes a burden.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Horizontal scaling removes the single-instance ceiling on capacity
- A shared session store makes the fleet resilient to any single instance failing
- Autoscaling matches cost to actual demand instead of a fixed over-provisioned size

### 9.2 Drawbacks

- A shared session store becomes a new dependency that must itself be reliable
- Statelessness requires refactoring any server that was originally written to hold state locally
- Autoscaling adds operational complexity and needs careful tuning to avoid thrashing

### 9.3 Trade-offs

- Vertical scaling is simpler but hits a hard ceiling. Horizontal scaling has more moving parts but scales further
- Sticky routing on Mcp-Session-Id keeps stateful features working but spreads load unevenly and loses sessions when a pod dies
- Stateless mode scales most easily but gives up features that need a long lived session, such as server initiated requests on older protocol versions
- Aggressive autoscaling saves cost but risks capacity lag during sudden spikes

### 9.4 Common mistakes

- Scaling out a stateful server with round robin routing so session IDs land on instances that do not know them
- Load balancer idle timeouts shorter than the longest streamed tool response
- Not load testing before assuming a given instance count is enough
- Ignoring the shared store as a potential bottleneck or single point of failure

---

## 10. Best Practices

### 10.1 Industry standards

- Design for statelessness from the very first version of a server not as a later retrofit
- Put health checks in front of every instance before relying on a load balancer
- Load test before a launch not after an outage

### 10.2 Optimization techniques

- Scale based on the actual bottleneck metric not just generic CPU usage
- Cache read-heavy resource data close to each instance to reduce shared store load
- Batch session writes where possible to reduce round trips to the shared store

### 10.3 Performance recommendations

- Keep per-request latency budgets tight and measure them per instance
- Set autoscaling thresholds with enough headroom to react before saturation
- Regularly re-run load tests as usage patterns change

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud documents how to host remote MCP servers on Cloud Run. Cloud Run adds and removes container instances with request load and scales to zero, which suits stateless MCP servers well.

### 11.2 Cloudflare

Cloudflare lets developers run remote MCP servers on Workers. Its Agents SDK keeps per session state in Durable Objects so the stateless Worker code scales out while each session's state lives in one place.

### 11.3 Vercel

Vercel publishes an MCP handler for running MCP servers on its serverless functions. Its docs recommend Redis when streamed responses must survive across function instances, which is the shared store idea from this lesson.

### 11.4 Netflix

Netflix is known for autoscaling its services to match viewing demand and for Chaos Monkey, which kills instances on purpose to prove the fleet survives. The same failover testing applies to an MCP server fleet.

### 11.5 Amazon

Amazon Bedrock AgentCore Runtime can host MCP servers as a managed service. It scales them automatically and keeps each user session isolated in its own environment.

### 11.6 Microsoft

Azure Functions supports building remote MCP servers, so a server can scale out on the Functions platform like any other serverless app.

### 11.7 Production architecture

![Clients reaching a load balancer that spreads traffic across two regions each with its own server fleet sharing a replicated session store](../images/how-to-scale-mcp-servers/1785840456553-780167765.png)

*This kind of multi-region setup is what high-availability MCP deployments look like in practice.*

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take the stateless server pattern from the code example and run two instances of it locally behind a simple load balancer then confirm sessions survive being routed to either instance.

### 12.2 Step-by-step implementation

1. Start a local Redis or Postgres instance for shared state
2. Run two copies of the server over Streamable HTTP in stateless mode on different ports
3. Put a simple round robin proxy such as nginx in front of both
4. Send many parallel requests for the same user and confirm the stored count matches the number of requests
5. Kill one instance mid test and confirm the other keeps serving requests correctly
6. Switch to stateful mode with round robin and watch requests fail when a session ID lands on the wrong instance

### 12.3 Production-ready approach

In production replace the simple proxy with a real load balancer that health-checks instances replace local Redis with a managed replicated instance and add autoscaling rules driven by real load metrics rather than a fixed instance count.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Session data written to one instance's memory instead of the shared store, causing intermittent inconsistencies
- Lost updates from a separate get and set on the shared store under parallel load
- Load balancer health checks that pass even when the shared store is unreachable
- Autoscaling thresholds tuned so loosely that spikes still cause saturation before new instances come up

### 13.2 Debugging techniques

- Reproduce session inconsistency by forcing two consecutive requests to different instances
- Check shared store latency and error rate whenever session-related bugs appear
- Review autoscaling event logs to see whether capacity changes lagged behind load changes

### 13.3 Monitoring

Monitor per-instance load shared store latency and autoscaling events together since a scaling problem often shows up as a symptom in one place and a cause in another.

### 13.4 Logging

Log which instance handled each request alongside the session id that makes it possible to reconstruct exactly how a session moved across the fleet during debugging.

### 13.5 Security

Secure the shared session store itself as carefully as the servers since it now holds session state for every client across every instance making it a high-value target.

### 13.6 Cost optimization

Autoscaling down aggressively during low traffic periods and right-sizing individual instances based on real load test results are the two biggest levers for controlling the cost of a scaled fleet.

---

## 14. Summary

### 14.1 Key takeaways

- Scaling an MCP server means running many instances behind a load balancer with state in a shared store
- Stateless HTTP mode removes the MCP session problem. Stateful servers need sticky routing on Mcp-Session-Id
- Every shared store update must be atomic so parallel requests do not lose data
- Autoscaling and health checks turn a fixed fleet into one that tracks real demand automatically

### 14.2 Important points to remember

- Design for statelessness from the start rather than retrofitting it later
- Load test before launch and monitor the shared store as closely as the servers
- The next lesson Security Challenges in MCP looks at the security risks that come with running a larger more exposed server fleet

### 14.3 Quick revision

- Stateless servers shared session store load balancer autoscaling
- Test failover not just happy-path scaling
- Up next: security challenges in MCP

![A stadium node for this lesson pointing to a circle node for the next lesson](../images/how-to-scale-mcp-servers/1785840458158-645868066.png)

