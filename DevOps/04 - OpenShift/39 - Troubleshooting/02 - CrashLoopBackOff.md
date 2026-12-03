# CrashLoopBackOff

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-crashloopbackoff

Esha was a backend engineer at a health tech company in Hyderabad that sends appointment reminders for about 300 clinics. The team was moving its reminder service, a Spring Boot app called `notifier`, from two old virtual machines to OpenShift. On the VMs it had run for three years without trouble. On Thursday at 6 PM Esha deployed four replicas, and within a minute every pod said `CrashLoopBackOff`.

By 8 PM the restart count was 37 and 18,000 SMS reminders for Friday morning were stuck in the queue. Esha read the logs and saw nothing wrong, just the Spring banner and normal startup lines, and then the log simply stopped. Thinking it was memory, Esha doubled the memory limit. Nothing changed. Thinking the image was broken, Esha rebuilt it. Nothing changed. The app was not crashing at all. OpenShift was killing it, and the evidence was in a field Esha had not looked at yet.

![Map of this topic. A black header node reads CrashLoopBackOff and points to six parts. What it means, a waiting state, not a bug. The usual causes: config, UID, memory and probes. The backoff timer, 10 seconds doubling to 5 minutes. Reproduce with oc debug, Esha's slow starting app. Exit codes decoded: 1, 137, 143 and more. And interview questions, what they really ask.](../images/openshift-crashloopbackoff/1796028972252-731471339.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CrashLoopBackOff Actually Means

> 💡 **In one line**
> 
> CrashLoopBackOff is not an error by itself; it is the waiting state a pod shows when its container keeps stopping and the kubelet is pausing, for longer each time, before it starts the container again.

Pods made by a Deployment use `restartPolicy: Always`. Whenever the container stops, for any reason, the kubelet on the node starts it again. If it keeps stopping, the kubelet waits before each new attempt so a broken app does not burn the node's CPU in a tight loop. While it waits, STATUS shows `CrashLoopBackOff`.

So the status only tells you that the container stops repeatedly. It never tells you why. The why lives in three places: the exit code, the logs of the dead container, and the events.

![The restart loop in two rows. Top row, left to right: the container starts, with restartPolicy Always; the yellow step, the container exits from an error, an out of memory kill or a probe kill; the kubelet waits 10 seconds, doubling up to 5 minutes. Bottom row: the black node, status shows CrashLoopBackOff; the next start attempt, and the loop repeats; and the yellow node, clean for 10 minutes, where the backoff timer resets.](../images/openshift-crashloopbackoff/1796028973214-239378397.png)

*The status you see is the waiting part of the loop.*

---

## 2. The Backoff Timer

The delay starts at 10 seconds and doubles after each crash: 10, 20, 40, 80, 160 seconds, then it stays at the 5 minute cap. If a container runs for 10 minutes without stopping, the timer resets to 10 seconds.

This matters during an incident. After a few crashes, a fix may take up to 5 minutes to show, because the kubelet is still waiting out its delay. A rollout with the fix creates new pods, and new pods start with a fresh timer, which is why fixing the Deployment beats waiting on old pods.

---

## 3. Reading the Evidence

```bash
oc project health-prod
oc get pods -l app=notifier
```

On an OpenShift 4.18 cluster the output looked like this; your names and counts will differ.

```plaintext
NAME                        READY   STATUS             RESTARTS         AGE
notifier-5c7d9f6b8-kq2xd    0/1     CrashLoopBackOff   37 (2m14s ago)   2h4m
notifier-5c7d9f6b8-m4wzt    0/1     CrashLoopBackOff   37 (1m51s ago)   2h4m
notifier-5c7d9f6b8-r8pnc    0/1     Running            38 (12s ago)     2h4m
notifier-5c7d9f6b8-v6hxj    0/1     CrashLoopBackOff   37 (3m02s ago)   2h4m
```

Notice one pod shows `Running`. It is simply in the short window between a restart and the next stop. A crash looping pod flips between the two states, so do not be fooled by one healthy looking line.

```bash
oc describe pod notifier-5c7d9f6b8-kq2xd
```

```plaintext
    State:          Waiting
      Reason:       CrashLoopBackOff
    Last State:     Terminated
      Reason:       Error
      Exit Code:    143
      Started:      Thu, 26 Nov 2026 20:01:12 +0530
      Finished:     Thu, 26 Nov 2026 20:01:43 +0530
    Ready:          False
    Restart Count:  37
    Liveness:       http-get http://:8080/actuator/health/liveness delay=10s timeout=1s period=10s #success=1 #failure=3
Events:
  Type     Reason     Age                   From     Message
  ----     ------     ----                  ----     -------
  Warning  Unhealthy  2m30s (x111 over 2h)  kubelet  Liveness probe failed: Get "http://10.129.2.18:8080/actuator/health/liveness": dial tcp 10.129.2.18:8080: connect: connection refused
  Normal   Killing    2m30s (x37 over 2h)   kubelet  Container notifier failed liveness probe, will be restarted
  Warning  BackOff    41s (x420 over 2h)    kubelet  Back-off restarting failed container notifier in pod notifier-5c7d9f6b8-kq2xd_health-prod(3f0c9a7e-5b1d-4c2e-9a61-7d2b8e4f1c05)
```

Read *Last State* first. The container lived 31 seconds and exited with code 143. The events say why: the liveness probe was refused three times and the kubelet killed the container. The app never had a chance to finish starting.

For many pods at once, Esha later wrote a small read only script that prints restarts, exit code and reason for every pod behind a label:

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: crash-report.sh <namespace> <label>}"
selector="${2:?usage: crash-report.sh <namespace> <label>}"

printf '%-34s %-9s %-6s %s\n' POD RESTARTS EXIT REASON
for pod in $(oc get pods -n "$ns" -l "$selector" -o name); do
  restarts=$(oc get "$pod" -n "$ns" -o jsonpath='{.status.containerStatuses[0].restartCount}')
  code=$(oc get "$pod" -n "$ns" -o jsonpath='{.status.containerStatuses[0].lastState.terminated.exitCode}')
  reason=$(oc get "$pod" -n "$ns" -o jsonpath='{.status.containerStatuses[0].lastState.terminated.reason}')
  printf '%-34s %-9s %-6s %s\n' "${pod#pod/}" "$restarts" "${code:--}" "${reason:--}"
done

```

*Run it as `./crash-report.sh health-prod app=notifier`.*

```plaintext
POD                                RESTARTS  EXIT   REASON
notifier-5c7d9f6b8-kq2xd           37        143    Error
notifier-5c7d9f6b8-m4wzt           37        143    Error
notifier-5c7d9f6b8-r8pnc           38        143    Error
notifier-5c7d9f6b8-v6hxj           37        143    Error
```

---

## 4. Exit Codes Decoded

Codes above 128 mean the process was ended by a signal: subtract 128 to get the signal number. That one rule explains the most common codes.

| Exit code | What it usually means | Typical cause |
|---|---|---|
| 0 | The process finished normally | The command was a one off task, not a long running server |
| 1 | The app reported an error and quit | Missing config, bad env var, database unreachable at startup |
| 126 or 127 | A shell could not run or find a command | Wrong path in command or entrypoint script, missing execute bit |
| 137 | Killed by SIGKILL (128 + 9) | Reason OOMKilled means it passed its memory limit |
| 139 | Segmentation fault (128 + 11) | Native library crash or wrong CPU architecture build |
| 143 | Ended by SIGTERM (128 + 15) | Liveness probe kill or a normal stop the app handled |

> **Note**
> 
> A JVM, Node.js or Go app that handles SIGTERM may exit with 143 or even 0 after a liveness kill. Do not decide from the code alone; always read the Killing and Unhealthy events next to it.

---

## 5. The Usual Causes and Their Evidence

| Cause | Evidence you will see | Fix |
|---|---|---|
| Missing env var or config | Exit 1, error in oc logs --previous | Add the ConfigMap or Secret key, check names |
| Random UID cannot write | Exit 1, Permission denied in the logs | chgrp -R 0 and chmod -R g=u in the image |
| Memory limit too low | Reason OOMKilled, exit 137 | Raise the limit or cap the heap with MaxRAMPercentage |
| Liveness probe too early | Killing events, exit 143 or 137, short run time | Add a startupProbe for slow starting apps |
| Wrong command | Exit 126 or 127, or a StartError | Fix command and args, check the image entrypoint |
| Dependency down at start | Exit 1, connection refused to DB in logs | Retry in the app, or fix the Service name and port |

#### Logs of the container that died

Esha's first mistake was reading the current container, which had just started and had nothing useful to say. `--previous` shows the full life of the last one.

```bash
oc logs notifier-5c7d9f6b8-kq2xd --previous --tail=4
```

```plaintext
2026-11-26T14:31:14.208Z  INFO 1 --- [main] c.h.notifier.NotifierApplication : Starting NotifierApplication v1.9.2 using Java 21.0.5
2026-11-26T14:31:29.871Z  INFO 1 --- [main] o.f.core.internal.command.DbMigrate : Migrating schema "notifier" to version "42"
2026-11-26T14:31:38.502Z  INFO 1 --- [main] o.s.b.w.embedded.tomcat.TomcatWebServer : Tomcat initialized with port 8080 (http)
2026-11-26T14:31:42.977Z  INFO 1 --- [main] c.h.n.config.ProviderConfig : Loading 312 clinic SMS templates
```

No error, no stack trace, just an app still starting when it was killed. Silence at the end of the previous log, together with Killing events, is the fingerprint of a probe problem.

---

## 6. Reproduce It Safely With oc debug

When a container dies too quickly to inspect, `oc debug` starts a copy of the pod with the same image, environment and volumes, but with a shell as the command and no probes, so nothing kills it.

```bash
oc debug deployment/notifier
```

```plaintext
Starting pod/notifier-debug-x7k2p, command was: java -jar /deployments/notifier.jar
Pod IP: 10.129.2.31
If you don't see a command prompt, try pressing enter.
sh-5.1$ java -jar /deployments/notifier.jar
...
Started NotifierApplication in 74.812 seconds (process running for 76.301)
```

That one line settled it. With a CPU limit of 500 millicores, Flyway migrations and 312 templates to load, the app needed about 75 seconds to start. The liveness probe began at 10 seconds and gave up after three failures, so the kubelet killed it at around 30 seconds. On the old VMs nothing watched the app during startup, so the slow start never mattered.

> 💡 **Why more memory did not help**
> 
> Esha doubled memory, but the container was never short of memory. The reason field said Error with code 143, not OOMKilled. Changing things before reading the evidence costs time and adds new variables to an incident.

---

## 7. Esha's Fix, Done Properly

![The incident in two rows. Top row, left to right: the JVM starts and needs 75 seconds to be ready; the yellow step, liveness checks start at 10 seconds and get connection refused; after 3 failures by 30 seconds the kubelet sends SIGTERM. Bottom row: the yellow step, exit code 143 and the backoff keeps growing; a startupProbe is added with a 150 second start budget; and the black outcome, 4 of 4 pods ready and the reminders go out.](../images/openshift-crashloopbackoff/1796028974601-467235439.png)

*A liveness probe that starts before the app is ready turns a slow start into an endless restart loop.*

A **startupProbe** is built for exactly this. While it is running, liveness and readiness probes are switched off. Once it passes, normal probes take over. With `periodSeconds: 5` and `failureThreshold: 30` the app gets up to 150 seconds to start, yet a hang after startup is still caught within 30 seconds by liveness.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: notifier
  namespace: health-prod
spec:
  replicas: 4
  selector:
    matchLabels:
      app: notifier
  template:
    metadata:
      labels:
        app: notifier
    spec:
      containers:
        - name: notifier
          image: image-registry.openshift-image-registry.svc:5000/health-prod/notifier:1.9.2
          ports:
            - containerPort: 8080
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=75.0"
          startupProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            periodSeconds: 5
            failureThreshold: 30
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            periodSeconds: 10
            failureThreshold: 3
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: 8080
            periodSeconds: 10
            failureThreshold: 3
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
            limits:
              memory: 1Gi

```

*Spring Boot exposes /actuator/health/liveness and /actuator/health/readiness when actuator probes are enabled, which they are by default on Kubernetes.*

1. **Read Last State:** exit 143, reason Error, life of about 30 seconds.
2. **Read events:** Unhealthy liveness failures followed by Killing.
3. **Measure startup:** `oc debug` showed 75 seconds.
4. **Add a startupProbe** with a budget about twice the measured time, and remove the guesswork `initialDelaySeconds`.
5. **Undo the guesses:** memory went back to a sensible 1 GiB limit with the heap capped at 75 percent.
6. **Commit to Git and watch** `oc rollout status deployment/notifier`.

```bash
oc apply -f notifier-deployment.yaml
oc rollout status deployment/notifier
oc get pods -l app=notifier
```

```plaintext
deployment.apps/notifier configured
Waiting for deployment "notifier" rollout to finish: 1 of 4 updated replicas are available...
Waiting for deployment "notifier" rollout to finish: 3 of 4 updated replicas are available...
deployment "notifier" successfully rolled out
NAME                        READY   STATUS    RESTARTS   AGE
notifier-7f4b8d2c6-2lq9s    1/1     Running   0          3m12s
notifier-7f4b8d2c6-8xkfn    1/1     Running   0          2m58s
notifier-7f4b8d2c6-c5rjd    1/1     Running   0          1m47s
notifier-7f4b8d2c6-tz6wm    1/1     Running   0          1m33s
```

Zero restarts. The queue drained in 14 minutes, and all 18,000 reminders reached patients before the clinics opened on Friday.

---

## 8. Common Myths

**✅ Pros**

- Reality: CrashLoopBackOff is a waiting state; the exit code and events hold the cause.
- Reality: OOMKilled is shown explicitly in Last State; without it, memory is rarely the issue.
- Reality: a probe kill leaves clean logs that just stop, which looks like no error at all.
- Reality: a startupProbe protects slow starts without delaying failure detection later.

**❌ Cons**

- Myth: CrashLoopBackOff is a specific bug with one fix.
- Myth: when a pod crashes, raise the memory first.
- Myth: if the logs show no error, the app is fine.
- Myth: a big initialDelaySeconds is the best fix for slow apps.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading only current logs | The fresh container has logged almost nothing | Use oc logs --previous |
| Ignoring Last State | Exit code and reason are missed | Read Last State in oc describe first |
| Guessing at limits | New variables hide the real cause | Change one thing, based on evidence |
| Copying probes between apps | A fast Go probe kills a slow JVM | Measure startup and size probes for each app |
| Waiting on old pods after a fix | Backoff delays of up to 5 minutes | Roll out the fix so new pods start fresh |
| Granting anyuid for write errors | Runs as root and hides an image problem | Fix group 0 permissions in the image |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is CrashLoopBackOff? | A waiting state between restarts, restartPolicy Always, backoff 10 s doubling to 5 min |
| How do you find the cause? | Last State exit code and reason, oc logs --previous, events |
| What do exit codes 137 and 143 mean? | SIGKILL and SIGTERM; 137 with OOMKilled is a memory limit |
| The logs show no error but the pod restarts. Why? | Liveness kill during slow startup; check Killing events |
| Liveness vs readiness vs startup probe? | Restart, remove from traffic, protect slow starts |

#### A weak answer and a strong one

> CrashLoopBackOff means the app is crashing, so I increase the memory and restart the pod.

> It means the container keeps stopping and the kubelet is backing off before each restart. I read Last State in oc describe for the exit code and reason, then oc logs --previous, then events. Once I saw exit 143 with Killing events and clean logs: a Spring Boot app needed 75 seconds to start but liveness killed it at 30. oc debug confirmed the start time, and a startupProbe with a 150 second budget fixed it.

---

## 11. Try This Today

Create a crash loop on purpose on the free Red Hat Developer Sandbox or OpenShift Local, and watch the backoff grow.

- **Create it:** `oc create deployment crashy --image=registry.access.redhat.com/ubi9/ubi -- bash -c 'echo starting; sleep 5; exit 1'`.
- **Watch it:** `oc get pods -w` for five minutes and note how the gap between restarts grows.
- **Read it:** `oc describe pod` for Last State and exit code 1, then `oc logs --previous` for the word starting.
- **Change it:** edit the command to `exit 0` and see that a Deployment restarts a container even when it exits cleanly.

---

## 12. Key Takeaways

- CrashLoopBackOff is a waiting state; the kubelet backs off from 10 seconds up to 5 minutes between restarts.
- Read Last State first: the exit code and reason point at the cause.
- oc logs --previous shows the container that died; clean logs plus Killing events mean a probe kill.
- 137 with OOMKilled is memory, 143 with Killing events is a probe, 1 is usually config or a dependency.
- Use a startupProbe for slow starting apps and oc debug to measure startup safely.
- Next up is **ImagePullBackOff**, which covers why a node cannot pull an image and how to fix tags, pull secrets and registry access.
