# Startup Probe

*Kubernetes › Health Checks*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-startup-probe

Harsh worked on the pricing team of a general insurance company in Pune. The team ran a Spring Boot service called `quote-engine` on an Amazon EKS cluster in Mumbai, with 4 replicas. Every motor insurance quote on the website went through it. On a quiet day the service started in about 90 seconds. On the first of the month, when fresh rate tables arrived, it loaded 1.8 GB of pricing rules into memory and took close to 4 minutes.

One Tuesday the platform team drained two nodes for a routine upgrade. The rescheduled Pods began loading rules, and the liveness probe, set to start checking after 60 seconds and give up after 3 failures, killed them at around 90 seconds. They restarted, loaded rules again, and got killed again. For 40 minutes two of the four replicas sat in `CrashLoopBackOff`, the remaining two struggled with double traffic, and roughly 6,000 quote requests timed out.

The quick fix someone had tried a year earlier was `initialDelaySeconds: 300` on the liveness probe. That stopped the restarts but created a new problem: if the app deadlocked on boot, nobody noticed for five full minutes. Harsh wanted both things at once, patience during startup and fast detection afterwards. Kubernetes has a probe built for exactly that.

![Map of this topic. A black header node, Startup Probe, points to a dashed box with six parts. What it is, a guard for slow starts. The startup budget, period times failures. The slow start problem, liveness kills booting apps. Watching it work, with describe, events and status. The probe handover, startup first, then the rest. And interview questions, what they really ask.](../images/kubernetes-startup-probe/1796029117618-253889416.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Startup Probe Is

> 💡 **In one line**
> 
> A startup probe is a check the kubelet runs only while a container is starting; until it passes once, liveness and readiness probes are switched off, and if it never passes within its budget, the container is killed and restarted.

You already know two probes. A **liveness probe** asks "is this container stuck, should I restart it?" A **readiness probe** asks "can this Pod take traffic right now?" The **startup probe** asks a third, simpler question: "has the application finished booting yet?"

It has been stable since Kubernetes 1.20, so every cluster you will meet today supports it, including EKS, AKS, GKE and OpenShift. You add it under `startupProbe` in the container spec, next to the other two probes, and it uses the same fields and the same check types.

---

## 2. The Problem: Slow Starts Versus Fast Detection

A liveness probe has only one knob for startup: `initialDelaySeconds`. It is a fixed wait, applied on every start. That forces a bad trade off for apps like Harsh's.

| Setting | What happens on a slow 4 minute start | What happens when the app hangs later |
|---|---|---|
| initialDelaySeconds: 60 | Killed at about 90 seconds, restart loop | Caught in about 30 seconds |
| initialDelaySeconds: 300 | Survives the slow start | Still caught in 30 seconds, but a hang during boot waits 5 minutes |
| startupProbe with a 300 second budget | Survives the slow start | Caught in 30 seconds, and a fast boot hands over in seconds |

The startup probe separates the two jobs. Startup gets a long, generous window. Liveness keeps a short, strict one. Neither has to compromise for the other, and a fast boot is not forced to wait for the worst case.

---

## 3. How the Kubelet Hands Over Between Probes

The kubelet on each node runs probes for the containers on that node. When a container has a startup probe, the order is fixed.

![Flow of the probe handover from top to bottom. Container starts, and the kubelet begins probing. The startup probe runs alone, highlighted in yellow, while the other probes, liveness and readiness, are paused. A check asks whether it passed once within the budget. If yes, liveness and readiness take over and the startup probe stops, shown in black. If no, the kubelet kills the container and the restartPolicy decides what happens next, shown in grey.](../images/kubernetes-startup-probe/1796029118422-998780035.png)

*Startup runs first and alone. One success hands control to the other two probes.*

- **Before success:** only the startup probe runs. The container shows `0/1` ready, and the Pod is not added to Service endpoints.
- **First success:** the kubelet marks the container as `started: true` in its status and never runs the startup probe again for this container.
- **After success:** liveness and readiness begin on their own schedules. Readiness decides traffic, liveness decides restarts.
- **Never succeeds:** after `failureThreshold` failures the kubelet kills the container. With the default `restartPolicy: Always` it restarts, and the whole sequence begins again.

---

## 4. Writing a Startup Probe

Here is the Deployment Harsh shipped. Spring Boot Actuator exposes `/actuator/health/liveness` and `/actuator/health/readiness` when it detects Kubernetes, so the probes use those.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quote-engine
  namespace: pricing
spec:
  replicas: 4
  selector:
    matchLabels:
      app: quote-engine
  template:
    metadata:
      labels:
        app: quote-engine
    spec:
      containers:
        - name: app
          image: registry.example.com/pricing/quote-engine:3.14.2
          ports:
            - name: http
              containerPort: 8080
          resources:
            requests:
              cpu: "1"
              memory: 3Gi
            limits:
              memory: 3Gi
          startupProbe:
            httpGet:
              path: /actuator/health/liveness
              port: http
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 30
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: http
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: http
            periodSeconds: 5
            timeoutSeconds: 2
            failureThreshold: 3
```

*The startup probe often reuses the liveness endpoint. Only the timing differs.*

- **startupProbe.httpGet:** an HTTP GET to the container. Any status from 200 to 399 counts as success; a refused connection or a 503 counts as failure.
- **port: http:** refers to the named container port, so the probe follows the port if it ever changes.
- **periodSeconds: 10 and failureThreshold: 30:** check every 10 seconds and allow 30 failures, a budget of 300 seconds.
- **No initialDelaySeconds on liveness:** the old 300 second delay is gone. The startup probe now covers the boot window.

#### Other check types

A startup probe can use any of the four probe handlers. Pick the one that best proves the app is really up.

```yaml
startupProbe:
  exec:
    command: ["pg_isready", "-U", "postgres"]
  periodSeconds: 5
  failureThreshold: 60
---
startupProbe:
  tcpSocket:
    port: 6379
  periodSeconds: 2
  failureThreshold: 15
---
startupProbe:
  grpc:
    port: 9090
  periodSeconds: 5
  failureThreshold: 24
```

*Three snippets: exec for PostgreSQL, tcpSocket for Redis, grpc for a gRPC service that implements the standard health protocol.*

---

## 5. Calculating the Startup Budget

The most important number is how long the app is allowed to take. Roughly, it is `initialDelaySeconds + periodSeconds × failureThreshold`. Harsh measured the slowest start in the last 30 days at 3 minutes 50 seconds, then added margin: 10 × 30 = 300 seconds.

| Field | Default | Meaning for a startup probe |
|---|---|---|
| initialDelaySeconds | 0 | Wait before the first check. Usually leave it at 0 |
| periodSeconds | 10 | Gap between checks. Smaller means a faster handover |
| timeoutSeconds | 1 | How long one check may take before it counts as failed |
| failureThreshold | 3 | Failures allowed before the kubelet kills the container |
| successThreshold | 1 | Must be 1 for startup and liveness probes |
| terminationGracePeriodSeconds | Pod value | Optional probe level override for the kill after failure |

A short period with a high threshold is better than a long period with a low one. With 10 × 30, a 90 second boot hands over at about 90 seconds. With 100 × 3, the same boot waits until the 100 second check.

![Timeline of Harsh's fixed Pod in two rows. Top row: at 0 seconds the JVM boots and rules load. From 10 to 130 seconds startup checks fail. At 140 seconds the startup check passes, highlighted in yellow. Bottom row: readiness passes and the Pod joins the Service. Then liveness runs every 10 seconds, so a hang is caught in 30 seconds, shown in black.](../images/kubernetes-startup-probe/1796029119480-899728578.png)

*A real first of the month boot. Startup waits patiently, then liveness stays strict.*

---

## 6. Watching It Work With kubectl

After the rollout, Harsh watched a fresh Pod start. The outputs below are from an EKS 1.31 cluster; your names and timings will differ.

```bash
kubectl get pods -n pricing -l app=quote-engine -w
```

```plaintext
NAME                            READY   STATUS    RESTARTS   AGE
quote-engine-7d9f8c6b5d-4xkqp   0/1     Running   0          12s
quote-engine-7d9f8c6b5d-4xkqp   0/1     Running   0          2m21s
quote-engine-7d9f8c6b5d-4xkqp   1/1     Running   0          2m26s
```

The Pod stays `0/1` with zero restarts while rules load. The second line is the startup probe passing, and the third is readiness passing.

```bash
kubectl describe pod quote-engine-7d9f8c6b5d-4xkqp -n pricing
```

```plaintext
    Liveness:   http-get http://:http/actuator/health/liveness delay=0s timeout=3s period=10s #success=1 #failure=3
    Readiness:  http-get http://:http/actuator/health/readiness delay=0s timeout=2s period=5s #success=1 #failure=3
    Startup:    http-get http://:http/actuator/health/liveness delay=0s timeout=3s period=10s #success=1 #failure=30
Events:
  Type     Reason     Age                  From     Message
  ----     ------     ----                 ----     -------
  Normal   Started    2m40s                kubelet  Started container app
  Warning  Unhealthy  36s (x13 over 2m36s)  kubelet  Startup probe failed: Get "http://10.0.2.87:8080/actuator/health/liveness": dial tcp 10.0.2.87:8080: connect: connection refused
```

Thirteen startup failures with zero restarts is exactly what you want to see. The probe is waiting, not killing. To check the started flag directly:

```bash
kubectl get pod quote-engine-7d9f8c6b5d-4xkqp -n pricing -o jsonpath='{.status.containerStatuses[0].started}{"\n"}'
```

```plaintext
true
```

When the budget runs out, the events look different. This is from a test where the database password was wrong, so the app returned 503 forever:

```plaintext
  Warning  Unhealthy  8s (x30 over 4m58s)  kubelet  Startup probe failed: HTTP probe failed with statuscode: 503
  Normal   Killing    8s                   kubelet  Container app failed startup probe, will be restarted
```

> **Note**
> 
> Startup probe failures followed by a restart usually mean the app truly cannot boot: a bad secret, an unreachable database, a missing file. Read the container logs with `kubectl logs --previous` before raising the threshold.

---

## 7. Harsh's Fix, Step by Step

1. **Measure:** pull 30 days of boot times from the app log line *Started QuoteEngineApplication in N seconds*. The slowest was 230 seconds.
2. **Set the budget:** `periodSeconds: 10` and `failureThreshold: 30`, giving 300 seconds with room to spare.
3. **Tighten liveness:** remove `initialDelaySeconds: 300` and keep 10 second checks with 3 failures.
4. **Keep readiness separate:** point it at `/actuator/health/readiness` so traffic waits for the caches.
5. **Test both paths:** one normal boot, and one with a broken secret to confirm the kill happens near 300 seconds.
6. **Roll out and watch:** `kubectl rollout status deployment/quote-engine -n pricing`, then drain a node on purpose.

Two weeks later, on the first of the month, the platform team drained three nodes. Every rescheduled Pod took close to 4 minutes, showed a dozen startup failures in its events, and joined traffic with zero restarts. Nobody was paged.

> 💡 **What changed**
> 
> Harsh did not make the app start faster. Harsh told Kubernetes the truth about how long a boot takes, and kept liveness honest about how long a hang should be tolerated. Two questions, two probes, two different time windows.

---

## 8. Common Myths

**✅ Pros**

- Reality: startup and liveness solve different problems and work best together.
- Reality: it runs only until the first success, then never again for that container.
- Reality: a startup probe does not send traffic; readiness still decides that.
- Reality: fast apps rarely need one; it pays off for slow or unpredictable boots.

**❌ Cons**

- Myth: a startup probe replaces the liveness probe.
- Myth: the startup probe keeps checking the app all day.
- Myth: once startup passes, the Pod receives traffic immediately.
- Myth: every container must have a startup probe.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Budget equal to the average boot | Slow boots on busy days still get killed | Measure the slowest boot and add margin |
| Long period, low threshold | Fast boots wait for the next check | Use a short period and a high threshold |
| Keeping a big initialDelaySeconds on liveness | Hangs after boot are still detected late | Drop it once a startup probe exists |
| Startup probe checks a deep dependency | A slow database blocks every boot | Check that the process itself is up |
| Raising the threshold on every failure | A real boot bug hides for longer | Read logs with --previous first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why does the startup probe exist? | Slow boots conflict with fast liveness; initialDelaySeconds forces a trade off |
| What happens to liveness during startup? | Liveness and readiness are disabled until the startup probe succeeds once |
| How long can a container take to start? | Roughly initialDelaySeconds plus periodSeconds times failureThreshold |
| What if it never succeeds? | Kubelet kills the container; restartPolicy decides the restart |
| Can successThreshold be 3? | No, it must be 1 for startup and liveness probes |

#### A weak answer and a strong one

> A startup probe checks if the app has started. It is like a liveness probe with a delay.

> A startup probe runs only during boot. Until it passes once, the kubelet disables liveness and readiness, so a slow app is not killed mid boot. Its budget is period times failure threshold. On our pricing service boots took up to 4 minutes, so we used 10 seconds times 30 and removed a 300 second initial delay from liveness, which cut hang detection from 5 minutes to 30 seconds.

The strong answer explains the mechanism, gives the formula and ends with a measured result.

---

## 11. Try This Today

Use a free local cluster with kind or minikube. This Pod pretends to boot for 45 seconds.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: slow-start
spec:
  containers:
    - name: app
      image: busybox:1.37
      command: ["sh", "-c", "sleep 45; touch /tmp/started; sleep 3600"]
      startupProbe:
        exec:
          command: ["cat", "/tmp/started"]
        periodSeconds: 5
        failureThreshold: 12
      livenessProbe:
        exec:
          command: ["cat", "/tmp/started"]
        periodSeconds: 5
        failureThreshold: 3
```

*Save as slow-start.yaml. The startup budget is 5 × 12 = 60 seconds.*

- **Run it:** `kubectl apply -f slow-start.yaml` then `kubectl get pod slow-start -w`. It should reach Running with zero restarts.
- **Read the events:** `kubectl describe pod slow-start` shows several startup failures, then nothing.
- **Break it:** change `failureThreshold` to 6, a 30 second budget, delete and reapply. Watch the restarts climb.
- **Compare:** remove the startup probe and give liveness the same timing. What happens to restarts?

---

## 12. Key Takeaways

- A startup probe runs only while a container boots and pauses liveness and readiness until it passes once.
- Its budget is about initialDelaySeconds plus periodSeconds times failureThreshold.
- Measure the slowest real boot, add margin, and prefer a short period with a high threshold.
- It lets liveness stay strict after boot, without a large initialDelaySeconds.
- If it never passes, the kubelet kills the container, so read the logs before raising limits.
- Next up is **Health Check Strategies**, which shows how to combine startup, liveness and readiness probes and choose the right endpoint for each.
