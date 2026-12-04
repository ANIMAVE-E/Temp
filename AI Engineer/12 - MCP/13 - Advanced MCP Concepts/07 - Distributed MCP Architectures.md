# Distributed MCP Architectures

*AI Engineer › MCP › Advanced MCP Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/distributed-mcp-architectures

The previous lesson covered federated MCP systems connecting servers across organizations. This lesson covers distributed MCP architectures the practice of spreading a single logical server across many physical machines for scale and reliability.

![A client talking to a load balancer that distributes requests across three separate server instances](../images/distributed-mcp-architectures/1785832016471-919474626.png)

*This is exactly what a distributed MCP architecture does: it spreads a server's workload across many machines so no single machine has to handle everything alone.*

---

## 1. Introduction

### 1.1 What is it?

A distributed MCP architecture runs one logical MCP server as many identical instances on several machines. Clients see one URL. A load balancer in front sends each request to a healthy instance. Any state that must survive between requests lives in a shared store such as Redis or a database and not in the memory of one instance.

### 1.2 Why does it exist?

One machine has limited CPU and memory and network capacity and it is a single point of failure. A remote MCP server used by thousands of agents can receive bursts of tool calls that one process cannot handle. Deploys and crashes would also take the whole service down if there were only one copy.

### 1.3 Why should you learn it?

Only remote servers using the Streamable HTTP transport can be distributed this way. A stdio server is a child process of one host and cannot sit behind a load balancer. So once you publish a remote server you need to understand how MCP sessions and streams behave when requests land on different instances.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A busy restaurant with only one cook can only serve so many customers and if that cook gets sick the restaurant closes entirely. Adding more cooks each able to make any dish is exactly what a distributed architecture does for a server.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A single MCP server instance can only handle so many concurrent requests and if that one machine fails the entire service goes down a distributed architecture solves this by spreading load across many machines.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-server orchestration covered earlier coordinates different specialized servers a distributed architecture instead runs many identical copies of the same server for scale a different but related problem.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Load balancer | A component that distributes incoming requests across server instances and skips unhealthy ones |
| Server instance | One running copy of the server among several identical copies |
| Shared state store | A store such as Redis or a database that every instance reads and writes |
| Mcp-Session-Id | The header a stateful Streamable HTTP server returns so later requests can be tied to the same session |
| Sticky routing | Sending every request with the same session id to the same instance |
| Stateless mode | Running the server so each request is handled on its own without a server side session |
| Resumability | Replaying missed stream events after a reconnect using the Last-Event-ID header and an event store |

### 3.2 Fundamental principles

Distribution only works if instances are truly interchangeable. That means two design rules. Keep instances stateless so any instance can answer any request. Where MCP needs a session or an open stream either route that session to one instance or keep the session data in the shared store. Break either rule and users see random failures that depend on which machine they hit.

![A single server on one machine compared with servers spread across many machines](../images/distributed-mcp-architectures/1785832018470-834881480.png)

*This comparison is exactly why distribution matters: it removes both the capacity ceiling and the single point of failure that one machine represents.*

### 3.3 Important components

- The load balancer covered in this lesson as what spreads requests across instances.
- Server instances covered here as the identical interchangeable copies handling requests.
- The shared state store covered here as what keeps all instances working from consistent data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A request arrives at the load balancer.
> - The load balancer picks one of several available server instances.
> - That instance handles the request using shared state where needed.
> - Any instance can handle any request since they are all identical.

### 4.2 Internal processing

A tools/call request arrives over HTTPS at the load balancer. In stateless mode the balancer picks any healthy instance by round robin or least connections. In stateful mode it reads the Mcp-Session-Id header and sends the request to the instance that owns that session. The instance runs the tool and reads or writes shared data in the store and returns the response.

![A request arriving at a load balancer that picks an instance to handle it and any instance being interchangeable](../images/distributed-mcp-architectures/1785832020090-327159694.png)

*This flow is exactly the standard distributed architecture pattern spreading requests evenly across identical interchangeable server instances.*

### 4.3 Data flow

Health checks run every few seconds. When an instance fails them the balancer stops sending new requests to it and the remaining instances take the load. Stateless requests simply go elsewhere. Sessions that lived only in the dead instance's memory are lost so the client has to start a new session unless the session data was in the shared store.

![One instance crashing the load balancer routing around it and remaining instances continuing to serve traffic](../images/distributed-mcp-architectures/1785832021642-109309151.png)

*This is exactly what makes distribution reliable: the failure of one machine does not take down the entire service.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Clients connect through a load balancer to three separate machines each running a server instance and sharing a common state store.

![Clients connected through a load balancer to three machines sharing a common state store](../images/distributed-mcp-architectures/1785832023223-601673105.png)

*This end-to-end view is exactly how a distributed MCP architecture fits within the broader advanced MCP architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers agent to agent communication which lets agents talk to each other directly.
- This connects to dynamic server discovery from earlier in this module since clients and balancers need to find healthy instances.
- It also connects to context sharing since shared state has to stay consistent when requests from one conversation land on different instances.
- The Production MCP module later goes deeper into horizontal scaling and high availability with Docker and Kubernetes.

### 5.3 Scalability considerations

Adding instances adds capacity only until the shared store becomes the bottleneck. Keep reads cheap with caching and keep writes small. Long running tool calls hold connections open so scale on concurrent requests rather than CPU alone. Streams for server sent events also need an idle timeout so dead clients do not pin instances.

### 5.4 Where it fits in production

Production MCP servers handling meaningful traffic run multiple instances behind a load balancer as a baseline reliability practice.

---

## 6. Examples

### 6.1 Beginner example

A round robin balancer sends requests to two instances in turn.

```python
import itertools

instances = ["inst-1", "inst-2"]
round_robin = itertools.cycle(instances)

for request_id in range(1, 5):
    print(f"request {request_id} -> {next(round_robin)}")
```

Output:

```text
request 1 -> inst-1
request 2 -> inst-2
request 3 -> inst-1
request 4 -> inst-2
```

### 6.2 Intermediate example

Sticky routing hashes the session id to pick an instance. When an instance is removed only some sessions move. In this run only the session on the removed instance moved. Plain modulo hashing can move other sessions too when the number of instances changes which is why real balancers use consistent hashing.

```python
import hashlib

INSTANCES = ["inst-1", "inst-2", "inst-3"]


def sticky_pick(session_id, healthy):
    ring = [i for i in INSTANCES if i in healthy]
    digest = int(hashlib.sha256(session_id.encode()).hexdigest(), 16)
    return ring[digest % len(ring)]


healthy = set(INSTANCES)
sessions = ["sess-a", "sess-b", "sess-c", "sess-d"]
before = {s: sticky_pick(s, healthy) for s in sessions}
print("before:", before)

healthy.discard(before["sess-a"])
after = {s: sticky_pick(s, healthy) for s in sessions}
print("after :", after)
moved = [s for s in sessions if before[s] != after[s]]
print("sessions that moved:", moved)
```

Output:

```text
before: {'sess-a': 'inst-1', 'sess-b': 'inst-2', 'sess-c': 'inst-2', 'sess-d': 'inst-3'}
after : {'sess-a': 'inst-3', 'sess-b': 'inst-2', 'sess-c': 'inst-2', 'sess-d': 'inst-3'}
sessions that moved: ['sess-a']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production remote MCP server runs a dozen replicas on Kubernetes behind a managed load balancer. Each replica serves Streamable HTTP in stateless mode with JSON responses so any replica can answer any request. Carts and job status live in Redis. When several replicas fail at once the balancer routes around them and the autoscaler starts new ones. The entry point of each replica looks like the code below.

```python
import uvicorn

from mcp.server.mcpserver import MCPServer

app = MCPServer("cart")


@app.tool()
def ping() -> str:
    """Health probe tool."""
    return "pong"


asgi_app = app.streamable_http_app(stateless_http=True, json_response=True)

if __name__ == "__main__":
    uvicorn.run(asgi_app, host="0.0.0.0", port=8000)
```

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below uses the MCP Python SDK 2.x. It starts three instances of the same MCPServer behind a small load balancer. Each instance has a tool that keeps the cart in its own memory and a tool that keeps it in a shared store. The run shows why local state breaks under load balancing and how the balancer skips an instance that fails its health check.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

SHARED_STORE = {}


def make_instance(name: str) -> MCPServer:
    server = MCPServer("cart")
    local_store = {}

    @server.tool()
    def add_item_local(user: str, item: str) -> str:
        """Add an item to a cart kept in this instance's memory."""
        local_store.setdefault(user, []).append(item)
        return f"{name}: cart={local_store[user]}"

    @server.tool()
    def add_item_shared(user: str, item: str) -> str:
        """Add an item to a cart kept in the shared store."""
        SHARED_STORE.setdefault(user, []).append(item)
        return f"{name}: cart={SHARED_STORE[user]}"

    return server


class LoadBalancer:
    def __init__(self, names):
        self.instances = {n: make_instance(n) for n in names}
        self.healthy = set(names)
        self.order = list(names)
        self.next_index = 0

    def pick(self):
        for _ in range(len(self.order)):
            name = self.order[self.next_index % len(self.order)]
            self.next_index += 1
            if name in self.healthy:
                return name
        raise RuntimeError("no healthy instance")

    async def call(self, tool, args):
        name = self.pick()
        async with Client(self.instances[name]) as client:
            result = await client.call_tool(tool, args)
        return result.content[0].text


async def main():
    lb = LoadBalancer(["inst-1", "inst-2", "inst-3"])

    print("state in instance memory:")
    for item in ["rice", "dal", "ghee"]:
        print(" ", await lb.call("add_item_local", {"user": "riya", "item": item}))

    print("state in shared store:")
    for item in ["rice", "dal"]:
        print(" ", await lb.call("add_item_shared", {"user": "riya", "item": item}))

    lb.healthy.discard("inst-3")
    print("inst-3 removed by health check:")
    for item in ["ghee", "atta"]:
        print(" ", await lb.call("add_item_shared", {"user": "riya", "item": item}))


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
state in instance memory:
  inst-1: cart=['rice']
  inst-2: cart=['dal']
  inst-3: cart=['ghee']
state in shared store:
  inst-1: cart=['rice']
  inst-2: cart=['rice', 'dal']
inst-3 removed by health check:
  inst-1: cart=['rice', 'dal', 'ghee']
  inst-2: cart=['rice', 'dal', 'ghee', 'atta']
```

### 7.2 Code explanation

- make_instance builds an identical MCPServer for each instance. local_store belongs to one instance while SHARED_STORE stands in for Redis.
- With add_item_local the user's three items end up in three different carts because each request reached a different instance.
- With add_item_shared every instance sees the same cart so the result is correct whichever instance answers.
- pick reads the live healthy set on every request. The original version of this example built its round robin cycle once so it would keep sending traffic to an instance that failed later.
- In production each instance would be a separate process serving Streamable HTTP and the balancer would be a real proxy.

### 7.3 Best coding practices

- Read health on every routing decision and never from a list built once at startup.
- Prefer stateless Streamable HTTP. Use sticky routing on Mcp-Session-Id only when you need server side sessions.
- Keep carts and jobs and tokens in a shared store with TTLs and never only in instance memory.
- Retry a failed call on another instance only when the tool is safe to repeat such as a read.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NGINX and HAProxy and Envoy as load balancers that support health checks and header based or hash based routing.
- Kubernetes for running and scaling replicas with readiness probes.
- Redis or Valkey as the shared store for session data and job state.
- uvicorn or another ASGI server to run the SDK's streamable_http_app in each instance.

### 8.2 Frameworks

Managed platforms such as AWS Elastic Load Balancing with Auto Scaling and Google Cloud Run and Azure Container Apps add health checks and autoscaling without running your own proxy.

### 8.3 Tools

OpenTelemetry traces with the instance name as an attribute show which replica handled each tool call. Prometheus and Grafana dashboards show load and latency per instance.

### 8.4 When to use each

Use a managed load balancer with two or three stateless instances for most servers. Add sticky routing only if you must keep server side sessions. Move to Kubernetes when you run many servers and need rolling deploys and autoscaling across them.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Distribution increases total capacity beyond what one machine could handle.
- It removes the single point of failure that one machine represents.

### 9.2 Drawbacks

- Distributed systems add real complexity in managing shared state consistently.
- Debugging an issue across many instances is harder than debugging a single server.

### 9.3 Trade-offs

Distribution trades simplicity for capacity and reliability. Stateless mode is the easiest to scale but gives up server side sessions. Sticky sessions keep sessions but make load uneven and lose sessions when an instance dies. A shared session store avoids both problems at the cost of an extra network hop per request.

### 9.4 Common mistakes

- Storing important state only on one instance breaking the assumption that any instance can handle any request.
- Not removing an unhealthy instance from the load balancer promptly sending traffic to a broken machine.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice runs multiple instances behind a load balancer for any service handling meaningful production traffic.

### 10.2 Optimization techniques

Design servers to be stateless keeping shared state in a separate store so instances remain fully interchangeable.

### 10.3 Performance recommendations

Monitor per-instance load and scale the number of instances up or down based on real traffic patterns.

---

## 11. Real Company Usage

### 11.1 Google

Google's Site Reliability Engineering book has chapters on load balancing at the frontend and in the datacenter. It explains weighted round robin and why backends should be interchangeable tasks.

### 11.2 Cloudflare

Cloudflare's Agents SDK hosts remote MCP servers on Workers and keeps the state of each MCP session in a Durable Object so any edge location can route a request to the right session.

### 11.3 The MCP specification

The Streamable HTTP transport in the MCP specification defines the Mcp-Session-Id header for stateful sessions and allows resuming a broken stream with the Last-Event-ID header. These two features decide how an MCP server behaves behind a load balancer.

### 11.4 Netflix

Netflix open sourced Chaos Monkey which randomly terminates instances in production to prove that services survive the loss of any single machine.

### 11.5 Amazon

AWS Elastic Load Balancing runs health checks against each target and stops routing to failed ones. Application Load Balancers also support sticky sessions with cookies.

### 11.6 Microsoft

Azure Container Apps scales the number of replicas with rules such as concurrent HTTP requests which suits MCP servers whose tool calls vary widely in duration.

### 11.7 Production architecture

A typical production system runs multiple stateless server instances behind a load balancer backed by a shared consistent state store.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small round-robin load balancer that skips unhealthy instances.

### 12.2 Step-by-step implementation

1. Define a set of simulated instances some healthy and some not.
2. Implement a function filtering to only healthy instances.
3. Implement a round-robin picker cycling through the healthy set.
4. Test that requests are never routed to an unhealthy instance.

### 12.3 Production-ready approach

A production-ready approach uses a managed load balancer with automatic health checking and auto-scaling backed by stateless server instances.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is keeping important state in instance memory. It works in local testing with one instance and fails randomly in production when a later request reaches a different instance. Another is a stateful MCP server behind a balancer with no sticky routing so requests with a valid Mcp-Session-Id hit an instance that has never seen that session.

### 13.2 Debugging techniques

When investigating inconsistent behavior across requests check whether state is actually shared correctly across all instances.

### 13.3 Monitoring

Track per-instance load latency and health status to catch an overloaded or failing instance quickly.

### 13.4 Logging

Log which instance handled each request making it easier to trace an issue back to a specific machine.

### 13.5 Security

Ensure every instance enforces the same authentication and authorization rules consistently not just some of them.

### 13.6 Cost optimization

Auto-scale the number of instances based on actual traffic avoiding paying for idle capacity during low-traffic periods.

---

## 14. Summary

### 14.1 Key takeaways

- Distributed MCP architectures spread a server across many machines for capacity and reliability.
- A load balancer routes requests across healthy interchangeable instances.
- Stateless server design and shared state stores keep instances truly interchangeable.

### 14.2 Important points to remember

- Never rely on state stored only on one instance.
- Remove unhealthy instances from rotation promptly.
- The next lesson covers agent to agent communication letting agents talk directly to each other.

### 14.3 Quick revision

Distributed MCP architectures spread a server across many machines behind a load balancer using stateless design and shared state for reliability and scale. The next lesson covers agent to agent communication letting agents talk directly to each other.

