# Liveness Probe

*Kubernetes › Health Checks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-liveness-probe

Yuvan was a backend engineer at an edtech company in Hyderabad. The quiz service, a Spring Boot app on Amazon EKS with six Pods, handled a Sunday mock test for 40,000 students. At 11:14 AM one Pod hit a thread pool deadlock. The Java process stayed alive, the port stayed open and `kubectl get pods` said *Running*. But every request sent to that Pod just hung.

One request in six went to a dead end. About 6,500 students saw their answer submissions spin and time out. Nobody noticed for 38 minutes, until a support lead posted angry screenshots in Slack and an engineer deleted the Pod by hand. Kubernetes had restarted nothing, because from its point of view nothing had crashed. That afternoon Yuvan learned about liveness probes, and two weeks later learned the hard way how to write one properly.

![Map of this topic. A black header node, Liveness Probe, points to six parts. Running vs working: stuck but Running. Timing fields: period and threshold. How kubelet checks: count, then restart. What to check: Yuvan's two incidents. Four probe types: http, tcp, exec and grpc. Interview questions: what they really ask.](../images/kubernetes-liveness-probe/1796029363990-694903447.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Liveness Probe Actually Is

> 💡 **In one line**
> 
> A liveness probe is a regular health check that the kubelet runs against a container, and when the check fails several times in a row the kubelet kills that container and starts it again.

You add it to a container in the Pod spec under `livenessProbe`. The kubelet on the node runs it, not the API server and not a load balancer. It answers exactly one question: **is this process so broken that a restart is the best fix?**

Kubernetes has three probes. Liveness decides restarts. Readiness decides whether a Pod gets traffic. Startup protects slow starting apps from the other two. This topic is only about the first one; the next two topics cover the others.

---

## 2. Running Is Not the Same as Working

Without a liveness probe, Kubernetes restarts a container only when its main process exits. Many real failures do not exit:

- **Deadlocks:** two threads wait on each other forever, like Yuvan's thread pool.
- **Exhausted pools:** every database or HTTP client connection is stuck, so new requests wait forever.
- **Event loop blocked:** one heavy synchronous call freezes a Node.js app completely.
- **Broken internal state:** a cache or background worker is wedged and only a fresh start clears it.

In all of these the container stays *Running* with zero restarts. A liveness probe turns "stuck" into "failed", and Kubernetes already knows how to deal with failed.

---

## 3. How the Kubelet Runs the Check

![Liveness probe loop in two rows. Top row: the kubelet on the node, every periodSeconds, probes the container with GET /livez, highlighted in yellow, then asks whether the answer came as a 2xx or 3xx in time. If no, the second row starts: a failure is counted, and a pass resets it. When failureThreshold is hit, 3 in a row by default, highlighted in yellow, the container is restarted, shown in black, and RESTARTS goes up by one.](../images/kubernetes-liveness-probe/1796029365489-203408562.png)

*One failed check does nothing. Only several failures in a row cause a restart.*

Here is Yuvan's first working probe in a real Deployment.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quiz-api
spec:
  replicas: 6
  selector:
    matchLabels:
      app: quiz-api
  template:
    metadata:
      labels:
        app: quiz-api
    spec:
      containers:
        - name: quiz-api
          image: registry.example.com/learning/quiz-api:3.8.1
          ports:
            - containerPort: 8080
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            initialDelaySeconds: 45
            periodSeconds: 10
            timeoutSeconds: 2
            failureThreshold: 3
```

*The kubelet calls the endpoint directly on the Pod IP. It does not go through the Service.*

When the threshold is reached, the kubelet stops the container the normal way: SIGTERM, a grace period (the Pod's `terminationGracePeriodSeconds`, 30 seconds by default, or a shorter value set on the probe itself), then SIGKILL if it is still running. The container then starts again in the **same Pod**, on the same node, with the same IP. If it keeps failing, restarts are spaced out with a growing back off, the familiar `CrashLoopBackOff`.

---

## 4. The Four Probe Types

| Type | Passes when | Good for | Watch out for |
|---|---|---|---|
| httpGet | Status code 200 to 399 within the timeout | Web apps and APIs | A heavy endpoint can time out under load |
| tcpSocket | A TCP connection opens | Databases, brokers, non HTTP servers | The port can accept connections while the app is stuck |
| exec | The command exits with code 0 | Apps with a CLI health check | Starts a new process every period, which costs CPU |
| grpc | The gRPC health service returns SERVING | gRPC services (stable since 1.27) | The app must implement the gRPC health protocol |

```yaml
livenessProbe:
  tcpSocket:
    port: 5432
  periodSeconds: 15
---
livenessProbe:
  exec:
    command: ["redis-cli", "ping"]
  timeoutSeconds: 3
---
livenessProbe:
  grpc:
    port: 9090
  periodSeconds: 10
```

*Three alternatives, each a fragment of a container spec.*

A tcpSocket probe would not have saved Yuvan. The deadlocked JVM still accepted TCP connections, because the operating system completes the connection before the app ever reads it. Only an HTTP check that needed a free worker thread could see the problem.

---

## 5. Timing Fields and the Math

| Field | Default | What it controls |
|---|---|---|
| initialDelaySeconds | 0 | Wait after the container starts before the first check |
| periodSeconds | 10 | How often the check runs |
| timeoutSeconds | 1 | How long one check may take before it counts as a failure |
| failureThreshold | 3 | Failures in a row needed before a restart |
| successThreshold | 1 | Must be 1 for liveness probes |
| terminationGracePeriodSeconds | Pod value | Optional shorter grace period for probe triggered kills |

Rough time to detect a stuck container is `periodSeconds x failureThreshold`, plus up to one timeout. With Yuvan's settings that is about 30 seconds, down from 38 minutes.

The default timeout of 1 second is a common trap. A JVM in a long garbage collection pause can miss it, and three slow answers in a row restart a perfectly healthy Pod. Two to five seconds is a safer starting point for most web apps.

---

## 6. Watching a Probe Fail

This is what Yuvan saw on the cluster when the deadlock came back a week later. The output is from `kubectl` 1.33 against EKS; your Pod names will differ.

```bash
kubectl get pods -l app=quiz-api
kubectl describe pod quiz-api-7c9d8f6b5d-4kq2m | tail -4
```

```plaintext
NAME                        READY   STATUS    RESTARTS      AGE
quiz-api-7c9d8f6b5d-4kq2m   1/1     Running   1 (47s ago)   3h12m
quiz-api-7c9d8f6b5d-8wdzn   1/1     Running   0             3h12m
quiz-api-7c9d8f6b5d-j6tqx   1/1     Running   0             3h11m
  Type     Reason     Age                From     Message
  ----     ------     ----               ----     -------
  Warning  Unhealthy  78s (x3 over 98s)  kubelet  Liveness probe failed: Get "http://10.0.42.17:8080/actuator/health/liveness": context deadline exceeded (Client.Timeout exceeded while awaiting headers)
  Normal   Killing    78s                kubelet  Container quiz-api failed liveness probe, will be restarted
```

Three failures over 20 seconds, then a restart. The events tell you why. To see what the app printed before it died, read the logs of the *previous* container, because the current one is fresh.

```bash
kubectl logs quiz-api-7c9d8f6b5d-4kq2m --previous --tail=20
```

> **Note**
> 
> A RESTARTS count that keeps climbing with Unhealthy events is not a fix. The probe is buying you time. Take a thread dump or read the previous logs and fix the real bug.

---

## 7. What a Liveness Check Should Look At

Two weeks after the first fix, Yuvan improved the health endpoint to also ping the MySQL database. It felt thorough. Then Amazon RDS did a Multi AZ failover that took about 70 seconds.

![Two rows compare liveness checks during the same database failover. Top row: a bad liveness check that pings the database, then a DB failover with 70 seconds offline shown in grey, then all 6 Pods restart and the outage hits 4 minutes, also grey. Bottom row: a good liveness check that looks at its own process only, highlighted in yellow, then the same 70 second DB failover, then the black outcome: Pods keep running and are back when the database returns.](../images/kubernetes-liveness-probe/1796029366737-217327916.png)

*A liveness probe that depends on something outside the container restarts every Pod at once when that dependency blinks.*

Every Pod failed its probe at the same moment, so all six restarted together. Each JVM took about 50 seconds to boot, and a 70 second database blip became a 4 minute outage. Restarting the quiz service could never fix the database.

> 💡 **The rule Yuvan now follows**
> 
> Liveness asks one thing: would restarting this container fix the problem? A deadlock, yes. A slow or missing database, no. Checks on dependencies belong in the readiness probe, which takes a Pod out of traffic without killing it.

Spring Boot already follows this rule. With probes enabled, `/actuator/health/liveness` reports only the app's internal state, and the database check goes into the readiness group. For your own code, a liveness check can confirm that the main worker is still making progress. Here is the idea in plain Python:

```python
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

last_beat = time.monotonic()


def process_next_job():
    time.sleep(1)


def worker():
    global last_beat
    while True:
        process_next_job()
        last_beat = time.monotonic()


class Health(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path != "/livez":
            self.send_response(404)
            self.end_headers()
            return
        stuck = time.monotonic() - last_beat > 30
        self.send_response(500 if stuck else 200)
        self.end_headers()
        self.wfile.write(b"stuck\n" if stuck else b"ok\n")


threading.Thread(target=worker, daemon=True).start()
ThreadingHTTPServer(("0.0.0.0", 8080), Health).serve_forever()
```

*/livez returns 500 only when the worker has not finished a job for 30 seconds. No database, no network calls.*

Yuvan's final setup, in order:

1. **Separate endpoints:** liveness on `/actuator/health/liveness`, database checks only on readiness.
2. **Realistic timeout:** `timeoutSeconds: 2`, so a garbage collection pause does not trigger a restart.
3. **Room to boot:** `initialDelaySeconds: 45` for now, to be replaced by a startup probe.
4. **Alert on restarts:** a Prometheus alert when restarts climb, so the deadlock gets fixed rather than hidden.
5. **Fix the root cause:** a thread dump from the previous container showed the deadlock, and the patch shipped a week later.

At the next mock test a Pod got stuck again before the patch was out. It was restarted in 31 seconds, fewer than 200 students saw a single retry, and nobody had to touch the cluster.

---

## 8. Common Myths

**✅ Pros**

- Reality: liveness restarts only the container, in the same Pod on the same node.
- Reality: Running only means the main process has not exited.
- Reality: a failing dependency should fail readiness, not liveness.
- Reality: a liveness probe hides bugs unless you also watch restart counts.

**❌ Cons**

- Myth: a failed liveness probe deletes the Pod and schedules a new one elsewhere.
- Myth: if kubectl says Running, the app is working.
- Myth: the more things liveness checks, the safer you are.
- Myth: once the probe restarts the app, the problem is solved.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Checking the database in liveness | One database blip restarts every Pod at once | Keep liveness about the process; put dependencies in readiness |
| Leaving timeoutSeconds at 1 | GC pauses cause random restarts under load | Start with 2 to 5 seconds and measure |
| No delay for a slow starting app | The app is killed before it finishes booting, forever | Use a startup probe or enough initial delay |
| Using tcpSocket for an HTTP app | A deadlocked app still accepts connections | Use httpGet on a cheap endpoint |
| Same heavy endpoint for every probe | Health checks add load and fail at peak | Make /livez fast, with no I/O |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does a liveness probe do? | Kubelet checks the container and restarts it after failureThreshold failures in a row |
| Liveness vs readiness? | Liveness restarts the container; readiness removes the Pod from Service endpoints |
| What should a liveness endpoint check? | Only in process health, never shared dependencies like a database |
| A Pod restarts every few minutes under load. Why? | Probe timeout too short, GC pauses or a heavy health endpoint; read Unhealthy events |
| How fast does it detect a stuck app? | About periodSeconds times failureThreshold, plus the timeout |

#### A weak answer and a strong one

> A liveness probe checks if the app is healthy, and if not, Kubernetes restarts the Pod.

> The kubelet runs the liveness probe every periodSeconds, and after failureThreshold failures in a row it restarts the container inside the same Pod. I keep it to in process checks, because a database check in liveness once restarted all six of our Pods during an RDS failover. Dependencies go in readiness, the timeout is two seconds, and we alert on restart counts so the probe never hides a real bug.

The strong answer gets the detail right (container, not Pod), knows the dependency trap and shows real operating experience.

---

## 11. Try This Today

Run this free on kind or minikube in about 15 minutes.

- **Create the Pod:** use the classic exec probe: a busybox container running `touch /tmp/healthy; sleep 30; rm /tmp/healthy; sleep 600`, with `livenessProbe.exec.command: ["cat", "/tmp/healthy"]` and `periodSeconds: 5`.
- **Watch it:** run `kubectl get pod -w` and see RESTARTS go up about a minute after start.
- **Read the events:** run `kubectl describe pod` and find the Unhealthy and Killing lines.
- **Break the timing:** set `timeoutSeconds: 1` on an httpGet probe to an endpoint that sleeps 2 seconds, and watch healthy Pods restart for no good reason.

---

## 12. Key Takeaways

- A liveness probe lets the kubelet restart a container that is running but stuck.
- It restarts the container in the same Pod; it does not reschedule the Pod.
- httpGet, tcpSocket, exec and grpc are the four probe types; tcpSocket cannot see a stuck app.
- Detection time is roughly periodSeconds times failureThreshold, and timeoutSeconds defaults to a risky 1 second.
- Check only the process itself. Dependencies like databases belong in readiness.
- Next up is **Readiness Probe**, which shows how Kubernetes keeps traffic away from Pods that are alive but not ready to serve.
