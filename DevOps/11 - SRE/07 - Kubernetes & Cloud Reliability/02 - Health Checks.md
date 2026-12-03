# Health Checks

*SRE › Kubernetes & Cloud Reliability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-health-checks

Kartik was an SRE at a movie ticketing company in Mumbai. The booking API ran as 24 pods on GKE, and on the Friday a big film opened, bookings jumped to six times a normal day. At 11:20 AM, a background worker that managed seat locks deadlocked inside one pod. The web server in that pod still answered, so Kubernetes showed it as *Running*. But every booking that landed there hung for 30 seconds and failed. For 35 minutes, one request in 24 went into a black hole, and about 3,800 people lost the seats they had picked.

The quick fix felt obvious. Kartik added a liveness probe that checked the database, so a broken pod would restart. Ten days later, Cloud SQL did a maintenance failover that took about 40 seconds. Every one of the 24 pods failed its liveness check at the same moment, and the kubelet restarted all of them. Each new pod spent 20 seconds loading seat maps from the seat service, which buckled under 24 pods asking at once. A 40 second database blip became a 9 minute outage.

Two incidents, two opposite mistakes. One pod was broken and nothing noticed. Then everything was fine and the probes killed it all. This lesson is about getting health checks right: what each probe is for, what it should and should not check, and how to tune it.

![Map of this topic. At the top is Health Checks. Below it are six parts: three probes, startup, liveness and readiness. How the kubelet probes, periods and thresholds. Good endpoints, what to check and what not. The manifest, timings that make sense. Failover replayed, Kartik's booking rush. And interview questions, what they really ask.](../images/sre-health-checks/1796026990922-424046738.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Health Checks Are

> 💡 **In one line**
> 
> A health check is a small, regular test that tells the platform whether an instance should be restarted, should receive traffic, or is still starting, so recovery happens automatically instead of by a human.

In Kubernetes, health checks are called **probes**, and the **kubelet** on each node runs them against every container. Outside the cluster, load balancers do the same job with their own checks, such as target group health checks on an AWS Application Load Balancer or health checks on a Google Cloud load balancer.

Without probes, Kubernetes knows only one thing: whether the main process is alive. That is exactly why Kartik's deadlocked pod looked fine. A process can be alive and completely useless.

> Running is a fact about a process. Healthy is a fact about whether users can be served.

---

## 2. The Three Probes

| Probe | Question it answers | When it fails | Typical endpoint |
|---|---|---|---|
| Startup | Has the app finished starting? | Container is restarted after the full budget runs out | /livez or a start check |
| Liveness | Is this container stuck beyond repair? | kubelet kills and restarts the container | /livez |
| Readiness | Can this pod serve traffic right now? | Pod is removed from Service endpoints, not restarted | /readyz |
| Load balancer check | Should the LB send traffic to this target? | Target marked unhealthy, traffic goes elsewhere | Often the same /readyz |

Each probe can use one of four mechanisms:

- **httpGet:** succeeds on any status from 200 to 399. The most common choice for web services.
- **tcpSocket:** succeeds if a TCP connection opens. Useful for databases or services without HTTP.
- **exec:** runs a command inside the container and succeeds on exit code 0. Costs more, since it starts a process every time.
- **grpc:** uses the standard gRPC health checking protocol, built into Kubernetes and stable since version 1.27.

Kubernetes eats its own cooking here. The API server itself exposes `/livez` and `/readyz` endpoints, which is where those common names come from.

---

## 3. How the kubelet Runs a Probe

![Probe lifecycle in two rows. Top row, left to right: the container starts and the app loads seat maps. Then the startup probe, in yellow, runs while the other probes wait. Then both probes begin, every few seconds. From there, two outcomes in the bottom row: readiness fails, in yellow, and the pod leaves the Service. Liveness fails, in black, and the kubelet restarts the container.](../images/sre-health-checks/1796026991627-825241478.png)

*Readiness controls traffic. Liveness controls restarts. Startup protects slow boots from both.*

Every probe shares the same timing fields. Learn the defaults, because they bite people who never set them.

| Field | Default | What it means |
|---|---|---|
| initialDelaySeconds | 0 | Wait before the first check. A startup probe is usually a better tool |
| periodSeconds | 10 | How often the check runs |
| timeoutSeconds | 1 | How long to wait for an answer before counting a failure |
| failureThreshold | 3 | Consecutive failures before acting |
| successThreshold | 1 | Consecutive successes to count as healthy again. Must be 1 for liveness and startup |

The time before action is roughly `failureThreshold x periodSeconds`. With defaults, a liveness probe restarts a container after about 30 seconds of failures. A startup probe with `periodSeconds: 5` and `failureThreshold: 30` gives the app up to 150 seconds to boot before it is restarted.

> **Note**
> 
> The default `timeoutSeconds` of 1 second is a classic trap. Under heavy load, a healthy app can take 1.2 seconds to answer, and the probe calls that a failure. Set it to 2 or 3 seconds for busy services.

---

## 4. Writing Good Health Endpoints

The hardest part is not the YAML. It is deciding what each endpoint checks. Kartik now asks one question before adding any check.

![Decision flow for any health check. First question in yellow: would a restart fix it, for example a deadlock or a stuck worker. If yes, it belongs in the liveness probe, in black, and the kubelet restarts the container. If no, the second question in yellow: is it only this pod, for example warming up or draining. If yes, it belongs in the readiness probe, and the pod leaves the Service. If no, because it is shared like the database being down for all pods, the answer in grey is to alert and degrade, not to probe.](../images/sre-health-checks/1796026992247-610704796.png)

*Put a check in the probe whose action actually fixes the problem.*

Here is the booking API in Python with FastAPI. `/livez` fails only if the seat lock worker has stopped ticking, which a restart truly fixes. `/readyz` fails while the pod is shutting down or if its seat map cache is over 10 minutes old. Neither one calls the database.

```python
import asyncio
import time
from contextlib import asynccontextmanager

from fastapi import FastAPI, Response

state = {"draining": False, "worker_tick": time.monotonic(), "maps_loaded_at": 0.0}


async def load_seat_maps():
    await asyncio.sleep(20)
    state["maps_loaded_at"] = time.monotonic()


async def seat_lock_worker():
    while True:
        state["worker_tick"] = time.monotonic()
        await asyncio.sleep(1)


@asynccontextmanager
async def lifespan(app: FastAPI):
    await load_seat_maps()
    worker = asyncio.create_task(seat_lock_worker())
    yield
    state["draining"] = True
    worker.cancel()


app = FastAPI(lifespan=lifespan)


@app.get("/livez")
async def livez(response: Response):
    if time.monotonic() - state["worker_tick"] > 30:
        response.status_code = 500
        return {"status": "seat lock worker stuck"}
    return {"status": "ok"}


@app.get("/readyz")
async def readyz(response: Response):
    stale = time.monotonic() - state["maps_loaded_at"] > 600
    if state["draining"] or stale:
        response.status_code = 503
        return {"status": "not ready"}
    return {"status": "ready"}

```

*app.py: liveness checks something a restart fixes; readiness checks only this pod's own state.*

- **load_seat_maps before yield:** the server does not accept connections until the cache is loaded, so the startup probe simply fails until the app is truly up.
- **worker_tick:** the worker writes a timestamp every second. If it stops for 30 seconds, the worker is stuck and a restart is the right fix.
- **draining:** set during shutdown, so the pod stops getting new requests while it finishes old ones.

If the database goes down, the booking handlers return a fast 503 with a friendly retry message, and a separate alert on database errors pages the on call engineer. Restarting 24 healthy pods would not bring the database back.

---

## 5. The Manifest With All Three Probes

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking-api
  namespace: booking
spec:
  replicas: 24
  selector:
    matchLabels:
      app: booking-api
  template:
    metadata:
      labels:
        app: booking-api
    spec:
      containers:
        - name: api
          image: asia-south1-docker.pkg.dev/tickets-prod/apps/booking-api:4.2.0
          ports:
            - name: http
              containerPort: 8000
          startupProbe:
            httpGet:
              path: /livez
              port: http
            periodSeconds: 5
            failureThreshold: 30
          livenessProbe:
            httpGet:
              path: /livez
              port: http
            periodSeconds: 10
            timeoutSeconds: 2
            failureThreshold: 3
          readinessProbe:
            httpGet:
              path: /readyz
              port: http
            periodSeconds: 5
            timeoutSeconds: 2
            failureThreshold: 2
```

*booking-api Deployment with startup, liveness and readiness probes on a named port.*

- **startupProbe:** up to 30 x 5 = 150 seconds to boot. Liveness and readiness are switched off until it succeeds once.
- **livenessProbe:** three failures 10 seconds apart, so about 30 seconds of a truly stuck worker before a restart.
- **readinessProbe:** two failures 5 seconds apart, so a pod leaves the Service in about 10 seconds.
- **port: http:** points at the named container port, so changing the port number later needs only one edit.

---

## 6. Reading Probe Failures

When probes act, the evidence is in pod status and events. On Kartik's GKE cluster the output looks like this; your names will differ.

```bash
kubectl get pods -n booking -l app=booking-api
kubectl describe pod booking-api-7f9c6d8b4d-4kz8p -n booking | tail -5
```

```plaintext
NAME                           READY   STATUS    RESTARTS      AGE
booking-api-7f9c6d8b4d-4kz8p   1/1     Running   1 (41s ago)   3h12m
booking-api-7f9c6d8b4d-9tqwn   0/1     Running   0             3h12m
booking-api-7f9c6d8b4d-x2lmd   1/1     Running   0             3h12m
Events:
  Type     Reason     Age                From     Message
  ----     ------     ----               ----     -------
  Warning  Unhealthy  71s (x3 over 91s)  kubelet  Liveness probe failed: HTTP probe failed with statuscode: 500
  Normal   Killing    71s                kubelet  Container api failed liveness probe, will be restarted
```

- **RESTARTS 1 (41s ago):** liveness did its job on the first pod.
- **READY 0/1 with STATUS Running:** the second pod is alive but failing readiness, so it gets no traffic.

To test an endpoint yourself, forward a port and call it.

```bash
kubectl port-forward deploy/booking-api 8000:8000 -n booking &
curl -s -o /dev/null -w '%{http_code}\n' localhost:8000/livez
curl -s -o /dev/null -w '%{http_code}\n' localhost:8000/readyz
```

```plaintext
200
200
```

---

## 7. Kartik's Failover, Replayed

Three months later, Cloud SQL failed over again during an evening rush. This time the probes were designed properly.

1. **Database blinks:** writes fail for about 40 seconds while the standby takes over.
2. **Probes stay green:** `/livez` and `/readyz` never touch the database, so no pod restarts and none leaves the Service.
3. **App degrades:** seat browsing works from the cache, and booking calls return a fast 503 with a retry button.
4. **Alert fires:** the database error rate alert pages Kartik, who watches the failover finish.
5. **Recovery:** connections reconnect and bookings flow again 45 seconds after the start, with zero restarts.

> 💡 **What changed**
> 
> The probes stopped asking questions that a restart could not answer. Liveness now checks only what a restart fixes, readiness checks only this pod, and shared failures go to an alert and a graceful fallback.

---

## 8. Common Myths

**✅ Pros**

- Reality: a liveness probe should check only things a restart fixes; deep checks belong elsewhere.
- Reality: a failing readiness probe never restarts anything; it only stops traffic.
- Reality: a startup probe is the clean way to protect slow boots without delaying liveness forever.
- Reality: a probe that has never failed in testing may simply be checking nothing useful.

**❌ Cons**

- Myth: the deeper the liveness check, the safer the service.
- Myth: readiness failures restart the pod.
- Myth: a big initialDelaySeconds is the best fix for slow starting apps.
- Myth: once probes are added, the health problem is solved.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Database check in liveness | A shared outage restarts every pod at once | Keep liveness local; alert on the database |
| Same endpoint for liveness and readiness | A busy pod gets killed instead of rested | Separate /livez and /readyz |
| Leaving timeoutSeconds at 1 | Slow but healthy pods fail under peak load | Use 2 to 3 seconds for busy services |
| No startup probe on a slow app | Liveness kills the app before it finishes booting | Add a startupProbe with a real boot budget |
| Heavy work inside the probe | Probes add load and time out together | Return cached state in milliseconds |

---

## 10. Interview Questions on This Topic

Probe design is a favourite SRE interview topic because it reveals whether someone has lived through cascading failures.

| Question | What a strong answer includes |
|---|---|
| Liveness vs readiness? | Liveness restarts the container, readiness only removes it from endpoints |
| Why a startup probe? | Slow boots, disables other probes until first success, budget is threshold x period |
| Should liveness check the database? | No, a shared outage would restart every pod and cause a cascade |
| Pod shows 0/1 Running. Meaning? | Process alive but readiness failing, so no traffic; check events and /readyz |
| How long until a restart? | Roughly failureThreshold x periodSeconds plus the timeout |

#### A weak answer and a strong one

> Liveness checks if the app is alive and readiness checks if it is ready. I point both at a health endpoint that checks the database.

> Liveness answers whether a restart would help, so it checks only local things like a stuck worker. Readiness answers whether this pod should get traffic, such as during warm up or draining. I keep shared dependencies like the database out of both, because a 40 second failover once restarted all 24 of our pods and turned into a 9 minute outage. Slow apps also get a startup probe with a clear boot budget.

The strong answer separates the actions behind each probe, explains the cascading failure risk, and backs it with a real incident.

---

## 11. Try This Today

Use a free local cluster with kind or minikube and watch both probes act.

- **Run the app:** deploy the booking manifest with any small HTTP image you have, pointing probes at paths that exist.
- **Break readiness:** change the readiness path to one that returns 404 and apply. Watch `kubectl get pods -w` show `0/1 Running` with no restarts.
- **Break liveness:** do the same for liveness and watch the RESTARTS column climb, then reach CrashLoopBackOff.
- **Read the evidence:** run `kubectl describe pod` and find the Unhealthy and Killing events.
- **Time it:** note how long each action took and compare it with failureThreshold x periodSeconds.

---

## 12. Key Takeaways

- A process can be Running and still useless; probes tell Kubernetes the difference.
- Liveness restarts containers, readiness controls traffic, and startup protects slow boots.
- Check only what the probe's action can fix: local problems in liveness, this pod's state in readiness.
- Keep shared dependencies like the database out of probes, or one outage restarts everything.
- Know the defaults: period 10 s, timeout 1 s, threshold 3, and tune them for real load.
- Next up is **Rolling Updates**, which shows how readiness probes let Kubernetes replace pods a few at a time without dropping users.
