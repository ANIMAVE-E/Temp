# Load Balancing for MCP Servers

*AI Engineer › Deployment & LLMOps › Inference Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/load-balancing

Running more than one copy of a service only helps if traffic is actually spread across those copies. This lesson covers load balancing which is the practice of spreading incoming requests across several instances so no single one is overwhelmed. It applies to your own API servers and MCP servers and to self-hosted model servers. It also applies when you spread calls across several LLM API deployments or keys.

![Incoming traffic passing through a load balancer that spreads it across two instances](../images/load-balancing/1785839172060-930860449.png)

*This is exactly what load balancing does: it takes incoming traffic and spreads it across available instances rather than letting it pile up on just one.*

---

## 1. Introduction

### 1.1 What is it?

Load balancing is the practice of distributing incoming traffic across multiple server instances. A load balancer sits in front of the instances and decides which one handles each request. It also stops sending traffic to instances that fail health checks.

### 1.2 Why does it exist?

Load balancing exists because adding instances only helps if traffic is actually spread across them rather than piling up on one. It also gives you fault tolerance. When one instance crashes or is being redeployed the load balancer routes around it and users do not notice.

### 1.3 Why should you learn it?

Load balancing is what makes horizontal scaling work in practice. AI workloads make it more interesting than usual because requests vary hugely in cost. One chat request may produce 20 tokens and the next may produce 4,000. Choosing the right algorithm and health checks for that kind of traffic is a common system design interview topic.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A supermarket with several checkout lines has a staff member directing customers to whichever line is shortest rather than letting everyone pile into just one. A load balancer does exactly this for incoming requests and server instances.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team ran three GPU servers for its self-hosted model but its client code always called the first server's address. That server queued requests for ten seconds while the other two sat idle. Putting a load balancer with least connections routing in front of all three spread the work and cut waiting time sharply.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Horizontal scaling adds more instances. Load balancing is what makes use of those added instances by distributing traffic across them and keeping traffic away from instances that are unhealthy.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Load balancer | The component that distributes incoming requests across instances |
| Health check | A periodic request such as GET /health that confirms an instance can receive traffic |
| Balancing algorithm | The rule used to decide which instance receives the next request |
| Round robin | Send each new request to the next instance in turn |
| Least connections | Send each new request to the instance with the fewest requests in progress |
| Sticky sessions | Send all requests from one client to the same instance |

### 3.2 Fundamental principles

Without a load balancer all traffic can hit just one instance. A load balancer spreads traffic across all healthy instances. Layer 4 balancers route TCP connections without reading them. Layer 7 balancers read HTTP requests and can route by path or header. Most AI APIs use layer 7 because it supports HTTP health checks and long streaming responses.

![All traffic hitting one instance compared with a load balancer spreading traffic evenly](../images/load-balancing/1785839173866-787637128.png)

*This comparison is exactly why load balancing matters: it is what turns multiple instances into genuinely shared useful capacity.*

### 3.3 Important components

- The load balancer itself which receives every request and forwards it.
- Health checks which keep traffic away from unhealthy instances.
- The balancing algorithm which chooses the instance for each request.
- A list of backend instances which may change as instances are added or removed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A request arrives at the load balancer.
> - The load balancer checks which instances are currently healthy.
> - It picks a healthy instance according to its balancing algorithm.
> - It forwards the request to that chosen instance.

### 4.2 Internal processing

A request arrives and the load balancer looks at its current list of healthy instances. It picks one with its algorithm and forwards the request. It keeps the connection open while the instance streams the response back. In the background it runs health checks every few seconds. An instance that fails several checks in a row is removed from the pool and added back when it passes again.

![A request arriving the load balancer checking instance health picking a healthy instance and forwarding the request](../images/load-balancing/1785839175408-659316487.png)

*This flow is exactly the standard load balancing pattern ensuring every request reaches an instance that is both available and appropriately chosen.*

### 4.3 Data flow

Different balancing algorithms choose instances differently. Round robin cycles through instances in order and works well when requests cost about the same. Least connections picks whichever instance has the fewest requests in progress. It suits LLM traffic where request time varies a lot. Weighted versions send more traffic to bigger machines. For self-hosted LLMs some routers also send requests with the same prompt prefix to the same server so its KV cache can be reused.

![Round robin cycling through instances compared with least connections picking the least busy instance](../images/load-balancing/1785839177358-158876334.png)

*This is exactly why algorithm choice matters: round robin is simple while least connections adapts better when requests vary significantly in cost.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A load balancer routes traffic to healthy instances while automatically skipping an unhealthy one. The load balancer itself usually runs as a managed cloud service or as two or more copies so it is not a single point of failure.

![A load balancer routing to healthy instances while skipping an unhealthy one](../images/load-balancing/1785839179014-529184583.png)

*This end-to-end view is exactly how load balancing fits within the broader production MCP architecture covered throughout this module.*

### 5.2 Component interaction

- Load balancing builds on horizontal scaling which adds more instances.
- Health checks connect to monitoring because the same signals that remove an instance from the pool should also alert the team.
- Retry policies and circuit breakers work alongside load balancing to handle instances or providers that fail.
- For LLM APIs the same idea spreads calls across several deployments or regions or API keys so one rate limit does not block everything.

### 5.3 Scalability considerations

A load balancer itself must scale and stay highly available since it sits on the path of every request. Set idle timeouts long enough for streaming LLM responses. A 60 second default can cut off a long generation in the middle.

### 5.4 Where it fits in production

Every production service running multiple instances relies on a load balancer to distribute traffic and route around unhealthy instances. This includes MCP servers using HTTP transport and model servers such as vLLM running on several GPUs.

---

## 6. Examples

### 6.1 Beginner example

A simple round robin load balancer alternating requests evenly between two instances.

### 6.2 Intermediate example

A load balancer removing an instance after three failed health checks and adding it back when it recovers. The code in section 7 shows this.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team serves an open source model on several GPU servers behind a load balancer with least connections routing. A long 4,000 token generation keeps one server busy so new requests go to the servers with fewer active streams. Health checks remove a server whose GPU runs out of memory until it restarts.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable load balancer with round robin and least connections that re-reads health on every request. An instance is marked unhealthy after three failed checks in a row.

```python
class Backend:
    def __init__(self, name):
        self.name = name
        self.healthy = True
        self.active = 0
        self.failed_checks = 0

    def record_health_check(self, ok, threshold=3):
        self.failed_checks = 0 if ok else self.failed_checks + 1
        self.healthy = self.failed_checks < threshold


class LoadBalancer:
    def __init__(self, backends):
        self.backends = backends
        self.position = 0

    def healthy(self):
        return [b for b in self.backends if b.healthy]

    def round_robin(self):
        pool = self.healthy()
        if not pool:
            raise RuntimeError("no healthy backends")
        backend = pool[self.position % len(pool)]
        self.position += 1
        return backend

    def least_connections(self):
        pool = self.healthy()
        if not pool:
            raise RuntimeError("no healthy backends")
        return min(pool, key=lambda b: b.active)


if __name__ == "__main__":
    backends = [Backend("gpu-a"), Backend("gpu-b"), Backend("gpu-c")]
    lb = LoadBalancer(backends)

    print("round robin:", [lb.round_robin().name for _ in range(4)])

    for _ in range(3):
        backends[1].record_health_check(ok=False)
    print("after gpu-b fails 3 checks:", [lb.round_robin().name for _ in range(4)])

    backends[1].record_health_check(ok=True)
    backends[0].active = 5
    backends[2].active = 1
    print("least connections picks:", lb.least_connections().name)

```

### 7.2 Code explanation

- Backend tracks health and the number of active requests for one instance.
- record_health_check marks an instance unhealthy after three consecutive failures and resets the counter on success.
- round_robin rebuilds the healthy pool on every call so a failed instance is skipped immediately and a recovered one comes back.
- least_connections picks the healthy instance with the fewest active requests.
- Both methods raise an error when no instance is healthy instead of silently routing nowhere.

```text
round robin: ['gpu-a', 'gpu-b', 'gpu-c', 'gpu-a']
after gpu-b fails 3 checks: ['gpu-a', 'gpu-c', 'gpu-a', 'gpu-c']
least connections picks: gpu-b
```

### 7.3 Best coding practices

- Exclude unhealthy instances from routing and re-check the pool on every request rather than once at startup.
- Choose an algorithm that fits the traffic. Use least connections when request cost varies a lot.
- Use several consecutive failures before removing an instance so one slow check does not cause flapping.
- Make health endpoints cheap but meaningful. For a model server check that the model is loaded.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NGINX and HAProxy and Envoy are widely used software load balancers.
- AWS Application Load Balancer and Google Cloud Load Balancing and Azure Load Balancer are managed options.
- LiteLLM Router can spread LLM API calls across several deployments or keys with fallbacks.

### 8.2 Frameworks

Kubernetes Services spread traffic across pods and readiness probes act as health checks. Ingress controllers add layer 7 routing on top.

### 8.3 Tools

Load balancer dashboards and metrics show requests per instance and error rates and how many instances are healthy.

### 8.4 When to use each

Use a managed cloud load balancer for most deployments. Use NGINX or Envoy when you need custom routing rules. Use an LLM router such as LiteLLM when the targets are model API deployments rather than your own servers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Load balancing makes horizontal scaling actually effective by spreading real traffic across instances.
- Health-aware routing automatically avoids sending traffic to broken instances.

### 9.2 Drawbacks

- The load balancer itself becomes a critical shared dependency for the whole system.
- A poorly chosen balancing algorithm can leave some instances overloaded while others sit idle.

### 9.3 Trade-offs

Load balancing trades some added infrastructure complexity for genuinely usable evenly distributed capacity across many instances.

### 9.4 Common mistakes

- Not configuring health checks letting traffic keep flowing to an instance that is actually broken.
- Using simple round-robin balancing for wildly uneven request costs leaving some instances overloaded.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always configures health checks and excludes unhealthy instances from receiving traffic.

### 10.2 Optimization techniques

Choose a balancing algorithm that matches actual traffic patterns such as least connections for highly variable request costs.

### 10.3 Performance recommendations

Keep the load balancer itself highly available since it sits directly on the path of every incoming request.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud Load Balancing is a managed global load balancer that spreads traffic across regions from a single IP address.

### 11.2 Netflix

Netflix open sourced Ribbon and later Zuul which include client side and edge load balancing for its services.

### 11.3 Envoy

Envoy was built at Lyft and is now a CNCF project. It supports round robin and least request and ring hash balancing with active health checks.

### 11.4 Amazon

Amazon Web Services provides Elastic Load Balancing with Application and Network Load Balancers used by a huge number of applications.

### 11.5 Microsoft

Azure provides Load Balancer and Application Gateway. Teams using Azure OpenAI often place several model deployments behind a gateway so traffic shifts when one hits its quota.

### 11.6 Production architecture

A typical production system uses a highly available managed load balancer with health checks and an algorithm matched to real traffic. For LLM workloads it uses least connections and long idle timeouts for streaming.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small round-robin load balancer that correctly skips unhealthy instances.

### 12.2 Step-by-step implementation

1. Define a set of instances with health and active request counts.
2. Implement round robin that re-reads the healthy pool on every request.
3. Add least connections and compare both on requests with very different durations.
4. Simulate three failed health checks and confirm the instance is skipped and then returns after recovery.

### 12.3 Production-ready approach

A production-ready approach uses a managed highly available load balancer with automated health checking and an algorithm suited to actual traffic patterns.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a misconfigured health check that never actually marks a broken instance as unhealthy.

### 13.2 Debugging techniques

When investigating uneven load across instances check the actual balancing algorithm and health check configuration first.

### 13.3 Monitoring

Track request distribution and health status per instance revealing whether load balancing is actually working as intended.

### 13.4 Logging

Log which instance handled each request making uneven load or routing issues easy to trace.

### 13.5 Security

Terminate TLS at the load balancer and protect traffic between the balancer and instances inside a private network. Do not expose instances directly to the internet.

### 13.6 Cost optimization

Even load distribution avoids over-provisioning instances to compensate for uneven traffic patterns.

---

## 14. Summary

### 14.1 Key takeaways

- Load balancing distributes incoming traffic across available server instances.
- Health checks keep traffic away from broken or unavailable instances.
- Least connections suits LLM traffic where request cost varies widely.
- Load balancing is what makes horizontal scaling deliver usable capacity.

### 14.2 Important points to remember

- Always configure health checks to exclude unhealthy instances.
- Choose a balancing algorithm matched to real traffic patterns.
- Set idle timeouts long enough for streaming responses.

### 14.3 Quick revision

Load balancing distributes traffic across healthy instances using health checks and an algorithm suited to real traffic patterns. For AI workloads prefer least connections and long timeouts for streaming.

