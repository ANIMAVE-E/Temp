# Probe Failures

*Kubernetes › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-probe-failures

Charvi was an SRE at a stock broking app in Mumbai. Every weekday the busiest minutes are right after the market opens at 9:15 AM, when lakhs of users place orders at once. The order service ran as 24 pods of a Spring Boot app on Kubernetes, and it had been stable for months.

One Monday at 9:16 AM the primary database began a planned failover that took longer than usual. For about 40 seconds, queries were slow. Then every one of the 24 order pods restarted at the same time. Each JVM needed about 70 seconds to start, but the pods were being killed again before they finished. For 11 minutes, about 38,000 orders were rejected, and the support team's phones did not stop ringing.

The database had recovered in under a minute. The outage was caused by the health checks meant to protect the service. This lesson explains how Kubernetes probes work, how to read their failures, and how Charvi redesigned them so the same database blip would cause nothing more than a short dip in traffic.

![Map of this topic. A black header node, Probe Failures, points to a dashed box with six parts. Three probes, what each failure does. Classic patterns, timeouts, ports and dependencies. How kubelet probes, period, timeout and threshold. A safe probe set, startup, liveness and readiness. Reading the events, Unhealthy and Killing. And interview questions, what they really ask.](../images/kubernetes-probe-failures/1796029674770-550990715.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Probe Failure Is

> 💡 **In one line**
> 
> A probe failure is when the kubelet's regular health check on a container gets no good answer in time, enough times in a row that Kubernetes acts on it, by restarting the container for a liveness probe or by taking it out of Service traffic for a readiness probe.

Probes exist to help. A liveness probe restarts a container that is stuck. A readiness probe keeps traffic away from a container that is not ready. But a probe that is too strict, points at the wrong thing or checks the wrong dependency turns a healthy app into a restart loop or an empty Service.

The key point is that a probe failure is not always an app failure. Very often the app is fine and the probe configuration is the bug.

---

## 2. The Three Probes and What Failure Does

| Probe | Question it answers | What happens on failure |
|---|---|---|
| startupProbe | Has the app finished starting? | Container is restarted once failureThreshold is reached; until it passes, the other probes do not run |
| livenessProbe | Is the process still alive and not stuck? | Container is killed and restarted, and RESTARTS goes up |
| readinessProbe | Can it serve traffic right now? | Pod is marked not ready and removed from Service endpoints; it is not restarted |

Each probe can use one of four check types: `httpGet`, `tcpSocket`, `exec` (run a command in the container, exit code 0 is success) or `grpc` (the standard gRPC health check).

---

## 3. How the kubelet Runs a Probe

Probes are run by the kubelet on the node where the pod lives, not by the control plane. The kubelet keeps a counter of failures in a row for each probe.

![How a probe runs, from top to bottom. The kubelet on the node probes every periodSeconds. It runs the check, httpGet, tcpSocket, exec or grpc. A yellow node asks whether the answer came within timeoutSeconds, where HTTP 200 to 399 is success. On success the failure count resets and nothing changes. On failure the count grows until failureThreshold is reached, 3 in a row by default, shown in yellow. Then two black outcomes: for liveness the container is restarted, for readiness the pod is removed from Service endpoints.](../images/kubernetes-probe-failures/1796029676079-669734695.png)

*One slow answer is not enough. Kubernetes acts only after failureThreshold failures in a row.*

| Field | Default | What it controls |
|---|---|---|
| initialDelaySeconds | 0 | Wait before the first check |
| periodSeconds | 10 | Time between checks |
| timeoutSeconds | 1 | How long one check may take before it counts as failed |
| failureThreshold | 3 | Failures in a row before Kubernetes acts |
| successThreshold | 1 | Successes in a row to count as healthy again; must be 1 for liveness and startup |

The time before a liveness restart is roughly `initialDelaySeconds + periodSeconds x failureThreshold`. Charvi's old probe had a 30 second delay, a 10 second period and a threshold of 3, so a pod got about 50 to 60 seconds to start. The JVM needed 70.

---

## 4. Reading the Evidence

Start with the pod list and the events. The output below is from Charvi's cluster on Kubernetes 1.31 during the incident; your pod names will differ.

```bash
kubectl get pods -n trading -l app=order-svc
kubectl describe pod -n trading order-svc-6b8f9c7d4-q2xlm
```

```plaintext
NAME                        READY   STATUS             RESTARTS      AGE
order-svc-6b8f9c7d4-q2xlm   0/1     CrashLoopBackOff   4 (21s ago)   3d
order-svc-6b8f9c7d4-v7k9p   0/1     Running            4 (48s ago)   3d

    Last State:     Terminated
      Reason:       Error
      Exit Code:    143
Events:
  Type     Reason     Age                 From     Message
  ----     ------     ----                ----     -------
  Warning  Unhealthy  95s (x9 over 6m)    kubelet  Liveness probe failed: Get "http://10.244.2.17:8080/actuator/health": context deadline exceeded (Client.Timeout exceeded while awaiting headers)
  Normal   Killing    95s (x3 over 5m)    kubelet  Container order-svc failed liveness probe, will be restarted
  Warning  BackOff    21s (x6 over 3m)    kubelet  Back-off restarting failed container order-svc in pod order-svc-6b8f9c7d4-q2xlm_trading(2f1c9a7e-5b0d-4e2a-9c61-3d8f0a7b1e44)
```

- **Exit Code 143:** the container exited after SIGTERM. That is what a liveness kill looks like, not an app crash.
- **context deadline exceeded:** the endpoint did not answer within timeoutSeconds.
- **Killing ... failed liveness probe:** Kubernetes itself restarted the container.

The exact message tells you which pattern you are in.

| Event message | Meaning | Usual fix |
|---|---|---|
| context deadline exceeded | Endpoint answered too slowly | Make the endpoint cheap, or raise timeoutSeconds |
| connect: connection refused | Nothing listens on that port yet, or the port is wrong | Check containerPort and the app's listen port |
| HTTP probe failed with statuscode: 404 | Wrong path | Match the path the app really serves |
| HTTP probe failed with statuscode: 503 | App says it is not healthy or not ready | Read what the health endpoint checks |
| exec: "curl": executable file not found in $PATH | Exec probe uses a tool the image lacks | Use httpGet or a tool present in the image |

---

## 5. The Classic Failure Patterns

#### Slow start with no startup probe

Large JVM or .NET apps, apps that warm a cache or run migrations can take a minute or more. If liveness starts checking before that, the container is killed while starting, forever. A startup probe gives startup its own budget, then hands over to liveness.

#### A timeout that is too tight

The default `timeoutSeconds` is 1. A garbage collection pause, a CPU throttled container or a busy thread pool can easily take longer, especially at peak. A probe should tolerate the slowest normal moment, not the average one.

#### Liveness that checks dependencies

This was Charvi's real bug. `/actuator/health` includes a database check. When the database slowed, liveness failed on every pod at the same time, and restarting healthy JVMs cannot fix a database. Liveness should only ask, "is this process stuck?" Dependencies belong in readiness, if anywhere.

#### Wrong port, path or scheme

A probe on 8081 while the app listens on 8080, `/health` when the app serves `/healthz`, or HTTP against an HTTPS only port. These fail every single time. Using a named port like `port: http` stops the port drifting away from `containerPort`.

---

## 6. A Safe Probe Set

Here is the probe set Charvi shipped. Spring Boot Actuator exposes `/actuator/health/liveness` and `/actuator/health/readiness` when it detects Kubernetes, and by default the liveness group does not include the database.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-svc
  namespace: trading
spec:
  replicas: 24
  selector:
    matchLabels:
      app: order-svc
  template:
    metadata:
      labels:
        app: order-svc
    spec:
      containers:
        - name: order-svc
          image: registry.example.com/order-svc:5.12.0
          ports:
            - name: http
              containerPort: 8080
          startupProbe:
            httpGet:
              path: /actuator/health/liveness
              port: http
            periodSeconds: 5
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
            timeoutSeconds: 3
            failureThreshold: 2
```

*Startup gets up to 150 seconds (30 x 5). Liveness then tolerates about 30 seconds of trouble. Readiness drops a pod from traffic after about 10 seconds.*

- **startupProbe:** same cheap endpoint as liveness, with a large failureThreshold so slow starts are safe.
- **livenessProbe:** only checks that the process responds. A 3 second timeout survives GC pauses.
- **readinessProbe:** may include the database, which in Spring Boot means adding db to the readiness health group, so a pod that truly cannot serve stops getting requests without being restarted.

> **Note**
> 
> If every pod's readiness checks the same database, a database outage can still empty the Service. Some teams keep readiness local too and let the app return clear errors instead. Decide on purpose, not by default.

---

## 7. Testing a Probe by Hand

Never guess how long an endpoint takes. Measure it from inside the cluster, the same way the kubelet sees it.

```bash
kubectl run probe-test -n trading --rm -it --restart=Never --image=curlimages/curl:8.10.1 -- curl -s -o /dev/null -w '%{http_code} %{time_total}\n' http://10.244.2.17:8080/actuator/health
kubectl get pod -n trading order-svc-6b8f9c7d4-v7k9p -o jsonpath='{.spec.containers[0].livenessProbe}'
```

*The first command times the health endpoint from a throwaway pod. The second prints the live probe settings.*

```plaintext
200 1.842
{"failureThreshold":3,"httpGet":{"path":"/actuator/health","port":8080,"scheme":"HTTP"},"initialDelaySeconds":30,"periodSeconds":10,"successThreshold":1,"timeoutSeconds":1}
```

The endpoint returned 200, but after 1.84 seconds. With `timeoutSeconds: 1`, the kubelet counted that as a failure. For a distroless image with no shell, `kubectl debug -it POD_NAME --image=busybox:1.36 --target=order-svc` gives you a shell in the same network namespace to test `localhost`.

> 💡 **The real lesson**
> 
> A liveness probe is a loaded gun pointed at your own container. It should fire only when a restart would actually help, and a slow database, a full queue or a flaky downstream API is never fixed by a restart.

---

## 8. Charvi's Incident, Replayed Properly

![How the outage cascaded, in two rows. First row: a database failover makes queries slow at 9:16 AM, then /actuator/health waits on the database, then the liveness probe times out at its 1 second limit, shown in yellow. Second row: all 24 pods are restarted and each JVM needs 70 seconds, shown in yellow, then they are killed again before startup finishes, and finally a black node says orders fail for 11 minutes.](../images/kubernetes-probe-failures/1796029678268-555082161.png)

*A 40 second database blip became an 11 minute outage because liveness checked the database.*

Here is how the fix went the following week, and what happened at the next failover.

1. **Read the events:** `context deadline exceeded` on liveness, Exit Code 143, every pod at the same minute.
2. **Measure:** the health endpoint took 1.8 seconds during the failover against a 1 second timeout.
3. **Split the endpoints:** liveness on `/actuator/health/liveness`, readiness on `/actuator/health/readiness`.
4. **Add a startup probe:** 150 seconds of startup budget, then liveness takes over.
5. **Loosen timeouts:** 3 seconds for both probes, based on the slowest normal response seen in a week.
6. **Test it:** in staging, block database traffic for 2 minutes and confirm zero restarts.

Three weeks later another failover slowed the database for 50 seconds. Pods went not ready for a moment, a few hundred requests were retried by the app, and restarts stayed at zero.

---

## 9. Common Myths and Mistakes

**✅ Pros**

- Reality: liveness should check only the process itself, never shared dependencies.
- Reality: readiness failures remove a pod from traffic but never restart it.
- Reality: a startup probe is the right tool for slow starts, not a huge initialDelaySeconds.
- Reality: a probe that fails on a healthy app is a configuration bug to fix, not noise.

**❌ Cons**

- Myth: a liveness probe should check everything the app needs.
- Myth: a failing readiness probe restarts the container.
- Myth: a long initialDelaySeconds is the best fix for slow apps.
- Myth: occasional probe failures are harmless and can be ignored.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Same endpoint for liveness and readiness that checks the DB | A DB blip restarts every pod at once | Local liveness, dependency aware readiness |
| Keeping timeoutSeconds at 1 | GC pauses and peak load trigger kills | Measure and set a realistic timeout |
| Exec probe with curl in a distroless image | Probe fails forever with executable not found | Use httpGet or grpc instead |
| Hard coded port numbers in probes | Port changes and the probe silently breaks | Use a named port such as http |
| Debugging the app first | Hours spent on code that was healthy | Read the Unhealthy events and Exit Code first |

---

## 10. Interview Questions on This Topic

Probe design is a favourite in Kubernetes and SRE interviews because it shows whether you understand failure, not just configuration.

| Question | What a strong answer includes |
|---|---|
| Liveness vs readiness vs startup? | Restart vs remove from traffic vs protect slow starts |
| Should liveness check the database? | No; a restart cannot fix a dependency and causes a cascade |
| A pod restarts with exit code 143 and Unhealthy events. Why? | Liveness kill via SIGTERM; check timeout, path and endpoint cost |
| How long before a liveness restart? | initialDelaySeconds + periodSeconds x failureThreshold, roughly |
| Pods are Running but the Service has no endpoints. Why? | Readiness failing; check events and what readiness checks |

#### A weak answer and a strong one

> I would increase initialDelaySeconds to a big number so the probe stops failing.

> First I read the Unhealthy events and the Exit Code to see which probe fails and why. If liveness checks a dependency like the database, I move that check to readiness, because restarting cannot fix a database. Slow starts get a startup probe, and I set timeouts from measured response times. At a broking app we had all 24 pods restart during a DB failover for exactly this reason, and after splitting the endpoints the next failover caused zero restarts.

The strong answer separates the three probes by what failure does, and backs it with a real cascade and a measured fix.

---

## 11. Try This Today

Watch every probe failure pattern on a free local cluster in about 30 minutes.

- **Create a cluster:** `kind create cluster --name probelab`.
- **Break liveness:** run nginx with a liveness httpGet on port 8081 and watch connection refused events and RESTARTS climb.
- **Break readiness:** point readiness at `/missing`, expose it with a Service, and run `kubectl get endpointslices` to see it marked not ready.
- **Slow start:** use busybox with `sleep 40 && httpd -f -p 8080`, a tcpSocket liveness probe on port 8080 and no startup probe. Then add a startup probe and compare.
- **Clean up:** `kind delete cluster --name probelab`.

---

## 12. Key Takeaways

- Liveness failure restarts the container, readiness failure removes it from traffic, and startup protects slow starts.
- The kubelet acts only after failureThreshold failures in a row, each limited by timeoutSeconds.
- Unhealthy events, Killing events and Exit Code 143 point straight at a probe problem.
- Liveness must stay local; checking shared dependencies turns a blip into an outage.
- Measure endpoint latency from inside the cluster and set timeouts from data.
- Next up is **Resource Exhaustion**, which explains what happens when nodes and pods run out of CPU, memory, disk or PIDs and how to spot it early.
