# High Availability for MCP Servers

*AI Engineer › Orchestration Frameworks › Production Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/high-availability

The previous lessons covered running MCP servers as containers on Kubernetes and scaling them out. This lesson covers high availability the practice of designing an MCP server so it keeps running even when part of the underlying infrastructure fails.

![An instance in zone A and an instance in zone B together avoiding any single point of failure](../images/high-availability/1785839294576-152417731.png)

*This is exactly what high availability aims for: no single failure like one zone going down should be able to take the entire service with it.*

---

## 1. Introduction

### 1.1 What is it?

High availability is designing a system so it keeps running correctly even when part of its underlying infrastructure fails.

### 1.2 Why does it exist?

High availability exists because infrastructure failures from a crashed instance to an entire data center outage are inevitable over time.

### 1.3 Why should you learn it?

Once agents and IDEs depend on an MCP server an outage stops real work. Every tool call fails and agents either error out or retry in loops. Knowing how to measure availability and remove single points of failure is what separates a demo server from one a company can rely on.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hospital keeps backup generators ready so a power outage does not stop critical equipment from working. High availability gives a server system this same kind of resilience against underlying infrastructure failures.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A server running only in one data center goes down entirely if that data center has an outage. High availability solves this by spreading redundant instances across multiple independent locations.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Load balancing and horizontal scaling covered in earlier lessons distribute traffic across instances. High availability makes sure those instances are placed so that no single failure takes all of them down at once.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Availability | The share of time a service works correctly usually written as nines such as 99.9 percent |
| SLO | Service level objective. The availability target a team commits to internally |
| Availability zone | An isolated data center or group of data centers inside a cloud region with its own power cooling and networking |
| Redundancy | Running more instances than strictly needed so some can fail without losing the service |
| Single point of failure | Any one component whose failure would take down the whole system |
| Failover | Moving traffic from a failed component to a healthy one |
| N+1 capacity | Enough capacity that the service still handles peak load after losing one unit such as one zone |

Each extra nine cuts the allowed downtime by ten times.

| Availability | Downtime per year | Downtime per month |
|---|---|---|
| 99 percent | about 3.65 days | about 7.3 hours |
| 99.9 percent | about 8.8 hours | about 43.8 minutes |
| 99.99 percent | about 52.6 minutes | about 4.4 minutes |

### 3.2 Fundamental principles

Running everything in a single zone means that zone's outage takes everything down while spreading across multiple zones lets the service survive any one zone failing.

![A single zone outage taking everything down compared with multiple zones leaving the service running despite one outage](../images/high-availability/1785839296554-140894351.png)

*This comparison is exactly why high availability design spans multiple zones: it removes the zone itself as a single point of failure.*

### 3.3 Important components

- Availability zones covered in this lesson as independent locations isolating failures from each other.
- Redundancy covered here as running more instances than strictly needed for normal load.
- Single points of failure covered here as what high availability design specifically tries to eliminate.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Redundant instances are placed across multiple independent zones.
> - One zone experiences a failure.
> - Traffic automatically routes to the remaining healthy zones.
> - The service stays available throughout the outage.

### 4.2 Internal processing

Two pieces of maths drive high availability design. Components in parallel multiply their failure chances so the service is up unless all copies fail together. Three zones that are each 99.5 percent available give 1 minus 0.005 cubed which is about 99.99999 percent. Components in series multiply their availabilities so the service is up only if every part is up. Put that triple zone server in front of a single database at 99.9 percent and the whole system drops back to about 99.9 percent. The weakest serial dependency sets the ceiling.

Failover itself happens through health checks. The load balancer or Kubernetes Service probes each instance and stops sending traffic to any that fail. When a whole zone goes down every instance in it fails its checks and traffic shifts to the other zones within seconds.

![Redundant instances across zones one zone failing traffic routing to remaining zones and the service staying available](../images/high-availability/1785839298214-745491831.png)

*This flow is exactly the standard high availability pattern letting a service survive a real infrastructure failure without going down.*

### 4.3 Data flow

For an MCP server failover also affects sessions. If the server keeps Streamable HTTP sessions in memory then clients connected to the failed instance lose their session and must reconnect and initialise again. Running the server stateless with any needed state in a replicated store means a request can land on any healthy instance and the client barely notices.

![A single instance where one failure ends the service compared with redundant instances tolerating one failure](../images/high-availability/1785839299855-126243201.png)

*This is exactly why redundancy is the foundation of high availability: without it there is always some single failure capable of taking the whole system down.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A load balancer spans instances in zone A and zone B shifting traffic to zone B automatically if zone A fails.

![A load balancer spanning zone A and zone B instances shifting traffic to zone B if zone A fails](../images/high-availability/1785839301378-634707002.png)

*This end-to-end view is exactly how high availability fits within the broader production MCP architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers disaster recovery examining how to recover after a larger scale failure than high availability alone handles.
- This builds directly on load-balancing and horizontal-scaling covered in earlier lessons adding the specific requirement of spreading across independent failure zones.
- It also connects to distributed-mcp-architectures covered in an earlier module as a specific reliability goal for that distributed design.

### 5.3 Scalability considerations

Redundancy costs money so plan capacity on purpose. With three zones each zone must be able to absorb half of peak traffic when one zone is lost. In practice that means running each instance at no more than about two thirds of its capacity in normal times. Match the level of redundancy to how critical the service really is.

### 5.4 Where it fits in production

Production MCP servers supporting critical workloads run redundant instances across multiple availability zones as a baseline requirement.

---

## 6. Examples

### 6.1 Beginner example

Running two replicas in two separate zones instead of both in the same one. The service survives one instance or one zone failing but has no spare capacity during that failure.

### 6.2 Intermediate example

A Kubernetes Deployment with six replicas spread evenly across three zones using topologySpreadConstraints and a PodDisruptionBudget so node upgrades never take down more than two pods at a time. The manifest is in section 7.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fintech company in Mumbai runs its MCP server for internal finance tools in the three AWS availability zones of the ap-south-1 region. Pods are spread evenly across zones and the Postgres database uses a Multi-AZ setup with automatic failover. When one zone has a networking problem the load balancer stops routing to it and the other two zones carry the full load.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below calculates downtime for each level of nines and shows how parallel and serial components combine. It then checks whether the remaining zones can carry peak traffic after one zone is lost.

```python
MINUTES_PER_YEAR = 365 * 24 * 60


def downtime_minutes(availability):
    return round((1 - availability) * MINUTES_PER_YEAR, 1)


def parallel(availability, copies):
    return 1 - (1 - availability) ** copies


def serial(*parts):
    result = 1.0
    for a in parts:
        result *= a
    return result


ZONES = {
    "ap-south-1a": {"healthy": True, "pods": 2},
    "ap-south-1b": {"healthy": True, "pods": 2},
    "ap-south-1c": {"healthy": True, "pods": 2},
}
RPS_PER_POD = 50


def capacity_after_failure(zones, failed_zone, peak_rps):
    live = [z for z, info in zones.items() if info["healthy"] and z != failed_zone]
    pods = sum(zones[z]["pods"] for z in live)
    capacity = pods * RPS_PER_POD
    return live, capacity, capacity >= peak_rps


if __name__ == "__main__":
    for a in [0.99, 0.999, 0.9999]:
        print(f"{a:.2%} available -> {downtime_minutes(a)} minutes down per year")

    one_zone = 0.995
    print(f"one zone: {one_zone:.3%}  three zones: {parallel(one_zone, 3):.7%}")

    with_db = serial(parallel(one_zone, 3), 0.999)
    print(f"three zones + single database at 99.9%: {with_db:.4%}")

    for peak in [200, 250]:
        live, cap, ok = capacity_after_failure(ZONES, "ap-south-1a", peak)
        print(f"peak {peak} rps, lose ap-south-1a -> {len(live)} zones, capacity {cap} rps, survives: {ok}")

```

Output:

```text
99.00% available -> 5256.0 minutes down per year
99.90% available -> 525.6 minutes down per year
99.99% available -> 52.6 minutes down per year
one zone: 99.500%  three zones: 99.9999875%
three zones + single database at 99.9%: 99.9000%
peak 200 rps, lose ap-south-1a -> 2 zones, capacity 200 rps, survives: True
peak 250 rps, lose ap-south-1a -> 2 zones, capacity 200 rps, survives: False
```

On Kubernetes the zone spreading and disruption limits are declared in the manifest.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: pincode-mcp
spec:
  replicas: 6
  selector:
    matchLabels:
      app: pincode-mcp
  template:
    metadata:
      labels:
        app: pincode-mcp
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: pincode-mcp
      containers:
        - name: server
          image: ghcr.io/your-org/pincode-mcp:1.0.0
          ports:
            - containerPort: 8000
          readinessProbe:
            httpGet:
              path: /health
              port: 8000
            periodSeconds: 5
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: pincode-mcp
spec:
  minAvailable: 4
  selector:
    matchLabels:
      app: pincode-mcp

```

### 7.2 Code explanation

- downtime_minutes converts an availability percentage into minutes of downtime per year.
- parallel computes the availability of copies where any one is enough assuming they fail independently.
- serial multiplies availabilities of parts that must all work. The output shows a single 99.9 percent database pulling three highly available zones back to 99.9 percent.
- capacity_after_failure checks the N+1 rule. With six pods at 50 requests per second each losing a zone leaves 200 requests per second so a 250 request peak would overload the survivors.
- topologySpreadConstraints with maxSkew 1 keeps pod counts per zone within one of each other.
- The PodDisruptionBudget keeps at least four pods running during voluntary disruptions such as node upgrades.

### 7.3 Best coding practices

- Always spread redundant instances across genuinely independent failure zones not just multiple servers in the same location.
- Remove single points of failure in dependencies too. Use replicated databases and caches and avoid one shared NAT or one secrets service in a single zone.
- Plan for N+1 capacity so the surviving zones can carry peak load.
- Test failover deliberately rather than assuming it works until a real outage proves otherwise.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Cloud load balancers such as AWS Application Load Balancer and Google Cloud Load Balancing route across zones with built in health checks.
- Kubernetes topologySpreadConstraints and PodDisruptionBudgets for zone aware placement.
- Managed databases with Multi-AZ or regional replicas such as Amazon RDS Multi-AZ and Cloud SQL high availability.

### 8.2 Frameworks

Managed Kubernetes services can run regional clusters whose control plane and nodes span several zones. GKE regional clusters and EKS clusters with node groups in multiple zones are common choices.

### 8.3 Tools

Chaos engineering tools such as Chaos Mesh LitmusChaos and AWS Fault Injection Service deliberately kill pods or cut off a zone to prove the design actually works.

### 8.4 When to use each

Use single-zone deployment for low-stakes non-critical services and multi-zone high availability for anything users genuinely depend on.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- High availability keeps a service running through real infrastructure failures.
- It removes any single zone or instance as a catastrophic point of failure.

### 9.2 Drawbacks

- Running redundant capacity across multiple zones adds real infrastructure cost.
- Coordinating state consistently across zones adds meaningful design complexity.

### 9.3 Trade-offs

High availability trades some added cost and complexity for a service that survives real inevitable infrastructure failures.

### 9.4 Common mistakes

- Running all instances in a single zone leaving that zone as a hidden single point of failure.
- Never actually testing failover only assuming it works until a real outage reveals otherwise.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice spreads redundant instances across multiple independent availability zones for any critical service.

### 10.2 Optimization techniques

Regularly test failover by deliberately simulating a zone failure rather than waiting for a real outage to find gaps.

### 10.3 Performance recommendations

Keep enough redundant capacity that losing one zone does not overload the remaining ones.

---

## 11. Real Company Usage

### 11.1 Amazon Web Services

AWS regions are made of multiple availability zones and the Mumbai region ap-south-1 has three. The reliability pillar of the AWS Well-Architected Framework recommends deploying workloads across multiple zones.

### 11.2 Netflix

Netflix built Chaos Monkey which randomly terminates production instances to make sure services tolerate instance failure and open sourced it in 2012.

### 11.3 Google

Google's Site Reliability Engineering book popularised SLOs and error budgets where the allowed downtime from the SLO decides how fast a team may ship risky changes.

### 11.4 Production architecture

A typical production system runs stateless MCP server pods spread across three zones behind a zone aware load balancer. State lives in a Multi-AZ database or cache. Capacity is planned for N+1 and failover is tested regularly with chaos experiments.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Calculate the availability of an MCP server design and then build it on Kubernetes so it survives losing a zone.

### 12.2 Step-by-step implementation

1. Write down every component a tool call depends on such as load balancer pods database and external API.
2. Use parallel and serial from section 7 to estimate the end to end availability and find the weakest link.
3. Check N+1 capacity for your expected peak.
4. Apply a Deployment with topologySpreadConstraints and a PodDisruptionBudget.
5. On a test cluster drain all nodes in one zone and confirm the smoke test client keeps working.

### 12.3 Production-ready approach

A production-ready approach spreads redundant capacity across genuinely independent zones and regularly tests failover through deliberate failure simulation.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is redundant instances that are technically separate but share an underlying dependency such as one database instance or one NAT gateway in a single zone. Another is a health check that only returns ok without checking anything so a broken pod keeps receiving traffic.

### 13.2 Debugging techniques

When investigating an outage that affected all zones simultaneously look for a shared dependency that broke the assumed isolation between them.

### 13.3 Monitoring

Track per-zone health and traffic distribution confirming failover actually behaves as designed during a real incident.

### 13.4 Logging

Log zone health transitions and failover events building a clear record of how the system responded to a real failure.

### 13.5 Security

Ensure every zone enforces identical security controls since a weaker zone could become the easiest target during an attack.

### 13.6 Cost optimization

Match redundancy level to actual criticality avoiding excessive costly redundancy for genuinely low-stakes services.

---

## 14. Summary

### 14.1 Key takeaways

- High availability keeps a service running despite real infrastructure failures.
- Redundancy across independent zones removes any single zone as a catastrophic point of failure.
- Failover should be tested deliberately not assumed to work until an outage proves otherwise.

### 14.2 Important points to remember

- Spread redundant instances across genuinely independent zones.
- The weakest serial dependency limits overall availability.
- Plan N+1 capacity and test failover deliberately.
- The next lesson covers disaster recovery recovering after a larger scale failure.

### 14.3 Quick revision

High availability spreads redundant instances across independent zones letting a service survive real infrastructure failures through tested failover. The next lesson covers disaster recovery recovering after a larger scale failure.

