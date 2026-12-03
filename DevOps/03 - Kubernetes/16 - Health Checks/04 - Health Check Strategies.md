# Health Check Strategies

*Kubernetes › Health Checks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-health-check-strategies

Samar was a platform engineer at a food delivery startup in Hyderabad. The `order-service` ran 60 replicas on an AKS cluster in Central India and handled around 1,800 orders a minute at dinner time. Its health check was one endpoint, `/health`, used for both liveness and readiness. It pinged PostgreSQL, Redis and the payment gateway, and returned 500 if any of them failed. It looked thorough.

On a Saturday at 8:40 PM, Azure patched the Redis cache and it failed over to its replica. Redis returned errors for about 20 seconds. Every one of the 60 Pods saw Redis fail, returned 500 on `/health`, failed liveness three times in 15 seconds, and got restarted by the kubelet at almost the same moment. The cold JVMs then took 70 seconds each to boot, and the Pods that came up first collapsed under the full dinner load.

Redis was healthy again after 20 seconds. The order service was down for 12 minutes. Roughly 21,000 orders were lost or delayed, and support tickets kept coming in till midnight. In the postmortem the CTO asked one question: "Why did a 20 second blip in Redis restart our entire fleet?" The honest answer was that nobody had designed the health checks. They had just been added.

![Map of this topic. A black header node, Health Check Strategies, points to a dashed box with six parts. Three questions: booted, stuck, ready. Probe timing: period and threshold. Shallow or deep, what each checks. Clean shutdown with preStop and grace period. The cascade trap, a restart storm. And interview questions, what they really ask.](../images/kubernetes-health-check-strategies/1796029304366-75274566.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Health Check Strategy Is

> 💡 **In one line**
> 
> A health check strategy is a deliberate plan for which probes a container gets, what each probe's endpoint actually checks, and how fast each one reacts, so that Kubernetes restarts only what a restart can fix and sends traffic only where it can be served.

You have met the three probes one by one. A strategy is about using them together. Each probe answers a different question, and each failure triggers a different action. When one endpoint answers all three questions, every kind of trouble gets the same response, usually the most destructive one.

| Probe | Question it answers | What Kubernetes does on failure |
|---|---|---|
| Startup | Has the app finished booting? | Kills the container if the budget runs out |
| Liveness | Is this process stuck in a way only a restart fixes? | Kills and restarts the container |
| Readiness | Can this Pod serve requests right now? | Removes the Pod from Service endpoints, no restart |

---

## 2. The Cascade Trap

Here is exactly how Samar's outage unfolded. Each step was the probe doing precisely what it was told.

![Cascade failure in two rows. Top row: a Redis failover causes 20 seconds of errors. The /health endpoint checks Redis, so every Pod returns 500. Liveness fails 3 times in 15 seconds, highlighted in yellow. Bottom row: the kubelet restarts all 60 Pods, leaving cold JVMs and no capacity, also in yellow. The result, in black, is a 12 minute outage even though Redis was back in 20 seconds.](../images/kubernetes-health-check-strategies/1796029305814-780665991.png)

*A shared dependency inside a liveness check turns one small blip into a fleet wide restart.*

This was the old spec. The same endpoint, a 1 second timeout and a 15 second window.

```yaml
livenessProbe:
  httpGet:
    path: /health
    port: 8080
  periodSeconds: 5
  timeoutSeconds: 1
  failureThreshold: 3
readinessProbe:
  httpGet:
    path: /health
    port: 8080
  periodSeconds: 5
```

During the incident, `kubectl get pods` on the cluster looked like this; names are shortened here.

```bash
kubectl get pods -n orders -l app=order-service
```

```plaintext
NAME                            READY   STATUS             RESTARTS      AGE
order-service-6c8d9f7b4-2kq8m   0/1     Running            1 (48s ago)   3d2h
order-service-6c8d9f7b4-5xw7n   0/1     Running            1 (47s ago)   3d2h
order-service-6c8d9f7b4-9pl4d   0/1     CrashLoopBackOff   2 (12s ago)   3d2h
order-service-6c8d9f7b4-b7rtz   0/1     Running            1 (48s ago)   3d2h
```

Restarting a Pod cannot fix Redis. Restarting all of them at once only removed the capacity the service needed to recover.

---

## 3. Shallow Versus Deep Checks

The fix starts with what each endpoint checks. A **shallow** check looks only inside the process. A **deep** check reaches out to databases, caches and other services.

- **Liveness: shallow, always:** check only things a restart can fix: a deadlocked worker thread, a stuck event loop, a corrupted in memory state. Never a shared database, cache or downstream API.
- **Readiness: local and careful:** check things that make this one Pod unable to serve, such as a cache still warming or a full connection pool. Be careful with shared dependencies: if the database is down for everyone, marking all 60 Pods unready leaves the Service with zero endpoints, and users get connection errors instead of a clear error page.
- **Startup: same as liveness:** usually the liveness endpoint with a longer budget, so a slow boot is not mistaken for a hang.
- **Full end to end checks:** belong in external synthetic monitoring, not in a probe that can restart containers.

![Strategy map. A black node, the order-service container where the kubelet runs three probes, points to three probes. Startup asks has it booted, and uses /livez with a 2 minute budget, then hands over. Liveness, highlighted in yellow, asks is it stuck, and uses /livez checking its own process only, where failure means a restart. Readiness asks can it serve now, and uses /readyz with local checks, where failure means no traffic.](../images/kubernetes-health-check-strategies/1796029305021-182621276.png)

*Two endpoints, three probes. Each failure leads to the action that can actually help.*

---

## 4. Building the Endpoints

Samar's team split `/health` into `/livez` and `/readyz`. The same pattern in a small Python FastAPI service looks like this. Liveness checks that a background worker is still ticking. Readiness waits for the cache to warm.

```python
import threading
import time

from fastapi import FastAPI, Response

app = FastAPI()
state = {"warm": False, "last_tick": time.monotonic()}


def warm_cache():
    time.sleep(20)
    state["warm"] = True


def worker_loop():
    while True:
        state["last_tick"] = time.monotonic()
        time.sleep(1)


threading.Thread(target=warm_cache, daemon=True).start()
threading.Thread(target=worker_loop, daemon=True).start()


@app.get("/livez")
def livez(response: Response):
    if time.monotonic() - state["last_tick"] > 30:
        response.status_code = 500
        return {"status": "worker stuck"}
    return {"status": "ok"}


@app.get("/readyz")
def readyz(response: Response):
    if not state["warm"]:
        response.status_code = 503
        return {"status": "warming cache"}
    return {"status": "ready"}
```

*Neither endpoint calls Redis or PostgreSQL. Each answers in microseconds.*

Probe endpoints should be cheap. The kubelet calls them every few seconds on every Pod, so 60 Pods with three probes is dozens of calls a second. An endpoint that runs a SQL query each time adds real load to the database.

---

## 5. Timing That Fits Each Probe

The second half of a strategy is timing. A probe that reacts in 15 seconds with a 1 second timeout will fire during a long garbage collection pause or a CPU throttled minute.

| Setting | Startup | Liveness | Readiness |
|---|---|---|---|
| periodSeconds | 5 | 10 | 5 |
| timeoutSeconds | 1 to 3 | 3, never the 1 second default for a JVM | 2 |
| failureThreshold | High, covers the slowest boot | 3, about 30 seconds to act | 2, reacts in about 10 seconds |
| Endpoint | /livez | /livez | /readyz |
| Tuning goal | Patient | Conservative, restarts are expensive | Quick, removing traffic is cheap |

The rule of thumb: **readiness should react faster than liveness**. Taking a Pod out of rotation for a few seconds is cheap and reversible. A restart throws away warm caches and open connections.

---

## 6. The Final Spec and Clean Shutdown

This is the Deployment Samar shipped two weeks after the incident. It also handles the other end of a Pod's life: shutdown.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service
  namespace: orders
spec:
  replicas: 60
  selector:
    matchLabels:
      app: order-service
  template:
    metadata:
      labels:
        app: order-service
    spec:
      terminationGracePeriodSeconds: 45
      containers:
        - name: app
          image: registry.example.com/orders/order-service:5.2.0
          ports:
            - name: http
              containerPort: 8080
          startupProbe:
            httpGet:
              path: /livez
              port: http
            periodSeconds: 5
            failureThreshold: 24
          livenessProbe:
            httpGet:
              path: /livez
              port: http
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3
          readinessProbe:
            httpGet:
              path: /readyz
              port: http
            periodSeconds: 5
            timeoutSeconds: 2
            failureThreshold: 2
          lifecycle:
            preStop:
              sleep:
                seconds: 10
```

- **startupProbe:** 5 × 24 = 120 seconds to boot, enough for the 70 second cold start with margin.
- **livenessProbe:** shallow `/livez`, a 3 second timeout, about 30 seconds before a restart.
- **readinessProbe:** `/readyz`, out of rotation after about 10 seconds of failures.
- **preStop sleep:** when a Pod is deleted, Kubernetes removes it from Service endpoints, but kube-proxy and ingress controllers pick that up a few seconds later. The 10 second sleep keeps the app serving during that gap. The `sleep` action is enabled by default since Kubernetes 1.30; on older clusters use an exec `sleep` command.
- **terminationGracePeriodSeconds: 45:** covers the 10 second sleep plus time to finish in flight orders after SIGTERM.

After the rollout, Samar checked that the whole fleet was ready:

```bash
kubectl get pods -n orders -l app=order-service --no-headers | awk '{print $2}' | sort | uniq -c
```

```plaintext
     60 1/1
```

---

## 7. Rolling Out a Strategy Safely

1. **List the failure modes:** for each service, write which problems a restart fixes and which it does not.
2. **Split the endpoints:** shallow `/livez`, local `/readyz`, and no shared dependency in liveness.
3. **Measure real timings:** slowest boot, worst GC pause, p99 latency of the probe endpoint under load.
4. **Set timings per probe:** patient startup, conservative liveness, quick readiness.
5. **Add shutdown handling:** preStop sleep and a grace period longer than your slowest request.
6. **Test the bad day:** in staging, block Redis with a NetworkPolicy for 60 seconds and confirm restarts stay at zero.

Samar ran that last test on a Thursday. Redis was blocked for a full minute. Orders that needed Redis returned errors, and the RESTARTS column stayed at 0 for all 60 Pods. When Redis came back, the service recovered in under 5 seconds. The next real Redis failover, a month later, caused 20 seconds of partial errors and no outage.

> 💡 **What changed**
> 
> The probes did not get smarter. Each one was given a narrower question. Liveness stopped asking about Redis, so a Redis problem could no longer cause a restart. The failure stayed the size it really was.

---

## 8. Common Myths

**✅ Pros**

- Reality: a liveness probe should check only what a restart can fix.
- Reality: separate endpoints let each probe trigger the right action.
- Reality: removing all Pods from a Service during a shared outage makes errors worse.
- Reality: a missing liveness probe is safer than a badly designed one.

**❌ Cons**

- Myth: the deeper the health check, the safer the service.
- Myth: one /health endpoint for every probe keeps things simple.
- Myth: readiness should fail whenever any dependency fails.
- Myth: every container must have all three probes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Database or cache check in liveness | A shared blip restarts every Pod | Keep liveness inside the process |
| Same endpoint for liveness and readiness | Every problem triggers a restart | Use /livez and /readyz |
| Default 1 second timeout on a JVM | GC pauses cause false failures | Measure and set 2 to 3 seconds |
| Liveness faster than readiness | Pods restart before traffic is drained | Make readiness react first |
| Heavy SQL in the probe endpoint | Probes add load to the database | Return cached state in microseconds |
| No preStop or grace period | Requests fail during every rollout | Sleep in preStop, then drain on SIGTERM |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Should liveness check the database? | No; a restart cannot fix the database and a shared failure restarts every Pod |
| Why separate liveness and readiness endpoints? | Different questions lead to different actions: restart versus remove traffic |
| What if readiness fails on all Pods? | Service has no endpoints; for shared outages prefer degraded responses |
| How do you tune probe timing? | Measure boot, GC pauses and endpoint latency; readiness quicker than liveness |
| How do you avoid errors during rollout? | Readiness, preStop sleep, SIGTERM handling and a sufficient grace period |

#### A weak answer and a strong one

> I add a /health endpoint that checks the database and all dependencies and use it for liveness and readiness so Kubernetes knows when something is wrong.

> I give each probe its own question. Liveness hits a shallow /livez that checks only the process, because a restart cannot fix a database. Readiness hits /readyz for local conditions like cache warmup, and reacts faster than liveness. A startup probe covers slow boots. At my last company one /health that checked Redis restarted 60 Pods during a 20 second failover; after splitting it, the next failover caused zero restarts.

The strong answer explains why, not just what, and ends with a failure the candidate learned from.

---

## 11. Try This Today

On a free kind or minikube cluster, watch readiness control traffic without any restart.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: web
  labels:
    app: web
spec:
  containers:
    - name: nginx
      image: nginx:1.27
      ports:
        - containerPort: 80
      readinessProbe:
        httpGet:
          path: /ready.html
          port: 80
        periodSeconds: 3
        failureThreshold: 1
      livenessProbe:
        tcpSocket:
          port: 80
        periodSeconds: 10
---
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector:
    app: web
  ports:
    - port: 80
      targetPort: 80
```

*Save as web.yaml. Readiness looks for a file that does not exist yet.*

```bash
kubectl apply -f web.yaml
kubectl exec web -- sh -c 'echo ok > /usr/share/nginx/html/ready.html'
kubectl get endpointslices -l kubernetes.io/service-name=web -o jsonpath='{.items[0].endpoints[0].conditions.ready}{"\n"}'
kubectl exec web -- rm /usr/share/nginx/html/ready.html
kubectl get pod web
```

*Create the file, check the endpoint is ready, remove the file, then look at the Pod.*

- **Observe:** the endpoint flips between `true` and `false`, the Pod goes to `0/1`, and RESTARTS stays at 0.
- **Then compare:** point the liveness probe at `/ready.html` too and remove the file again. Count the restarts.

---

## 12. Key Takeaways

- Each probe answers one question: startup for booted, liveness for stuck, readiness for able to serve.
- Liveness must stay shallow; a shared dependency inside it can restart the whole fleet at once.
- Readiness should check local conditions and react faster than liveness.
- Measure boot time, GC pauses and endpoint latency before setting timings.
- preStop sleep and a proper grace period keep rollouts free of errors.
- Next up is **Restart Policies**, which explains what the kubelet does after a container exits or a probe kills it, and how Always, OnFailure and Never differ.
