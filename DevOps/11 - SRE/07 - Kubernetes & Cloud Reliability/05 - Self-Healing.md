# Self-Healing

*SRE › Kubernetes & Cloud Reliability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-self-healing

Shanaya was an SRE at an edtech company in Pune that ran live classes for about 18,000 school students every evening. The `notify-svc` service, written in Node.js, sent class reminders and "your teacher is live" alerts. It had a slow memory leak. Every 6 or 7 hours the process would freeze: still running, still listed as *Running* in Kubernetes, but answering nothing.

Because the process never actually died, Kubernetes saw nothing wrong. Three nights a week the on call phone rang around 2 AM, and someone ran `kubectl rollout restart` by hand. One Monday the freeze hit at 6:55 PM, five minutes before the biggest class of the week, and nobody noticed for 40 minutes. Thousands of students never got the join link. Shanaya was asked a simple question in the review: "Kubernetes is supposed to heal itself. Why didn't it?"

![Map of this topic. At the top is a black header node, Self-Healing, pointing to six parts. Layers of healing, container, pod, node and VM. Health probes, liveness, readiness and startup. Crash loops, backoff and exit codes. When it hides bugs, restart trend alerts. Self-healing at work, Shanaya's 2 AM restarts. And interview questions, what they really ask, shown in grey.](../images/sre-self-healing/1796025505056-799958249.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Self-Healing Actually Is

> 💡 **In one line**
> 
> Self-healing is the ability of a platform to notice that something has failed, a container, a pod, a node or a whole machine, and bring it back to the desired state on its own, without a human being paged.

Kubernetes is built on **desired state**. You declare "3 replicas of this pod, each passing its health check", and controllers keep comparing that with what is actually running. When the two differ, they act. That loop is the heart of self-healing.

The catch is in Shanaya's question. Kubernetes can only heal what it can *detect*. A crashed process is easy to detect. A frozen process that is still alive is invisible unless you tell Kubernetes how to check it. That is what health probes are for.

---

## 2. The Layers of Self-Healing

Healing happens at several layers, each covering failures the layer below cannot handle.

![Two rows showing the layers of self-healing. First row from left to right: something fails, a hang, a crash or a dead node. The kubelet restarts the container, highlighted in yellow. The ReplicaSet replaces lost pods. Second row: the scheduler places pods on healthy nodes, highlighted in yellow, and the cloud layer replaces the failed VM, shown in black.](../images/sre-self-healing/1796025506284-142849403.png)

*Each layer catches what the one before it cannot fix.*

| Failure | Who notices | What happens |
|---|---|---|
| Process crashes | kubelet sees the container exit | Container restarted in the same pod |
| Process hangs | kubelet, only if a liveness probe exists | Container killed and restarted |
| App not ready yet | kubelet via the readiness probe | Pod removed from Service endpoints, no restart |
| Pod deleted or evicted | ReplicaSet controller | New pod created to match the replica count |
| Node dies | Node controller marks it NotReady | Pods evicted after a timeout and rescheduled |
| VM fails a health check | EC2 Auto Scaling or a managed node group | Instance terminated and replaced |

---

## 3. Health Probes: Teaching Kubernetes What Healthy Means

A probe is a check the kubelet runs against your container on a schedule. It can be an HTTP GET, a TCP connection, a gRPC health check or a command run inside the container.

| Probe | Question it asks | On failure |
|---|---|---|
| Liveness | Is this process stuck beyond saving? | Container is killed and restarted |
| Readiness | Can this pod take traffic right now? | Pod stops receiving Service traffic |
| Startup | Has the app finished starting? | Liveness and readiness wait until it passes |

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: notify-svc
  namespace: live
spec:
  replicas: 3
  selector:
    matchLabels:
      app: notify-svc
  template:
    metadata:
      labels:
        app: notify-svc
    spec:
      containers:
        - name: notify
          image: registry.example.in/notify-svc:2.8.1
          ports:
            - containerPort: 3000
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
          startupProbe:
            httpGet:
              path: /healthz
              port: 3000
            periodSeconds: 5
            failureThreshold: 24
          livenessProbe:
            httpGet:
              path: /healthz
              port: 3000
            periodSeconds: 10
            timeoutSeconds: 2
            failureThreshold: 3
          readinessProbe:
            httpGet:
              path: /ready
              port: 3000
            periodSeconds: 5
            failureThreshold: 2
```

*The startup probe allows up to 2 minutes to boot. After that, three failed liveness checks in a row, about 30 seconds, restart the container.*

- **/healthz:** should only check the process itself, for example that the event loop answers. Keep it cheap and local.
- **/ready:** can check that the app has what it needs to serve, such as a warmed cache or a database connection.
- **failureThreshold:** how many failures in a row before acting. Too low and a single slow response restarts healthy pods.

> **Note**
> 
> Never make a liveness probe depend on a database or another service. If the database slows down, every pod fails liveness at once, Kubernetes restarts all of them together, and a small slowdown becomes a full outage.

When a liveness probe catches a frozen process, the pod events tell you plainly. This is from a staging cluster on Kubernetes 1.33; your timings will differ.

```bash
kubectl describe pod notify-svc-7d9c8b6f5-2xkqp -n live | tail -2
```

```plaintext
  Warning  Unhealthy  41s (x3 over 21s)  kubelet  Liveness probe failed: Get "http://10.0.2.41:3000/healthz": context deadline exceeded (Client.Timeout exceeded while awaiting headers)
  Normal   Killing    41s                kubelet  Container notify failed liveness probe, will be restarted
```

---

## 4. Crash Loops and Backoff

Pods in a Deployment use `restartPolicy: Always`, so the kubelet restarts any container that exits. If it keeps crashing, the kubelet waits longer each time so a broken app does not burn the node.

![Two rows showing a crash loop. First row from left to right: the container exits, OOMKilled with exit code 137. The kubelet restarts it because restartPolicy is Always. It crashes again with the same bug and the same result, highlighted in yellow. Second row: the backoff doubles from 10 seconds up to 5 minutes, highlighted in yellow, and the pod shows CrashLoopBackOff, meaning a human must now look, shown in black.](../images/sre-self-healing/1796025507087-498087000.png)

*Restarting fixes transient failures. It cannot fix a bug that happens every time.*

By default the delay starts at 10 seconds and doubles up to 5 minutes. It resets once a container runs for 10 minutes without crashing. `CrashLoopBackOff` is not an error itself; it is the kubelet saying "I am waiting before trying again".

```bash
kubectl get pods -n live
kubectl describe pod notify-svc-7d9c8b6f5-9wtmz -n live | grep -A 6 'Last State'
kubectl logs notify-svc-7d9c8b6f5-9wtmz -n live --previous | tail -2
```

```plaintext
NAME                         READY   STATUS             RESTARTS       AGE
notify-svc-7d9c8b6f5-2xkqp   1/1     Running            1 (9m ago)     3h
notify-svc-7d9c8b6f5-9wtmz   0/1     CrashLoopBackOff   6 (2m14s ago)  14m
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Mon, 30 Nov 2026 18:41:02 +0530
      Finished:     Mon, 30 Nov 2026 18:43:37 +0530
    Ready:          False
    Restart Count:  6
<--- Last few GCs --->
FATAL ERROR: Reached heap limit Allocation failed - JavaScript heap out of memory
```

- **Exit code 137:** the process was killed with SIGKILL. With reason `OOMKilled`, it went over its memory limit.
- **Exit code 1:** the app exited with an error. The logs from `--previous` usually say why.
- **RESTARTS 6 (2m14s ago):** six restarts so far, the last one 2 minutes and 14 seconds ago.

---

## 5. When a Whole Node Dies

If a node stops reporting, the node controller marks it `NotReady` within about a minute. Pods on it are not moved immediately, because a short network blip should not trigger a mass reshuffle. Every pod gets a default toleration of 300 seconds for `not-ready` and `unreachable` taints. After 5 minutes the pods are evicted and the ReplicaSet creates replacements on healthy nodes.

For a stateless API, 5 minutes of reduced capacity may be too long. You can shorten it per workload in the pod spec:

```yaml
tolerations:
  - key: node.kubernetes.io/unreachable
    operator: Exists
    effect: NoExecute
    tolerationSeconds: 60
  - key: node.kubernetes.io/not-ready
    operator: Exists
    effect: NoExecute
    tolerationSeconds: 60
```

*Pods leave a dead node after 60 seconds instead of 300.*

StatefulSet pods are more careful. Kubernetes will not start a replacement with the same identity until it is sure the old pod is gone, which protects data from two writers. Below Kubernetes, the cloud heals the machines. An EC2 Auto Scaling group can use load balancer health checks to replace instances that stop answering:

```bash
aws autoscaling update-auto-scaling-group \
  --auto-scaling-group-name live-workers-asg \
  --health-check-type ELB \
  --health-check-grace-period 120
```

*Replace instances that fail the load balancer health check, but give new ones 120 seconds to boot first.*

---

## 6. When Self-Healing Hides the Real Problem

Self-healing has a dark side. A service that restarts 140 times a day can look perfectly fine on the dashboard while users keep hitting errors in the seconds around each restart. The restarts treat the symptom and hide the bug. So SREs page on crash loops and open tickets on restart trends.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: self-healing-alerts
  namespace: monitoring
spec:
  groups:
    - name: self-healing
      rules:
        - alert: PodRestartingOften
          expr: increase(kube_pod_container_status_restarts_total[1h]) > 3
          for: 15m
          labels:
            severity: ticket
          annotations:
            summary: "{{ $labels.namespace }}/{{ $labels.pod }} restarted {{ $value | humanize }} times in 1h"
        - alert: PodCrashLooping
          expr: max_over_time(kube_pod_container_status_waiting_reason{reason="CrashLoopBackOff"}[5m]) >= 1
          for: 10m
          labels:
            severity: page
```

*A ticket when restarts creep up, a page when a pod stays stuck in a crash loop. Both metrics come from kube-state-metrics.*

> Self-healing buys you time. It does not buy you a fix.

---

## 7. Shanaya's Fix, Step by Step

1. **Make the hang visible:** added a cheap `/healthz` endpoint and a liveness probe, so a frozen process is restarted within about 30 seconds.
2. **Protect startup:** added a startup probe so slow boots are not killed by liveness.
3. **Stop traffic to sick pods:** added a readiness probe so a pod that is warming up gets no requests.
4. **Keep capacity:** raised replicas from 1 to 3 and spread them across zones, so one restart never takes the service down.
5. **Watch the trend:** added the restart alerts above, which showed about 4 restarts per pod per day.
6. **Fix the bug:** heap snapshots found a listener added on every reconnect and never removed. After the fix, restarts dropped to zero.

Over the next month, the 2 AM calls stopped completely, the Monday class ran with 99.98% reminder delivery, and on call hours for the team fell by about 6 a week.

> 💡 **What changed**
> 
> Kubernetes always had the power to heal the service. Shanaya gave it a way to see the failure, enough replicas to absorb a restart, and an alert that turned silent restarts into a bug worth fixing.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes only heals failures it can detect, so hangs need a liveness probe.
- Reality: restarts hide bugs, so a rising restart count needs investigation.
- Reality: a single replica still has downtime during every restart.
- Reality: a liveness probe that checks the database can restart every pod at once.

**❌ Cons**

- Myth: Kubernetes heals every failure out of the box.
- Myth: if pods restart on their own, there is nothing to fix.
- Myth: self-healing means one replica is enough.
- Myth: a deeper liveness check is always a safer liveness check.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No liveness probe | Frozen processes stay Running forever | Add a cheap local liveness check |
| Liveness checks dependencies | A slow database restarts every pod | Put dependency checks in readiness only |
| No startup probe for slow apps | Liveness kills the app before it boots | Use a startup probe with enough failures allowed |
| Same endpoint and timing for all probes | Pods flap between ready and restarting | Tune liveness to be slower and more forgiving |
| Paging on every single restart | Alert fatigue, real crash loops get ignored | Ticket on trends, page on CrashLoopBackOff |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Liveness vs readiness probe? | Restart the container vs remove from Service endpoints |
| What does CrashLoopBackOff mean? | Repeated crashes, exponential backoff from 10 s to 5 min, check logs --previous |
| What is exit code 137? | SIGKILL, often OOMKilled after crossing the memory limit |
| What happens when a node dies? | NotReady, 300 second default toleration, eviction, rescheduling |
| Can self-healing be harmful? | It masks bugs and bad probes cause cascades; alert on restart trends |

#### A weak answer and a strong one

> Kubernetes is self-healing, so if a pod crashes it just comes back automatically.

> Kubernetes heals what it can detect. The kubelet restarts crashed containers and uses liveness probes to catch hangs, readiness probes keep traffic away from pods that are not ready, and ReplicaSets replace lost pods. I keep liveness checks local, alert on restart trends, and once traced a quiet restart trend to a memory leak the restarts had been hiding.

The strong answer names who detects each failure, separates the three probes and admits that self-healing can hide bugs. Interviewers listen for that last part.

---

## 11. Try This Today

Watch each layer heal in about 30 minutes on a free local cluster with kind.

- **Create a cluster:** run `kind create cluster --name heal-lab`.
- **Liveness in action:** apply the `exec-liveness.yaml` example from the Kubernetes probes guide, where the container deletes its health file after 30 seconds. Watch `kubectl get pod liveness-exec --watch` and see RESTARTS climb.
- **ReplicaSet in action:** run `kubectl create deployment web --image=nginx:1.27 --replicas=3`, delete one pod and watch a new one appear.
- **Crash loop in action:** run `kubectl run crash --image=busybox:1.36 -- /bin/sh -c "exit 1"` and note the growing gaps between restarts.
- **Read the evidence:** use `kubectl describe pod` and `kubectl logs --previous` to explain each restart in one sentence.

---

## 12. Key Takeaways

- Self-healing is a desired state loop: controllers notice a difference and fix it without a human.
- Kubernetes can only heal what it detects, so hangs need a liveness probe.
- Liveness restarts, readiness removes traffic, startup protects slow boots.
- CrashLoopBackOff means the restart cannot fix the bug; read the exit code and previous logs.
- Alert on restart trends, because silent restarts hide real problems.
- Next up is **Load Balancing**, which shows how traffic is spread across the healthy pods and servers that self-healing keeps alive.
