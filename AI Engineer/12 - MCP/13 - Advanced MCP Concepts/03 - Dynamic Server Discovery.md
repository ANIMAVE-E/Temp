# Dynamic Server Discovery in MCP

*AI Engineer › MCP › Advanced MCP Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/dynamic-server-discovery

The previous lesson covered server chaining passing results from one server to another. This lesson covers dynamic server discovery the practice of finding available servers automatically at runtime instead of hardcoding a fixed list.

![A client querying a registry that returns the list of currently available servers](../images/dynamic-server-discovery/1785831653271-90912179.png)

*This is exactly what dynamic server discovery does: it lets a client find the right servers to use at runtime instead of relying on a fixed hardcoded list.*

---

## 1. Introduction

### 1.1 What is it?

Dynamic server discovery means a client or host finds out which MCP servers exist and where to reach them while it is running. It does not read a fixed list typed into a config file. MCP has two layers of discovery. The first layer is finding the servers themselves and that is what this lesson covers. The second layer is finding what a connected server offers through tools/list and resources/list and prompts/list which you met in the Tool Discovery lesson.

### 1.2 Why does it exist?

Most MCP hosts start with a static config such as an mcpServers block in a JSON file. That works on one laptop with three servers. It breaks inside a company where fifty internal servers are deployed and scaled and renamed and retired by different teams every week. Every client that copied an old address stops working. Dynamic discovery moves the list of servers out of every client and into one place that is kept current.

### 1.3 Why should you learn it?

The previous lessons on multi-server orchestration and server chaining assumed the client already knew which servers to call. At production scale that assumption only holds if something keeps the list correct. Discovery is that something. It is also how public MCP servers are now published and found through the official MCP Registry so you will meet it as soon as you ship a server for others to use.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A phone book lets you look up a business's current number instead of memorizing it and it updates automatically as businesses open move or close. A service registry gives servers this same kind of always-current lookup.

### 2.2 Business problem

> 💡 **Business problem**
> 
> If a client hardcodes the address of a server that later moves or is replaced every hardcoded reference breaks dynamic discovery solves this by letting the client always find the current correct servers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-server orchestration and server chaining covered in earlier lessons both assume a client knows which servers to call dynamic discovery is what makes that assumption reliable as servers change over time.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Service registry | A directory of currently available servers with their addresses and metadata |
| Registration | A server or the platform announcing a server instance to the registry when it comes online |
| Health check | A periodic probe confirming a registered server still answers |
| TTL and heartbeat | A registration expires after a time to live unless the server keeps renewing it with heartbeats |
| Capability discovery | After connecting the client calls tools/list and resources/list and prompts/list to learn what the server offers |
| list_changed notification | A message such as notifications/tools/list_changed that a server sends when its tool list changes so the client lists again |
| MCP Registry | The official open catalogue of publicly available MCP servers described by server.json files |

### 3.2 Fundamental principles

A hardcoded list is a snapshot of the past. It is correct on the day someone writes it and slowly drifts away from reality. Discovery replaces the snapshot with a question asked at runtime: which servers are alive right now and which of them can do what I need. Two rules follow from this. The registry must forget servers that stop answering. The client must treat the answer as fresh for a short time only and ask again later.

![A hardcoded list of servers compared with servers discovered dynamically at runtime](../images/dynamic-server-discovery/1785831655396-154321995.png)

*This comparison is exactly why dynamic discovery matters: it removes the fragility of a fixed list and replaces it with something that stays accurate automatically.*

### 3.3 Important components

- The service registry covered in this lesson as the central directory of available servers.
- Registration covered here as how a server announces its own availability.
- Health checks covered here as what keeps the registry accurate over time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A client starts up and queries a service registry.
> - The registry returns the list of currently available servers.
> - The client connects to whichever servers are relevant to its task.
> - The registry stays updated as servers come online or go offline.

### 4.2 Internal processing

At startup the client sends a query to the registry with a filter such as a tag or a capability name. The registry returns matching entries that are still within their TTL. The client caches that answer for a short time. It then opens an MCP session with each chosen server and runs the normal initialize handshake. Finally it calls tools/list so the model sees the real tools of the servers it just found.

![A client querying a service registry at startup the registry returning available servers and the client connecting to relevant ones](../images/dynamic-server-discovery/1785831657021-363847784.png)

*This flow is exactly the standard dynamic discovery pattern letting a client find the right servers without needing to know their addresses in advance.*

### 4.3 Data flow

There are two common ways entries get into the registry. In self registration the server calls the registry on startup and then sends a heartbeat every few seconds. If the heartbeats stop the entry expires on its own. In platform registration something like Kubernetes watches running containers and updates the registry for them so the server code knows nothing about discovery. Both styles remove a dead server without anyone editing a file.

![A new server registering itself when it comes online and a server being removed from the registry when it goes offline](../images/dynamic-server-discovery/1785831658554-215634621.png)

*This is exactly what keeps discovery reliable over time: the registry reflects reality as servers come and go rather than going stale.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client queries a service registry that knows about several currently available servers the client can then connect to.

![A client querying a service registry that tracks several available servers](../images/dynamic-server-discovery/1785831660025-188928527.png)

*This end-to-end view is exactly how dynamic server discovery fits within the broader advanced MCP architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers tool composition examining how to combine simple tools into more complex ones.
- This connects directly to multi-server-orchestration and server-chaining covered earlier since both need a reliable way to find the servers they coordinate.
- It also connects to federated-mcp-systems covered later in this module since discovery becomes essential once servers span multiple independent systems.

### 5.3 Scalability considerations

Lookups are far more frequent than registrations so clients cache results for a few seconds and the registry can serve reads from replicas. Production registries such as Consul and etcd replicate their data with the Raft consensus algorithm so one failed node does not stop discovery. For many clients a watch or streaming API that pushes changes is cheaper than every client polling.

### 5.4 Where it fits in production

Production systems with many MCP servers keep them in a registry and either let each host query it directly or put an MCP gateway in front. The gateway discovers the backend servers and the host only ever knows the address of the gateway.

---

## 6. Examples

### 6.1 Beginner example

A client looks up a server by name in a registry response instead of reading a hardcoded URL. Deprecated entries are skipped so the client never connects to a server its owners have retired.

```python
import json

registry_response = json.loads("""
{
  "servers": [
    {"name": "io.example/tickets", "url": "https://tickets.internal.example/mcp", "status": "active"},
    {"name": "io.example/billing", "url": "https://billing-v2.internal.example/mcp", "status": "active"},
    {"name": "io.example/old-crm", "url": "https://crm.internal.example/mcp", "status": "deprecated"}
  ]
}
""")


def find_server(name):
    for server in registry_response["servers"]:
        if server["name"] == name and server["status"] == "active":
            return server["url"]
    return None


print(find_server("io.example/billing"))
print(find_server("io.example/old-crm"))
```

Output:

```text
https://billing-v2.internal.example/mcp
None
```

### 6.2 Intermediate example

The registry removes a server after it fails three health checks in a row. One success resets the counter so a single slow reply does not evict a healthy server.

```python
FAILURE_LIMIT = 3


class HealthTracker:
    def __init__(self):
        self.failures = {}
        self.live = set()

    def add(self, name):
        self.live.add(name)
        self.failures[name] = 0

    def record_check(self, name, ok):
        if name not in self.live:
            return
        self.failures[name] = 0 if ok else self.failures[name] + 1
        if self.failures[name] >= FAILURE_LIMIT:
            self.live.discard(name)
            print(f"removed {name} after {FAILURE_LIMIT} failed checks")


tracker = HealthTracker()
tracker.add("pdf-tools")
tracker.add("db-tools")

checks = [("pdf-tools", False), ("db-tools", True), ("pdf-tools", False),
          ("pdf-tools", True), ("pdf-tools", False), ("pdf-tools", False),
          ("pdf-tools", False)]
for name, ok in checks:
    tracker.record_check(name, ok)

print("live servers:", sorted(tracker.live))
```

Output:

```text
removed pdf-tools after 3 failed checks
live servers: ['db-tools']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A platform team runs dozens of internal MCP servers for tickets and billing and code search. Each server is registered in an internal registry with tags and an owner. The AI assistant host asks the registry for servers tagged for the current user's department. It connects only to entries that pass health checks and caches the list for thirty seconds. When the billing team ships a new version at a new address the assistant picks it up on its next lookup with no client release.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below uses the MCP Python SDK 2.x. Two real MCPServer objects are registered in a small registry with tags and a TTL. The client discovers servers by tag and then connects with the SDK Client and lists the tools of whatever it found. The in memory connection keeps the example runnable on one machine. With a remote server you would store its URL in the registry instead.

```python
import asyncio
import time

from mcp import Client
from mcp.server.mcpserver import MCPServer

weather = MCPServer("weather")
search = MCPServer("search")


@weather.tool()
def forecast(city: str) -> str:
    """Return a short forecast for a city."""
    return f"{city}: 31 C and humid"


@search.tool()
def web_search(query: str) -> str:
    """Search the web and return the top result title."""
    return f"Top result for '{query}'"


class Registry:
    def __init__(self, ttl_seconds: float):
        self.ttl = ttl_seconds
        self.entries = {}

    def register(self, name, server, tags):
        self.entries[name] = {"server": server, "tags": set(tags), "last_seen": time.monotonic()}

    def heartbeat(self, name):
        if name in self.entries:
            self.entries[name]["last_seen"] = time.monotonic()

    def deregister(self, name):
        self.entries.pop(name, None)

    def discover(self, tag):
        now = time.monotonic()
        return {
            name: entry["server"]
            for name, entry in self.entries.items()
            if tag in entry["tags"] and now - entry["last_seen"] <= self.ttl
        }


async def use_discovered(registry, tag):
    found = registry.discover(tag)
    if not found:
        print(f"No live server for '{tag}'")
        return
    for name, server in found.items():
        async with Client(server) as client:
            tools = await client.list_tools()
            print(f"{name} offers: {[t.name for t in tools.tools]}")


async def main():
    registry = Registry(ttl_seconds=0.5)
    registry.register("weather", weather, tags=["weather"])
    registry.register("search", search, tags=["search", "web"])

    await use_discovered(registry, "weather")
    await use_discovered(registry, "web")

    await asyncio.sleep(0.6)
    registry.heartbeat("search")
    await use_discovered(registry, "weather")
    await use_discovered(registry, "web")


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
weather offers: ['forecast']
search offers: ['web_search']
No live server for 'weather'
search offers: ['web_search']
```

### 7.2 Code explanation

- Registry stores each server with tags and the time it was last seen.
- discover returns only entries that match the tag and whose last heartbeat is within the TTL so a silent server disappears on its own.
- use_discovered opens an MCP session with Client(server) and calls list_tools which is the second layer of discovery.
- After the sleep only search sends a heartbeat. The weather entry expires so the third lookup finds nothing for weather.
- In production the registry entry would hold a URL and the client would connect over Streamable HTTP instead of in memory.

### 7.3 Best coding practices

- Always filter discovery results to healthy entries and not just registered ones.
- Give every registration a TTL so crashed servers expire without manual cleanup.
- Cache lookups briefly and refresh on connection errors.
- Use an established registry such as Consul or Kubernetes DNS in production rather than a homemade in memory one.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- HashiCorp Consul and etcd and Apache ZooKeeper are widely used registries with health checks or leases and watch APIs.
- Netflix Eureka is an open source registry built around client heartbeats and client side caching.
- The official MCP Registry and its REST API list public MCP servers with their packages and remote URLs.
- Plain DNS including SRV records is a simple option for smaller and stable deployments.

### 8.2 Frameworks

Kubernetes gives every Service a stable DNS name and updates the endpoints behind it as pods start and stop so an MCP server deployed there is discoverable without extra code. Service meshes such as Istio and cloud services such as AWS Cloud Map add health aware routing on top.

### 8.3 Tools

The Consul UI and kubectl get endpoints show which instances are registered and healthy. MCP Inspector is useful after discovery to connect to a found server and confirm its tools look as expected.

### 8.4 When to use each

Use a hand written config for a personal setup with a few local servers. Use DNS or Kubernetes Services for small and stable deployments. Use a dedicated registry with health checks and metadata once many teams publish servers that change often. Use the MCP Registry when you want people outside your organisation to find your public server.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dynamic discovery keeps a client working correctly even as servers are added removed or moved.
- Health checking prevents a client from being routed to a server that is no longer functioning.

### 9.2 Drawbacks

- A service registry becomes a critical dependency and its own downtime can block discovery entirely.
- Setting up and operating a registry adds real infrastructure complexity.

### 9.3 Trade-offs

Dynamic server discovery trades some added infrastructure complexity for a system that stays correct as servers change over time.

### 9.4 Common mistakes

- Hardcoding a server address as a shortcut reintroducing exactly the fragility discovery is meant to solve.
- Not filtering discovery results by health letting a client be routed to a dead server.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses a dedicated service registry with active health checking for any system with more than a handful of servers.

### 10.2 Optimization techniques

Cache discovery results briefly on the client side avoiding a registry lookup on every single request.

### 10.3 Performance recommendations

Keep health checks lightweight and frequent enough to catch failures quickly without overloading the registry.

---

## 11. Real Company Usage

### 11.1 Google

The Borg paper published by Google in 2015 describes the Borg Name Service which records the host and port of every running task in Chubby so clients can find tasks as they move between machines. Kubernetes carried this idea forward with Service names resolved through DNS.

### 11.2 The official MCP Registry

The MCP project launched the official MCP Registry in preview in September 2025. Server authors publish a server.json file that describes their npm or PyPI or Docker package or their remote URL. Names are namespaced and verified through GitHub or DNS. Other catalogues and clients read it through a REST API.

### 11.3 GitHub

GitHub launched its GitHub MCP Registry in 2025 as a catalogue where developers browse MCP servers and install them into hosts such as VS Code.

### 11.4 Netflix

Netflix built and open sourced Eureka for its microservices. Instances register and send heartbeats and clients cache the registry locally so lookups keep working briefly even if the registry is unavailable.

### 11.5 Amazon

AWS Cloud Map lets services register instances with custom attributes and lets clients discover them through an API call or DNS with optional health checks.

### 11.6 Microsoft

Microsoft documents Azure API Center as a place where organisations can keep a private inventory of their remote MCP servers so developers discover approved servers instead of random ones.

### 11.7 Production architecture

A typical production system with many MCP servers relies on a service registry with health checking so clients always discover a healthy current server list.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small service registry supporting registration health status and filtered discovery.

### 12.2 Step-by-step implementation

1. Implement register and deregister and heartbeat with a TTL on every entry.
2. Add tags to entries and a discover function that filters by tag and TTL.
3. Register two MCPServer objects and connect to discovered ones with the SDK Client.
4. Stop the heartbeat for one server and confirm it disappears from discovery without manual cleanup.

### 12.3 Production-ready approach

A production-ready approach uses an established service registry with automated health checking not a homemade in-memory store.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is caching discovery results too aggressively causing a client to keep using a server long after it has gone offline.

### 13.2 Debugging techniques

When investigating a client connecting to a dead server check whether health checks are actually removing unhealthy servers from the registry promptly.

### 13.3 Monitoring

Track registration and deregistration events over time since unusual patterns can reveal instability in the underlying servers.

### 13.4 Logging

Log every registration deregistration and health status change for later review.

### 13.5 Security

Require a server to authenticate before it can register so nobody can inject a fake entry. Treat the tool names and descriptions of a newly discovered server as untrusted input because a malicious description can try to steer the model. Keep an allow list of publishers for anything found in a public registry.

### 13.6 Cost optimization

Caching discovery results briefly on the client side reduces registry load without sacrificing much accuracy.

---

## 14. Summary

### 14.1 Key takeaways

- Dynamic server discovery finds available servers at runtime instead of relying on a hardcoded list.
- A registry with TTLs and health checks keeps the discovered list accurate over time.
- After finding a server the client still uses tools/list to discover what it offers.
- The official MCP Registry is how public MCP servers are published and found.

### 14.2 Important points to remember

- Always filter discovery results to currently healthy servers.
- Require authentication for server registration to prevent unauthorized entries.
- The next lesson covers tool composition combining simple tools into complex ones.

### 14.3 Quick revision

Dynamic server discovery uses a service registry with health checking to let clients find available servers automatically at runtime. The next lesson covers tool composition combining simple tools into complex ones.

