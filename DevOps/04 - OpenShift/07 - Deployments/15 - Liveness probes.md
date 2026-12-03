# Liveness probes

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-liveness-probes

Shaurya was a platform engineer at a bus ticket booking company in Jaipur. The `seat-lock-service`, a Spring Boot app, held seats for 8 minutes while a customer paid. It ran as 5 pods on an OpenShift 4.16 cluster, each with a readiness probe and no liveness probe. Every week or two, a bug in a third party connection library left a pod with all 200 of its Tomcat request threads stuck waiting on a lock. The JVM process was alive and port 8080 was open, but no request ever got an answer.

One Monday at 2:20 AM two pods hung this way. Their readiness probes timed out, so OpenShift took them out of rotation, which was correct. But nothing ever fixed them. At 8 AM the office rush started, about 900 bookings a minute, and the three remaining pods ran at 95 percent CPU with p99 latency near 9 seconds. About 2,300 seat holds failed before someone noticed at 8:35 and ran `oc delete pod` on the two stuck pods. They came back healthy in under a minute.

A restart was the fix, and it took a human six hours to apply it. That is exactly the job a liveness probe exists to do.

![Map of this topic. A black header node reads Liveness probes and points to six parts in a dashed box. What it does, restarts a stuck container. What to check and what to leave out. When it fails, restarts and back off. Debugging restarts, Shaurya's hung pods fixed. Writing one, YAML and timing. Interview questions, what they really ask.](../images/openshift-liveness-probes/1796026655654-536481276.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Liveness Probe Does

> 💡 **In one line**
> 
> A liveness probe is a check the kubelet runs against a container for its whole life, and when it fails failureThreshold times in a row, the kubelet kills that container and starts it again inside the same pod.

Liveness answers a different question from readiness. Readiness asks "should this pod get traffic right now?" Liveness asks "is this container broken in a way that only a restart will fix?" A deadlock, a thread pool that never drains, an event loop stuck in an endless loop: the process is up, so OpenShift thinks everything is fine, but the app will never recover by itself.

The restart happens on the same node, in the same pod, with the same pod IP. Only the container is replaced. The pod is not rescheduled and the Deployment does not create a new pod.

> **Note**
> 
> Liveness is the only one of the three probes that kills containers during normal running. That power is why a careless liveness probe can do more damage than having none at all.

---

## 2. What Happens When It Fails

![Liveness failure flow from top to bottom. A white node reads kubelet probes /livez every periodSeconds. A yellow decision checks the probe result. If it passes, nothing happens and probing continues. If it fails 3 times, a yellow node shows the container is killed, first with SIGTERM and then SIGKILL. Then a black node shows the container restarted in the same pod and the RESTARTS count goes up by 1. If it keeps failing, a grey node shows CrashLoopBackOff, with waits that grow up to 5 minutes.](../images/openshift-liveness-probes/1796026656402-446977573.png)

*A failed liveness probe restarts the container. Repeated failures lead to CrashLoopBackOff.*

- **Kill:** the kubelet sends SIGTERM and waits for the grace period, 30 seconds by default, then sends SIGKILL if the process is still there.
- **Restart:** with the default `restartPolicy: Always`, the container starts again and RESTARTS goes up by one.
- **Back off:** if the container keeps failing, the kubelet waits 10 seconds, then 20, 40 and so on, capped at 5 minutes. The pod shows CrashLoopBackOff during these waits. The back off resets after the container runs fine for 10 minutes.

That back off is why a bad liveness probe is so painful. A pod that needs 50 seconds to boot and gets killed at 30 seconds will spend more and more time waiting, never serving a single request.

---

## 3. Liveness Compared With the Other Probes

|  | Readiness | Liveness | Startup |
|---|---|---|---|
| Question it answers | Should this pod get traffic? | Is this container stuck for good? | Has the app finished booting? |
| Action on failure | Removed from endpoints | Container killed and restarted | Container killed and restarted |
| When it runs | Whole life of the container | Whole life, after startup succeeds | Only until its first success |
| successThreshold above 1 | Allowed | Must be 1 | Must be 1 |
| Typical endpoint | /readyz or /ready | /livez or /healthz | Same as liveness, bigger budget |

The probes work together. While a startup probe is running, liveness and readiness wait. After that, readiness and liveness run side by side, each doing its own job.

---

## 4. Writing a Liveness Probe

#### The app side

Spring Boot exposes liveness and readiness health groups when it runs on Kubernetes. Shaurya also turned on the extra paths so `/livez` and `/readyz` are served on the main port 8080, by the same Tomcat threads that serve customers. If those threads are all stuck, the probe request gets stuck too, and that is exactly the signal we want.

```yaml
management:
  endpoint:
    health:
      probes:
        enabled: true
        add-additional-paths: true
  endpoints:
    web:
      exposure:
        include: health
```

*application.yml. add-additional-paths serves /livez and /readyz on the main server port.*

#### The Deployment side

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: seat-lock-service
  namespace: booking
spec:
  replicas: 5
  selector:
    matchLabels:
      app: seat-lock-service
  template:
    metadata:
      labels:
        app: seat-lock-service
    spec:
      containers:
        - name: seat-lock-service
          image: image-registry.openshift-image-registry.svc:5000/booking/seat-lock-service:5.1.3
          ports:
            - name: http
              containerPort: 8080
          livenessProbe:
            httpGet:
              path: /livez
              port: http
            initialDelaySeconds: 90
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3
          readinessProbe:
            httpGet:
              path: /readyz
              port: http
            periodSeconds: 5
            timeoutSeconds: 3
            failureThreshold: 3
```

*The app boots in about 50 seconds, so liveness waits 90 seconds before its first check. The next topic replaces that delay with a startup probe.*

The same probe can be added from the command line. Like any template change, it starts a rollout.

```bash
oc set probe deployment/seat-lock-service -n booking --liveness \
  --get-url=http://:8080/livez --initial-delay-seconds=90 \
  --period-seconds=10 --timeout-seconds=3 --failure-threshold=3
```

```plaintext
deployment.apps/seat-lock-service probes updated
```

Not every app speaks HTTP. A queue worker can write a heartbeat file after each loop, and an exec probe checks that the file is fresh.

```bash
oc set probe deployment/ticket-mailer -n booking --liveness --period-seconds=30 \
  -- sh -c 'test $(( $(date +%s) - $(stat -c %Y /tmp/heartbeat) )) -lt 120'
```

*Fails when the worker has not touched /tmp/heartbeat for 2 minutes.*

---

## 5. What Liveness Should Check, and Shaurya's Restart Storm

Shaurya's first attempt went wrong. The liveness probe pointed at `/actuator/health`, the full health report, which includes a database check. Three days later the PostgreSQL primary failed over during planned maintenance and was unreachable for about 40 seconds.

Every pod's liveness check failed at the same moment, so all 5 containers were killed together. Each JVM needed 50 seconds to boot, and the first ones back were killed again when the database was still settling. The service was fully down for about 4 minutes. A 40 second database blip had become a 4 minute outage, caused entirely by the probe.

![Decision flow for what a liveness probe should check. A yellow decision asks would a restart fix it. If no, a grey node says leave it out, for example the database or downstream APIs. If yes, a second yellow decision asks whether only this pod is affected. If yes, a black node says put it in the liveness check, for example hung threads or a deadlock. If no, every pod, a white node says alert instead, because restarts would storm.](../images/openshift-liveness-probes/1796026657229-637570183.png)

*Liveness should only fail for problems that a restart of this one container can fix.*

| Check | In liveness? | Reason |
|---|---|---|
| Request threads can answer at all | Yes | A hung pool is fixed by a restart |
| Internal deadlock detector or heartbeat | Yes | Local to the pod, restart clears it |
| Database or Redis reachable | No | Every pod fails together and restarts make it worse |
| Payment gateway or SMS API reachable | No | Restarting cannot fix someone else's outage |
| Disk or memory nearly full | No | Use alerts and resource limits instead |

---

## 6. Timing: Fast Detection Without False Kills

Time to restart a stuck container is roughly `failureThreshold × periodSeconds`, plus the timeout of the last check and the grace period. Every setting is a trade off between noticing quickly and not killing a pod that was only slow for a moment.

| Setting | Too aggressive | Too relaxed | Shaurya's choice |
|---|---|---|---|
| periodSeconds | 1 or 2, adds load and noise | 60, a hang lasts minutes | 10 |
| timeoutSeconds | 1, a GC pause kills the pod | 30, slow to notice a hang | 3 |
| failureThreshold | 1, one blip means a restart | 20, over 3 minutes of hang | 3 |
| initialDelaySeconds | Shorter than boot, crash loops | Much longer than boot, wasted time | 90, until a startup probe replaces it |

With these numbers a hung pod is restarted about 30 seconds after it stops answering. Since Kubernetes 1.28, which is OpenShift 4.15 and later, a probe can also set its own `terminationGracePeriodSeconds`, so a container killed by liveness does not wait the full pod grace period before SIGKILL.

---

## 7. Debugging Liveness Restarts

Two weeks after the fix, the library bug struck again. This time it showed up as a restart count instead of a 6 hour outage. The output is from the team's OpenShift 4.16 cluster; your names will differ.

```bash
oc get pods -n booking -l app=seat-lock-service
```

```plaintext
NAME                                 READY   STATUS    RESTARTS      AGE
seat-lock-service-5f6c8d7b9-4jkxp    1/1     Running   0             6d
seat-lock-service-5f6c8d7b9-8wqzn    1/1     Running   1 (12m ago)   6d
seat-lock-service-5f6c8d7b9-c2hvl    1/1     Running   0             6d
seat-lock-service-5f6c8d7b9-m7rtd    1/1     Running   0             6d
seat-lock-service-5f6c8d7b9-xp4ns    1/1     Running   0             6d
```

```bash
oc describe pod seat-lock-service-5f6c8d7b9-8wqzn -n booking | grep -A4 'Last State'
oc get events -n booking --field-selector involvedObject.name=seat-lock-service-5f6c8d7b9-8wqzn
```

```plaintext
    Last State:     Terminated
      Reason:       Error
      Exit Code:    143
      Started:      Tue, 24 Nov 2026 01:02:11 +0530
      Finished:     Mon, 30 Nov 2026 02:31:48 +0530
LAST SEEN   TYPE      REASON      OBJECT                                  MESSAGE
12m         Warning   Unhealthy   pod/seat-lock-service-5f6c8d7b9-8wqzn   Liveness probe failed: Get "http://10.130.0.57:8080/livez": context deadline exceeded (Client.Timeout exceeded while awaiting headers)
12m         Normal    Killing     pod/seat-lock-service-5f6c8d7b9-8wqzn   Container seat-lock-service failed liveness probe, will be restarted
```

Exit code 143 means the JVM exited on SIGTERM. A 137 would mean it ignored SIGTERM and was killed by SIGKILL. The `context deadline exceeded` message means the probe got no answer within 3 seconds, which matches stuck threads. To see why, read the log of the container that was killed, not the new one:

```bash
oc logs seat-lock-service-5f6c8d7b9-8wqzn -n booking --previous | tail -20
```

Shaurya's final setup, step by step:

1. **Separate the endpoints:** liveness on `/livez`, readiness on `/readyz`, neither checking PostgreSQL.
2. **Serve them on the main port:** so stuck customer threads also block the probe.
3. **Pick the numbers:** every 10 seconds, timeout 3, failureThreshold 3, about 30 seconds to restart.
4. **Test the bad case:** call a test only endpoint in staging that blocks every request thread, and confirm exactly one restart.
5. **Test the good case:** stop the staging database for 60 seconds and confirm RESTARTS stays at 0.
6. **Alert on restarts:** page if any container restarts more than 3 times in 15 minutes, so a restart loop is never silent.

> 💡 **What changed**
> 
> The library bug was still there, and the team fixed it properly a month later. But in the meantime a hung pod cost about 30 seconds of reduced capacity instead of six hours, and a database failover no longer took the whole service down.

---

## 8. Common Myths

**✅ Pros**

- Reality: liveness restarts only the container, in the same pod on the same node.
- Reality: a liveness check on a shared dependency turns its outage into your outage.
- Reality: a process can be running with an open port and still never answer.
- Reality: many simple apps that crash cleanly on errors do not need liveness at all.

**❌ Cons**

- Myth: a failed liveness probe deletes the pod and schedules a new one.
- Myth: liveness should check everything the app depends on.
- Myth: if the process is running, the app is alive.
- Myth: every container must have a liveness probe.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Liveness on the full health endpoint | A database blip restarts every pod | Use a cheap /livez that checks only the app itself |
| Same probe settings for liveness and readiness | Pods restart when they only needed a rest | Make liveness slower to fail than readiness |
| initialDelaySeconds shorter than boot time | Pods are killed mid boot and crash loop | Use a startup probe for slow boots |
| timeoutSeconds left at 1 on a JVM app | A GC pause triggers a restart | Use 2 to 5 seconds and failureThreshold 3 |
| Probe on a separate management port | Stuck customer threads go unnoticed | Serve /livez on the main server port |

---

## 10. Interview Questions on This Topic

Interviewers use liveness to see whether you have caused or fixed a restart storm in real life.

| Question | What a strong answer includes |
|---|---|
| What does a liveness probe do? | Restarts the container after failureThreshold failures; same pod, same node |
| Liveness vs readiness? | Liveness restarts; readiness only removes from endpoints |
| Should liveness check the database? | No; shared dependency failures restart every pod and cause a storm |
| Pods restart every few minutes after a release. How do you debug? | describe for Last State and events, oc logs --previous, compare boot time with probe timing |
| What do exit codes 143 and 137 tell you? | 143 exited on SIGTERM, 137 was SIGKILLed, often after the grace period or OOM |

#### A weak answer and a strong one

> A liveness probe checks if the app is healthy, including the database, and restarts it if anything is down.

> A liveness probe catches containers that are stuck for good, like a deadlock, and restarts them in place. I keep it cheap and local: a /livez endpoint on the main port, no database or downstream checks, every 10 seconds with a 3 second timeout and 3 failures. We once pointed liveness at the full health endpoint, and a 40 second database failover restarted all 5 pods and caused a 4 minute outage, so now dependencies only affect alerts.

The weak answer describes exactly the setup that causes restart storms. The strong one explains the boundary and shows the lesson was learned the hard way.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local. You will watch liveness restart a container that you break on purpose.

- **Step 1:** create an app: `oc create deployment live --image=registry.access.redhat.com/ubi9/httpd-24`.
- **Step 2:** add an exec probe: `oc set probe deployment/live --liveness --initial-delay-seconds=10 --period-seconds=5 --failure-threshold=3 -- cat /tmp/alive`. Then run `oc exec deploy/live -- touch /tmp/alive` soon after the new pod starts, before the first few checks run.
- **Step 3:** break it: `oc exec deploy/live -- rm /tmp/alive`, and watch `oc get pods -w`. In about 15 seconds RESTARTS goes up, and since the new container has no `/tmp/alive` either, it keeps restarting into CrashLoopBackOff.
- **Step 4:** read `oc describe pod` for the Unhealthy and Killing events and the Last State exit code, then clean up with `oc delete deployment live`.

---

## 12. Key Takeaways

- A liveness probe restarts a container that is stuck for good; it never reschedules the pod.
- Repeated failures lead to CrashLoopBackOff, with back off waits that grow up to 5 minutes.
- Check only what a restart of this one container can fix; leave databases and outside APIs out.
- Serve /livez on the main port so stuck request threads also fail the probe.
- Debug restarts with oc describe pod, the events and oc logs --previous.
- Next up is **Startup probes**, which protect slow booting apps so liveness can stay strict without killing pods during boot.
