# Horizontal Scaling for MCP Servers

*AI Engineer › MCP › Production MCP* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/horizontal-scaling

The previous lesson covered Kubernetes deployment running many containers reliably at scale. This lesson covers horizontal scaling the practice of handling more load by adding more server instances rather than making one instance bigger.

![One server instance scaling out to three instances as load increases](../images/horizontal-scaling/1785839091084-420116670.png)

*This is exactly what horizontal scaling does: it adds more instances to handle growing load rather than trying to make a single instance handle everything alone.*

---

## 1. Introduction

### 1.1 What is it?

Horizontal scaling is handling increased load by adding more server instances rather than increasing the power of a single instance.

### 1.2 Why does it exist?

Horizontal scaling exists because a single machine has a hard capacity ceiling no matter how powerful it is.

### 1.3 Why should you learn it?

MCP servers often see spiky load. A coding assistant rollout or a batch of agents starting at 10 AM can multiply traffic in minutes. Knowing how to add instances safely and automatically and what breaks when you do is a core production skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A coffee shop handling a lunch rush adds more baristas rather than trying to make one barista work impossibly fast. Horizontal scaling gives a server system this same kind of added capacity by adding more workers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A single server instance eventually hits a hard limit on how many requests it can handle no matter how powerful the machine. Horizontal scaling solves this by adding more instances to share the load and removing them when the load drops.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Distributed MCP architectures and Kubernetes deployment covered earlier provide the infrastructure to run many instances. Horizontal scaling is the specific practice of deciding how many instances should run at any moment based on load.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Horizontal scaling | Adding more instances to handle more load (scaling out) |
| Vertical scaling | Giving a single instance more CPU or memory instead (scaling up) |
| Autoscaler | A component that adjusts instance count based on a metric |
| Target utilisation | The metric level the autoscaler tries to hold such as 70 percent CPU |
| Stabilisation window | A period over which recent recommendations are compared so the count does not flap up and down |
| Stateless instance | An instance that keeps no client data in memory between requests so any instance can serve any request |

### 3.2 Fundamental principles

Vertical scaling makes a single machine bigger while horizontal scaling adds more machines and the two approaches have very different limits and trade-offs.

![Vertical scaling as a bigger single machine compared with horizontal scaling as more machines added](../images/horizontal-scaling/1785839094067-450546763.png)

*This comparison is exactly why horizontal scaling is generally preferred for production systems: it has no hard ceiling the way a single ever-bigger machine eventually does.*

### 3.3 Important components

- Horizontal scaling itself covered in this lesson as adding more instances for more capacity.
- The autoscaler covered here as what automatically decides when to add or remove instances.
- A scaling metric covered here as what the autoscaler actually watches to make that decision.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load on the system increases.
> - A monitored metric such as CPU usage or request rate crosses a defined threshold.
> - An autoscaler adds more instances in response.
> - The increased load spreads across the now-larger set of instances.

### 4.2 Internal processing

The Kubernetes HorizontalPodAutoscaler checks metrics every 15 seconds by default and uses one formula: desired replicas = ceil(current replicas × current metric ÷ target metric). With 3 pods at 90 percent CPU and a 70 percent target that is ceil(3 × 90 ÷ 70) = ceil(3.86) = 4 pods. If the ratio is within a tolerance of 10 percent the count is left alone so tiny changes do not cause churn. The result is then clamped between minReplicas and maxReplicas.

Scaling up is usually allowed to happen fast because users are waiting. Scaling down is slowed by a stabilisation window of 300 seconds by default during which the autoscaler uses the highest recommendation it has seen. This stops a brief dip in traffic from removing pods that will be needed again a minute later.

![Load increasing a metric crossing a threshold an autoscaler adding instances and load spreading across them](../images/horizontal-scaling/1785839095773-421618515.png)

*This flow is exactly the standard horizontal scaling pattern automatically expanding capacity in response to real measured demand.*

### 4.3 Data flow

When load decreases the autoscaler removes excess instances keeping cost proportional to actual load rather than a fixed oversized capacity.

![Load decreasing the autoscaler removing excess instances and cost staying proportional to actual load](../images/horizontal-scaling/1785839097566-178760553.png)

*This is exactly why autoscaling matters in both directions: scaling down avoids paying for capacity that is no longer actually needed.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A load balancer distributes traffic across several instances with additional instances added as needed to handle growing load.

![A load balancer distributing traffic across several instances with more added as needed](../images/horizontal-scaling/1785839099419-554986689.png)

*This end-to-end view is exactly how horizontal scaling fits within the broader production MCP architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers load balancing examining how to spread traffic evenly across those instances.
- This builds directly on kubernetes-deployment covered in the previous lesson since Kubernetes commonly implements the autoscaling this lesson describes.
- It also connects to distributed-mcp-architectures covered in an earlier module as the specific practice of adjusting that distributed system's size.

### 5.3 Scalability considerations

Horizontal scaling only works when any instance can serve any request. For MCP servers this has a specific meaning. In the default stateful Streamable HTTP mode a session lives in the memory of one instance so new instances do not help existing sessions and removing an instance drops its sessions. Run the server with stateless_http=True and keep anything that must survive across requests such as user preferences or job status in a shared store like Redis or Postgres.

Choose the scaling metric carefully. Many MCP tools spend most of their time waiting on databases or external APIs so CPU can stay low while requests queue up. In that case scale on in flight requests or request latency through custom metrics or a tool such as KEDA instead of CPU.

### 5.4 Where it fits in production

Production MCP servers use horizontal scaling often automated to handle variable load without manual intervention.

---

## 6. Examples

### 6.1 Beginner example

Manually adding a second replica with kubectl scale deployment/pincode-mcp --replicas=2 when the first one is consistently overloaded. This works for predictable growth but someone has to watch the graphs.

### 6.2 Intermediate example

A HorizontalPodAutoscaler holding average CPU near 70 percent between 2 and 10 replicas. The full manifest is in section 7.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company's internal MCP server for its support agents runs 3 pods overnight. At 9 AM IST when thousands of agents log in the autoscaler grows it to 12 pods within a few minutes. Because the server runs stateless and stores ticket drafts in Redis no session is lost when pods are added or removed in the evening.

---

## 7. Code Implementation

### 7.1 Complete implementation

First a Python model of the decision the Kubernetes autoscaler makes. It uses the same ceil formula and tolerance with minimum and maximum bounds and a simple scale down window.

```python
import math


def desired_replicas(current, metric, target, min_r=2, max_r=10, tolerance=0.1):
    ratio = metric / target
    if abs(ratio - 1.0) <= tolerance:
        return current
    wanted = math.ceil(current * ratio)
    return max(min_r, min(max_r, wanted))


class Autoscaler:
    def __init__(self, target, window=3):
        self.target = target
        self.window = window
        self.recent = []

    def step(self, current, metric):
        proposal = desired_replicas(current, metric, self.target)
        self.recent = (self.recent + [proposal])[-self.window:]
        if proposal >= current:
            return proposal
        return max(self.recent)


if __name__ == "__main__":
    scaler = Autoscaler(target=70)
    replicas = 3
    for cpu in [90, 95, 72, 40, 35, 30, 30]:
        new = scaler.step(replicas, cpu)
        print(f"cpu {cpu}% on {replicas} pods -> {new} pods")
        replicas = new

```

Output:

```text
cpu 90% on 3 pods -> 4 pods
cpu 95% on 4 pods -> 6 pods
cpu 72% on 6 pods -> 6 pods
cpu 40% on 6 pods -> 6 pods
cpu 35% on 6 pods -> 6 pods
cpu 30% on 6 pods -> 4 pods
cpu 30% on 4 pods -> 3 pods
```

In a real cluster you declare the same policy as a HorizontalPodAutoscaler for the Deployment from the previous lesson. It needs the metrics-server add on and a CPU request on the container because utilisation is measured as a percentage of that request.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: pincode-mcp
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: pincode-mcp
  minReplicas: 2
  maxReplicas: 10
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
  behavior:
    scaleUp:
      stabilizationWindowSeconds: 0
      policies:
        - type: Percent
          value: 100
          periodSeconds: 30
    scaleDown:
      stabilizationWindowSeconds: 300
      policies:
        - type: Pods
          value: 1
          periodSeconds: 60

```

Apply it and watch it work:

```bash
kubectl apply -f hpa.yaml
kubectl get hpa pincode-mcp --watch
```

### 7.2 Code explanation

- desired_replicas implements ceil(current × metric ÷ target) and skips changes within the 10 percent tolerance then clamps to the minimum and maximum.
- Autoscaler keeps the last few proposals. Scale ups apply immediately while scale downs use the highest recent proposal which is how the stabilisation window prevents flapping.
- In the output CPU at 40 and 35 percent would justify fewer pods but the count stays at 6 until low readings fill the window.
- The HPA manifest sets the same target with minReplicas 2 so one pod failing never leaves zero capacity.
- behavior.scaleUp allows doubling every 30 seconds while behavior.scaleDown removes at most one pod per minute after a 5 minute window.

### 7.3 Best coding practices

- Design server instances to be stateless so any instance can be added or removed freely.
- Set minimum and maximum bounds. A minimum of 2 keeps a spare during failures and a maximum caps cost and protects downstream databases.
- Set CPU requests on the container or a CPU based HPA cannot calculate utilisation.
- Make pods start fast and pass readiness quickly so new capacity actually arrives during a spike.
- Handle SIGTERM gracefully so scale down does not cut off in flight tool calls.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Kubernetes HorizontalPodAutoscaler for CPU memory and custom metrics.
- KEDA for event driven scaling on queue length request rate or Prometheus queries including scaling to zero.
- Cluster Autoscaler and Karpenter add nodes when pods cannot be scheduled.
- Cloud autoscaling groups such as AWS Auto Scaling groups for VM based deployments.

### 8.2 Frameworks

Serverless container platforms such as Google Cloud Run and AWS App Runner scale on concurrent requests per instance automatically. You set only the concurrency limit and the minimum and maximum instance counts.

### 8.3 Tools

Load testing tools such as k6 and Locust generate realistic traffic so you can confirm the autoscaler reacts in time and that new pods actually take load.

### 8.4 When to use each

Use simple manual scaling for predictable low-variability load and automated autoscaling once load varies significantly over time.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Horizontal scaling has no hard capacity ceiling the way a single ever-bigger machine does.
- Autoscaling keeps cost proportional to actual demand rather than a fixed oversized capacity.

### 9.2 Drawbacks

- Horizontal scaling requires stateless design that can add complexity for genuinely stateful workloads.
- Autoscaling reacting too slowly can leave a system briefly under-capacity during a sudden spike.

### 9.3 Trade-offs

Horizontal scaling trades some added design complexity for a capacity ceiling far higher than any single machine could offer.

### 9.4 Common mistakes

- Storing important state on a single instance breaking the assumption that any instance is interchangeable.
- Setting an autoscaling threshold too high reacting to overload only after users are already affected.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice designs services to be stateless specifically so they can scale horizontally without friction.

### 10.2 Optimization techniques

Tune autoscaling thresholds and cooldown periods based on real traffic patterns avoiding both sluggish and overly jumpy scaling.

### 10.3 Performance recommendations

Scale proactively ahead of known traffic patterns such as a predictable daily peak rather than relying purely on reactive scaling.

---

## 11. Real Company Usage

### 11.1 Kubernetes HPA

The HorizontalPodAutoscaler is a built in Kubernetes API (autoscaling/v2) and is available on GKE EKS and AKS. The formula and defaults described in section 4 come from its documentation.

### 11.2 Google Cloud Run

Cloud Run scales container instances based on concurrent requests and can scale to zero. Google documents it as one option for hosting remote MCP servers.

### 11.3 KEDA

KEDA is a CNCF graduated project that extends Kubernetes autoscaling with event sources such as Kafka lag queue depth and Prometheus metrics. It suits MCP servers whose load is better measured by pending work than by CPU.

### 11.4 Production architecture

A typical production setup runs stateless MCP server pods behind a load balancer with shared state in Redis or a database. An HPA or KEDA scales the pods on CPU or in flight requests and a cluster autoscaler adds nodes when the pods no longer fit.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an autoscaler model in Python and then set up a real HorizontalPodAutoscaler for the MCP server on a local cluster.

### 12.2 Step-by-step implementation

1. Implement desired_replicas with the ceil formula tolerance and bounds.
2. Add a scale down window and print the decisions for a sequence of CPU readings.
3. Install metrics-server on a kind or minikube cluster and apply the HPA manifest.
4. Generate load with k6 or Locust against the MCP endpoint and watch kubectl get hpa.
5. Stop the load and confirm pods are removed only after the stabilisation window.
6. Switch the server to stateless_http=True and confirm clients keep working while pods change.

### 12.3 Production-ready approach

A production-ready approach uses a managed autoscaler sets sensible bounds and cooldowns and validates scaling behavior under realistic load testing.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are an HPA showing  for its target because metrics-server is missing or the container has no CPU request; scaling on CPU while the real bottleneck is waiting on an external API; and clients failing with session errors after a scale event because the server still keeps sessions in memory.

### 13.2 Debugging techniques

Run kubectl describe hpa pincode-mcp. It shows the current and target metric values and the events explaining each scaling decision or why none was made.

### 13.3 Monitoring

Track instance count alongside load metrics over time confirming scaling actually tracks real demand.

### 13.4 Logging

Log every scaling decision including the metric value that triggered it for later review.

### 13.5 Security

New instances must get secrets and network policies the same way existing ones do which is automatic when everything comes from the same Deployment template. Also set a sensible maxReplicas because a flood of abusive traffic can otherwise scale your bill and your downstream databases along with it.

### 13.6 Cost optimization

Tune scale-down behavior carefully removing excess capacity promptly once load actually drops.

---

## 14. Summary

### 14.1 Key takeaways

- Horizontal scaling adds more instances to handle more load avoiding the hard ceiling of a single machine.
- Autoscaling automatically adjusts instance count based on a monitored metric.
- Stateless service design is essential for horizontal scaling to work cleanly.

### 14.2 Important points to remember

- Design services to be stateless to enable clean horizontal scaling.
- Set sensible minimum and maximum bounds on autoscaling.
- The next lesson covers load balancing spreading traffic evenly across those instances.

### 14.3 Quick revision

Horizontal scaling adds more stateless instances to handle growing load with an autoscaler adjusting count based on real demand. The next lesson covers load balancing spreading traffic evenly across those instances.

