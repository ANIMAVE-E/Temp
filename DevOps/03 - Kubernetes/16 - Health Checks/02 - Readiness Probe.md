# Readiness Probe

*Kubernetes › Health Checks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-readiness-probe

Esha was the DevOps engineer at a food delivery startup in Bengaluru. The orders API was a Node.js service with eight Pods on GKE. Every time it started, it spent about 25 seconds loading restaurant menus into memory and opening database and Redis connections. Kubernetes did not know that. As soon as a new container started, the Service began sending it real orders.

One Thursday a small fix went out at 1:05 PM, right in the lunch rush. For about two minutes, a share of requests landed on Pods that were still warming up, and customers saw 503 errors at checkout. About 2,300 order attempts failed. The week after, a release with a wrong Redis hostname rolled through all eight Pods, because Kubernetes thought each new Pod was fine the moment it started. That was a six minute full outage. Both incidents had the same missing piece: a readiness probe.

![Map of this topic. A black header node, Readiness Probe, points to six parts. Alive but not ready: warming up, busy. Rolling updates: bad versions stop early. How traffic follows it: via EndpointSlices. Esha's lunch deploy: 2,300 failed orders. Readiness vs liveness: remove, not restart. Interview questions: what they really ask.](../images/kubernetes-readiness-probe/1796029509395-591135113.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Readiness Probe Actually Is

> 💡 **In one line**
> 
> A readiness probe is a regular check that the kubelet runs against a container to decide whether the Pod should receive traffic, and when it fails the Pod is taken out of its Services until it passes again, without being restarted.

It lives in the container spec under `readinessProbe` and uses the same four types as a liveness probe: `httpGet`, `tcpSocket`, `exec` and `grpc`. The difference is what happens on failure. Liveness restarts the container. Readiness only says **do not send me requests right now**.

Without a readiness probe, Kubernetes treats a container as ready the moment it starts. For an app that needs 25 seconds to warm up, that is 25 seconds of failed requests on every deploy, every scale up and every restart.

---

## 2. Alive but Not Ready

A process can be perfectly healthy and still be a bad place to send a request. Common cases:

- **Warming up:** loading caches, running migration checks, opening connection pools. Esha's 25 seconds of menu loading.
- **Temporarily overloaded:** a Pod with a full request queue can report not ready and shed load for a few seconds.
- **Missing something it needs:** a wrong config or an unreachable Redis means this Pod cannot do its job.
- **Shutting down:** an app that has received SIGTERM can fail readiness so no new requests arrive while it finishes old ones.

In all of these, restarting the container would not help and might make things worse. Taking the Pod out of rotation is exactly right.

---

## 3. How Readiness Controls Traffic

![How a readiness result reaches traffic, in two rows. Top row: the kubelet calls GET /readyz every 5 seconds, which sets the Pod Ready condition to true or false, highlighted in yellow, which the EndpointSlice records as the endpoint's ready flag. Second row: kube-proxy and Ingress controllers read only ready endpoints, so traffic, shown in black, goes only to ready Pods.](../images/kubernetes-readiness-probe/1796029510493-407737780.png)

*The probe never talks to the load balancer. It changes the Pod's Ready condition, and everything that routes traffic reads that.*

A Pod is Ready only when every container in it passes its readiness probe. The EndpointSlice controller copies that into the `ready` condition of the Pod's endpoint. kube-proxy programs node rules only for ready endpoints, and most Ingress controllers and cloud load balancers that target Pods directly follow the same signal.

Here is Esha's Deployment with both probes and a safe rollout strategy.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
spec:
  replicas: 8
  minReadySeconds: 10
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 2
      maxUnavailable: 0
  selector:
    matchLabels:
      app: orders-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      containers:
        - name: orders-api
          image: asia-south1-docker.pkg.dev/example-project/apps/orders-api:5.2.0
          ports:
            - containerPort: 3000
          readinessProbe:
            httpGet:
              path: /readyz
              port: 3000
            periodSeconds: 5
            timeoutSeconds: 2
            successThreshold: 1
            failureThreshold: 3
          livenessProbe:
            httpGet:
              path: /livez
              port: 3000
            initialDelaySeconds: 30
            periodSeconds: 10
            timeoutSeconds: 2
```

*Readiness runs every 5 seconds for the whole life of the container, not just at startup.*

- **periodSeconds: 5:** readiness can run more often than liveness, because a failure only removes traffic.
- **successThreshold:** unlike liveness, it can be more than 1, so a flapping Pod must pass several times before it gets traffic back.
- **minReadySeconds: 10:** a new Pod must stay Ready for 10 seconds before the Deployment counts it as available.
- **maxUnavailable: 0 and maxSurge: 2:** never drop below 8 serving Pods during a rollout; add at most 2 extra at a time.

---

## 4. Readiness vs Liveness

|  | Readiness probe | Liveness probe |
|---|---|---|
| Question it answers | Should this Pod get traffic now? | Is this container stuck beyond repair? |
| On failure | Removed from Service endpoints | Container killed and restarted |
| Runs when | For the whole life of the container | For the whole life of the container |
| successThreshold | Can be more than 1 | Must be 1 |
| Effect on rollouts | New Pods must be Ready before old ones go | None directly |
| Shows up as | READY 0/1 in kubectl get pods | RESTARTS going up |

A good rule: readiness may look at things the Pod needs to serve requests. Liveness should only look at the process itself. The two probes usually point at different endpoints, such as `/readyz` and `/livez`.

---

## 5. Watching Readiness on a Live Cluster

This is what Esha saw during the bad Redis release once readiness was in place. The output is from `kubectl` 1.33 against GKE; names and ages will differ on your cluster.

```bash
kubectl get pods -l app=orders-api
```

```plaintext
NAME                          READY   STATUS    RESTARTS   AGE
orders-api-6d5f7c8b9-2hxkq    1/1     Running   0          2d4h
orders-api-6d5f7c8b9-5mnrw    1/1     Running   0          2d4h
orders-api-6d5f7c8b9-9tq7d    1/1     Running   0          2d4h
orders-api-7f9b6d4c8-qm8zt    0/1     Running   0          3m4s
orders-api-7f9b6d4c8-x4vnl    0/1     Running   0          3m4s
```

The new Pods are *Running* but show *0/1* ready, and RESTARTS stays at 0. That combination means readiness is failing and liveness is fine. The events say why.

```bash
kubectl describe pod orders-api-7f9b6d4c8-qm8zt | tail -1
```

```plaintext
  Warning  Unhealthy  4s (x36 over 3m)  kubelet  Readiness probe failed: HTTP probe failed with statuscode: 503
```

To confirm what the Service sees, read the ready flag on each endpoint in the EndpointSlice.

```bash
kubectl get endpointslices -l kubernetes.io/service-name=orders-api \
  -o jsonpath='{range .items[*].endpoints[*]}{.targetRef.name}{"\t"}{.conditions.ready}{"\n"}{end}'
```

```plaintext
orders-api-6d5f7c8b9-2hxkq	true
orders-api-6d5f7c8b9-5mnrw	true
orders-api-6d5f7c8b9-9tq7d	true
orders-api-7f9b6d4c8-qm8zt	false
orders-api-7f9b6d4c8-x4vnl	false
```

> **Note**
> 
> The old Endpoints object is deprecated since Kubernetes 1.33, and kubectl get endpoints now prints a warning. Use EndpointSlices when you debug Service traffic.

---

## 6. Readiness and Rolling Updates

Readiness is also the safety catch for deployments. A Deployment only removes an old Pod when a new one becomes available, and available means Ready for at least `minReadySeconds`.

![Rolling update decision from top to bottom. A new Pod starts with version 5.2.0, then a yellow readiness check asks whether /readyz passes. If yes, the Pod is marked Ready and one old Pod is removed, and this repeats until all 8 Pods are updated, shown in black. If no, the rollout stalls in grey while old Pods keep serving, and the black end step is kubectl rollout undo with no customer impact.](../images/kubernetes-readiness-probe/1796029511244-211839054.png)

*A failing readiness probe turns a bad release into a stalled rollout instead of an outage.*

```bash
kubectl rollout status deployment/orders-api --timeout=5m
```

```plaintext
Waiting for deployment "orders-api" rollout to finish: 2 out of 8 new replicas have been updated...
error: timed out waiting for the condition
```

With `maxSurge: 2` and `maxUnavailable: 0`, only two new Pods were created and all eight old Pods kept serving orders. If nobody acts, the Deployment reports `ProgressDeadlineExceeded` after `progressDeadlineSeconds` (600 by default), which a CI pipeline can catch. Esha simply ran `kubectl rollout undo deployment/orders-api`.

---

## 7. Esha's Deploy, Done Properly

The app needed honest endpoints first. Here is the same pattern in a small Python service: `/readyz` returns 503 until warm up finishes, and again once SIGTERM arrives, so the Pod leaves the Service before it stops.

```python
import os
import signal
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

state = {"warm": False, "stopping": False}


def warm_up():
    time.sleep(25)
    state["warm"] = True


def on_sigterm(signum, frame):
    state["stopping"] = True
    threading.Timer(10, lambda: os._exit(0)).start()


class Health(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/livez":
            code = 200
        elif self.path == "/readyz":
            ready = state["warm"] and not state["stopping"]
            code = 200 if ready else 503
        else:
            code = 404
        self.send_response(code)
        self.end_headers()


signal.signal(signal.SIGTERM, on_sigterm)
threading.Thread(target=warm_up, daemon=True).start()
ThreadingHTTPServer(("0.0.0.0", 3000), Health).serve_forever()
```

*/livez stays simple. /readyz reflects warm up and shutdown. After SIGTERM the app keeps serving for 10 seconds, then exits.*

1. **Add /readyz:** return 200 only after menus are loaded and the Redis and database pools are open.
2. **Add the probe:** `periodSeconds: 5`, `timeoutSeconds: 2`, pointed at `/readyz`.
3. **Protect capacity:** `maxUnavailable: 0`, `maxSurge: 2` and `minReadySeconds: 10`.
4. **Gate the pipeline:** CI runs `kubectl rollout status` with a timeout and runs `rollout undo` if it fails.
5. **Drain on shutdown:** readiness fails after SIGTERM, so in flight orders finish while new ones go elsewhere.

The next lunch time deploy went out at 1:10 PM on purpose, as a test. Zero 503 errors. A week later a release with a broken environment variable stalled at two unready Pods, CI rolled it back in four minutes, and customers never noticed.

> 💡 **What Esha tells new joiners**
> 
> Running means the process exists. Ready means it can serve. Kubernetes only knows the difference if you give it a readiness probe, and every Deployment that takes traffic should have one.

---

## 8. Common Myths

**✅ Pros**

- Reality: readiness runs for the whole life of the container, not only at startup.
- Reality: a failing readiness probe never restarts anything.
- Reality: without a probe, a container counts as ready the moment it starts.
- Reality: readiness also protects rollouts, not just live traffic.

**❌ Cons**

- Myth: readiness is only checked once, when the Pod starts.
- Myth: if readiness keeps failing, Kubernetes restarts the container.
- Myth: Kubernetes waits for the app to be ready even without a probe.
- Myth: readiness only matters for Services, not for Deployments.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No readiness probe at all | Requests hit warming Pods on every deploy | Add /readyz that passes only when the app can serve |
| Same endpoint for readiness and liveness | A dependency blip triggers restarts, not just removal | Separate /readyz and /livez |
| Readiness checks a shared dependency strictly | Redis blinks, every Pod goes unready, the Service has zero endpoints | Fail readiness only when this Pod truly cannot serve |
| maxUnavailable left at 25 percent | A bad rollout still takes 2 of 8 Pods away | Use maxUnavailable 0 with a small maxSurge for critical APIs |
| Ignoring READY 0/1 | Capacity is quietly lower than you think | Alert when ready replicas stay below desired |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does a readiness probe do? | Controls whether the Pod is in Service endpoints; failure removes traffic, no restart |
| Readiness vs liveness? | Remove from traffic vs restart container; different endpoints; successThreshold rules |
| How does readiness affect a rolling update? | Old Pods go only when new ones are Ready for minReadySeconds; a bad version stalls |
| Pods show Running but 0/1 READY. What next? | describe for Unhealthy events, check the endpoint, check config and dependencies |
| Should readiness check the database? | Carefully: a shared dependency failing can empty the Service; know the trade off |

#### A weak answer and a strong one

> A readiness probe checks if the Pod is ready, and if it is not, Kubernetes does not use it.

> The kubelet runs the readiness probe for the whole life of the container and sets the Pod's Ready condition. The EndpointSlice marks the endpoint not ready, so kube-proxy and the Ingress stop sending it traffic, and nothing restarts. It also gates rolling updates: with maxUnavailable 0 a bad release stalls at the first new Pods. That turned a six minute outage into a quiet rollback for us.

The strong answer traces the full path from probe to traffic and connects it to rollouts, which is where most interviewers take the follow up.

---

## 11. Try This Today

Do this free on kind or minikube in about 20 minutes.

- **Deploy:** create a Deployment of 3 nginx Pods with a readiness probe on `httpGet` path `/ready.html`, port 80, plus a ClusterIP Service.
- **Watch it fail:** the file does not exist, so `kubectl get pods` shows *0/1* and the EndpointSlice command from Section 5 prints `false` for all three.
- **Make one ready:** run `kubectl exec` into one Pod and `touch /usr/share/nginx/html/ready.html`. Within seconds that Pod alone turns `true`.
- **Stall a rollout:** set `maxUnavailable: 0`, change the image tag, and watch `kubectl rollout status` wait while the old Pods keep serving.

---

## 12. Key Takeaways

- A readiness probe decides whether a Pod gets traffic; failing it removes the Pod from Service endpoints without a restart.
- It runs for the whole life of the container, so it handles warm up, overload and graceful shutdown.
- The Pod Ready condition flows into EndpointSlices, which kube-proxy and Ingress controllers follow.
- Rolling updates wait for new Pods to be Ready, so a broken release stalls instead of taking the service down.
- Keep readiness and liveness on separate endpoints, and be careful when readiness depends on a shared dependency.
- Next up is **Startup Probe**, which gives slow starting apps time to boot before liveness and readiness checks begin.
