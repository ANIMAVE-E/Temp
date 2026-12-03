# Reliability Engineering

*SRE › SRE Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-reliability-engineering

Arnav was the first SRE at a bus ticket booking startup in Pune. On the Friday before Diwali, traffic hit four times the normal level, with about 1,800 bookings a minute. At 8:40 PM the single Redis node that held seat locks went down when AWS retired its underlying EC2 host. Nobody had treated that node as important. It was "just a cache".

What followed was worse than a missing cache. The booking API had no timeouts on Redis calls, so every request thread sat waiting. Within two minutes all 600 threads across the API pods were stuck, health checks started failing, and Kubernetes began restarting pods that were not actually broken. Bookings stopped completely for 38 minutes. Around 11,000 bookings failed, and the finance team estimated ₹45 lakh in lost ticket sales that night.

In the postmortem, the CTO asked Arnav one question: "Was this bad luck?" The honest answer was no. The outage had been designed in, one decision at a time. Reliability engineering is the discipline of designing it out.

![Map of this topic. A black header node, Reliability Engineering, points to a dashed box of six parts. Reliability on purpose, designed, not hoped for. Reliability math, series and redundancy. Failure modes, find them before users do. Timeouts and breakers, fail fast and degrade gently. Breaking things on purpose, drain nodes and kill pods. And interview questions, what they really ask.](../images/sre-reliability-engineering/1796024832655-647990741.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Reliability Engineering Is

> 💡 **In one line**
> 
> Reliability engineering is the practice of designing, building, testing and operating a system so that it meets a defined reliability target, by finding how it can fail and adding protections before users find out.

The previous topic gave you the principles: SLOs, error budgets, symptom based alerts. Reliability engineering is the hands on work that makes a system meet those SLOs. It assumes every part will fail sooner or later: disks, hosts, zones, networks, dependencies and deploys. The question is never *if*, only *what happens to users when it does*.

|  | Reactive operations | Reliability engineering |
|---|---|---|
| When reliability work happens | After an outage | During design, before launch, and continuously |
| How failure is viewed | Bad luck | Expected, so it is planned for |
| Typical tools | Restart, scale up, hope | Redundancy, timeouts, retries, breakers, failure tests |
| How success is measured | "No outage this week" | SLIs against SLOs, MTTR, failure test results |
| Who owns it | Whoever is on call | Developers and SREs together, from the first design review |

![The reliability engineering loop in two rows. Top row from left to right: set the target, an SLO per journey, highlighted yellow. Map failure modes, what breaks and how. Design mitigations, redundancy and timeouts. Bottom row: test by breaking, game days and drains. Measure in production, SLIs and incidents. Learn and repeat every quarter, shown as the black final node.](../images/sre-reliability-engineering/1796024834308-354027407.png)

*Reliability engineering is a loop, not a one time project.*

---

## 2. Reliability Math You Will Actually Use

Two simple rules explain most architecture decisions.

- **Components in series multiply:** if a request must pass through a load balancer, an API, Redis and a database, the total availability is the product of all four. The chain is weaker than its weakest link.
- **Redundant components multiply their failure chances:** two independent copies fail together only if both fail at once, so availability becomes `1 - (1 - a)²`.

Here is Arnav's booking path with rough monthly availability numbers for each part, worked out with awk.

```bash
#!/usr/bin/env bash
set -euo pipefail
awk 'BEGIN {
  lb = 0.9995; api = 0.999; redis = 0.995; db = 0.9995
  serial = lb * api * redis * db
  printf "One Redis node in the chain : %.4f%%\n", serial * 100
  redis_pair = 1 - (1 - redis) ^ 2
  printf "Redis primary plus replica  : %.4f%%\n", redis_pair * 100
  printf "Chain with the Redis pair   : %.4f%%\n", lb * api * redis_pair * db * 100
}'
```

*Load balancer 99.95%, API 99.9%, a single Redis node 99.5% and the database 99.95%.*

```plaintext
One Redis node in the chain : 99.3011%
Redis primary plus replica  : 99.9975%
Chain with the Redis pair   : 99.7976%
```

One weak node dragged the whole booking path down to about 99.3%, well below the 99.9% SLO. A replica lifts that hop to 99.9975%, and the full chain to about 99.8%. The math assumes the two copies fail independently and failover is quick, which is why replicas should sit in different availability zones.

---

## 3. Find Failure Modes Before Users Do

A **failure mode analysis** (often called FMEA) is a simple table: list each component, how it can fail, what users would see, how you would detect it and what protects you. Arnav ran this exercise with the developers in a 90 minute meeting. These are four of the 23 rows it produced.

| Component | Failure mode | User impact | Detection | Mitigation |
|---|---|---|---|---|
| Redis seat lock | Node or host dies | No bookings at all | Booking error rate SLI | Multi AZ replica with automatic failover |
| Redis seat lock | Slow, 2 second responses | API threads pile up | p99 latency alert | 300 ms timeout and circuit breaker |
| API pods | All pods in one zone | Zone outage takes everything | Pod placement review | Topology spread across three zones |
| Payment gateway | Returns 503 under load | Payments fail at peak | Payment success SLI | Retry with backoff, then queue and confirm later |

> **Note**
> 
> The most dangerous failures are slow ones. A dead dependency fails fast and is easy to spot. A dependency that answers in 5 seconds instead of 5 milliseconds quietly eats every thread you have.

---

## 4. Remove Single Points of Failure

On Kubernetes, three settings do most of the work: several replicas, a rule that spreads them across zones, and a PodDisruptionBudget that stops maintenance from removing too many at once. Readiness probes make sure traffic only reaches pods that can serve it.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: booking-api
  template:
    metadata:
      labels:
        app: booking-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: booking-api
      containers:
        - name: api
          image: registry.example.com/booking-api:2.14.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz/ready
              port: 8080
            periodSeconds: 5
            failureThreshold: 3
          livenessProbe:
            httpGet:
              path: /healthz/live
              port: 8080
            initialDelaySeconds: 20
            periodSeconds: 10
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 512Mi
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: booking-api
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: booking-api
```

*maxSkew: 1 keeps zone counts within one pod of each other. The PodDisruptionBudget keeps at least two pods up during voluntary disruptions such as node drains.*

One lesson from Arnav's outage is built into this file. The liveness probe checks `/healthz/live`, which only confirms the process is alive. It must never call Redis, or a slow Redis makes Kubernetes restart healthy pods, exactly as happened on Diwali night. Dependency checks belong in readiness, if anywhere.

#### Check where the pods landed

```bash
kubectl get pods -l app=booking-api -o custom-columns=POD:.metadata.name,NODE:.spec.nodeName
kubectl get nodes -L topology.kubernetes.io/zone
```

*The first command shows which node each pod runs on. The second adds a ZONE column for every node.*

```plaintext
POD                            NODE
booking-api-6d9f7c8b5d-4kx2p   ip-10-0-1-23.ap-south-1.compute.internal
booking-api-6d9f7c8b5d-9wq7z   ip-10-0-2-51.ap-south-1.compute.internal
booking-api-6d9f7c8b5d-tm8rv   ip-10-0-3-14.ap-south-1.compute.internal

NAME                                       STATUS   ROLES    AGE   VERSION               ZONE
ip-10-0-1-23.ap-south-1.compute.internal   Ready    <none>   9d    v1.34.2-eks-ecaa3a6   ap-south-1a
ip-10-0-2-51.ap-south-1.compute.internal   Ready    <none>   9d    v1.34.2-eks-ecaa3a6   ap-south-1b
ip-10-0-3-14.ap-south-1.compute.internal   Ready    <none>   9d    v1.34.2-eks-ecaa3a6   ap-south-1c
```

This output is from an Amazon EKS cluster in Mumbai; node names and versions will differ on yours. One pod per zone means losing a whole zone still leaves two pods serving.

---

## 5. Timeouts, Retries and Circuit Breakers

Redundancy handles dead components. These three patterns handle slow and flaky ones.

- **Timeouts:** every network call gets a deadline shorter than the caller's own deadline. Arnav set 300 ms for Redis, because a healthy seat lock takes under 5 ms.
- **Retries with exponential backoff and jitter:** retry only safe, idempotent calls, wait longer after each failure, and add randomness so thousands of clients do not retry in the same millisecond.
- **Circuit breakers:** after repeated failures, stop calling the sick dependency for a short time and use a fallback. This gives it room to recover instead of hammering it.

This bash script shows the retry pattern used in deploy hooks and health checks. Application code uses libraries such as Resilience4j for Java or Polly for .NET, and a service mesh like Istio can apply the same ideas at the network level.

```bash
#!/usr/bin/env bash
set -euo pipefail
url="${1:?usage: retry.sh URL}"
max_attempts=4
base_ms=200
for attempt in $(seq 1 "$max_attempts"); do
  if curl -fsS --connect-timeout 1 --max-time 2 -o /dev/null "$url"; then
    echo "attempt $attempt: ok"
    exit 0
  fi
  if [ "$attempt" -eq "$max_attempts" ]; then
    echo "attempt $attempt: failed, giving up" >&2
    exit 1
  fi
  cap_ms=$(( base_ms * (2 ** (attempt - 1)) ))
  sleep_ms=$(( RANDOM % cap_ms + 1 ))
  echo "attempt $attempt: failed, retrying in ${sleep_ms} ms" >&2
  sleep "$(awk -v ms="$sleep_ms" 'BEGIN { printf "%.3f", ms / 1000 }')"
done
```

*--max-time 2 is the timeout. The wait cap doubles each time (200, 400, 800 ms) and the actual wait is a random value under it, which is called full jitter.*

```plaintext
curl: (28) Operation timed out after 2002 milliseconds with 0 bytes received
attempt 1: failed, retrying in 137 ms
curl: (22) The requested URL returned error: 503
attempt 2: failed, retrying in 291 ms
attempt 3: ok
```

A sample run against a service that was restarting; your wait times will differ because they are random. Note what the script does not do: it never retries forever. Unlimited retries turn a small blip into a **retry storm** that keeps a recovering service down.

![Request path from top to bottom. The Booking API makes every call with a 300 ms timeout. It goes through a yellow circuit breaker node that asks whether the seat store is healthy. When the breaker is closed and healthy, the call goes to the Redis seat lock, the fast normal path. When the breaker is open and failing, the call goes to the fallback, a slower Postgres row lock. Both paths end at the black node, user gets an answer with no endless waiting.](../images/sre-reliability-engineering/1796024835813-510869084.png)

*Graceful degradation: when Redis is sick, bookings get slower instead of stopping.*

---

## 6. Test Failure on Purpose

A protection you have never tested is a guess. Reliability engineers break things on purpose, first in staging and then carefully in production, in sessions called **game days**. Chaos engineering tools such as Chaos Mesh, LitmusChaos and AWS Fault Injection Service automate this, but you can start with plain kubectl.

```bash
kubectl drain ip-10-0-2-51.ap-south-1.compute.internal --ignore-daemonsets --delete-emptydir-data
```

*Simulates losing a node. Run a request loop against the service in another terminal and watch for errors.*

```plaintext
node/ip-10-0-2-51.ap-south-1.compute.internal cordoned
Warning: ignoring DaemonSet-managed Pods: kube-system/aws-node-7q2lx, kube-system/kube-proxy-r8m4d
evicting pod default/booking-api-6d9f7c8b5d-9wq7z
pod/booking-api-6d9f7c8b5d-9wq7z evicted
node/ip-10-0-2-51.ap-south-1.compute.internal drained
```

If a second drain would leave fewer than two booking pods, the PodDisruptionBudget blocks it and kubectl keeps retrying with this message until a replacement pod is ready:

```plaintext
error when evicting pods/"booking-api-6d9f7c8b5d-tm8rv" -n "default" (will retry after 5s): Cannot evict pod as it would violate the pod's disruption budget.
```

Run `kubectl uncordon` on the node when the test ends. Always agree a stop condition before a game day, such as "abort if the booking error rate passes 1%".

---

## 7. Arnav's Booking Service, Engineered Properly

Over the next six weeks Arnav and two developers worked through the failure mode table in priority order.

1. **Move seat locks** to Amazon ElastiCache with the Valkey engine, a replica in another zone and automatic failover turned on.
2. **Add timeouts** to every outbound call: 300 ms for Redis, 3 seconds for the payment gateway.
3. **Add a circuit breaker** with a Postgres row lock fallback, so bookings slow down instead of stopping.
4. **Fix the probes** so liveness never depends on Redis.
5. **Spread pods** across three zones and add a PodDisruptionBudget.
6. **Run a monthly game day**, starting with node drains and a forced Redis failover in staging.

> 💡 **What changed**
> 
> On the Saturday of the Holi sale, the Redis primary failed again. ElastiCache promoted the replica in under a minute. During that minute the circuit breaker opened, bookings went through the slower Postgres path, and the booking error rate peaked at 1.2% for about 50 seconds. No pods restarted. Most customers never noticed, and the incident was closed with a two paragraph note instead of a 38 minute outage.

---

## 8. Common Myths

**✅ Pros**

- Reality: reliability is a design property; it has to be built in from the first design review.
- Reality: redundancy only helps if failover is automatic and tested, and copies sit in separate zones.
- Reality: a slow dependency is often more dangerous than a dead one, so timeouts come first.
- Reality: careful failure testing in production, with stop conditions, finds problems before customers do.

**❌ Cons**

- Myth: reliability can be added later by the ops team.
- Myth: running two copies of everything makes a system reliable.
- Myth: retrying more times always makes a call more reliable.
- Myth: breaking things on purpose is reckless.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No timeout on outbound calls | One slow dependency hangs every thread | Set a timeout on every network call |
| Liveness probe that checks the database | A database blip restarts every pod | Keep liveness local; put dependency checks in readiness |
| Retrying without backoff or a limit | Retry storms keep a recovering service down | Cap attempts and use exponential backoff with jitter |
| All replicas in one zone | A single zone issue takes the whole service out | Use topology spread constraints across zones |
| Calling a cache "not important" | The cache becomes a hidden single point of failure | Put every component in the failure mode table |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you find single points of failure? | Failure mode analysis per component, dependency maps, game days |
| Two 99.9% services in series: what is the total? | About 99.8%, because availabilities multiply in series |
| Why add jitter to retries? | Spreads retries out so clients do not hit a recovering service together |
| What does a circuit breaker do? | Stops calls to a failing dependency for a while and uses a fallback |
| How would you test that a service survives a node loss? | Drain a node with a PodDisruptionBudget in place and watch SLIs |

#### A weak answer and a strong one

> Reliability engineering means monitoring the system closely and fixing issues quickly when they happen.

> Reliability engineering means designing for failure. I start with a failure mode table for each component, remove single points of failure with replicas across zones, and add timeouts, retries with backoff and circuit breakers for slow dependencies. Then I prove it with game days. After a Redis outage at my last company, those changes turned a 38 minute outage into a 50 second blip at 1.2% errors.

---

## 11. Try This Today

Practise on a free local cluster in about 45 minutes using kind or minikube.

- **Create a cluster:** run `kind create cluster` and apply the Deployment and PodDisruptionBudget above with an image you have, such as `nginx`, changing the probe paths to `/` and the port to 80.
- **Watch:** run `kubectl get pods -w` in one terminal.
- **Break it:** delete one pod with `kubectl delete pod` and time how long the replacement takes to become ready.
- **Write a mini FMEA:** pick one service you know and fill five rows: component, failure mode, user impact, detection, mitigation.

---

## 12. Key Takeaways

- Reliability engineering designs systems to meet an SLO by planning for failure, not hoping it never comes.
- Availability multiplies in series, so one weak component drags down the whole chain; redundancy across zones fixes it.
- A failure mode table finds risks before users do, and slow dependencies deserve as much attention as dead ones.
- Timeouts, capped retries with jitter and circuit breakers let a service degrade gently.
- Test every protection with drains, failovers and game days, with clear stop conditions.
- Next up is **Error Budget**, which shows how to calculate the budget an SLO gives you, track how fast it burns and use it to decide when to ship.
