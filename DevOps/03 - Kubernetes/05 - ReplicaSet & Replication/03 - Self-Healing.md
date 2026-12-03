# Self-Healing

*Kubernetes › ReplicaSet & Replication*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-self-healing

Harsh was an SRE at a logistics company in Gurugram that tracked about 2 lakh parcel deliveries a day. The `tracking-api` service ran 6 Pods on Kubernetes. One night at 2:15 AM, a thread pool deadlock froze 3 of those Pods. The Java process was still alive and the port was still open, but every request simply hung for 30 seconds and timed out.

Kubernetes did nothing. All 6 Pods showed *Running* and *1/1 Ready*, because the only health check was a TCP check on port 8080, and the port still accepted connections. Half of all tracking requests failed for over two hours. Around 18,000 customers saw "tracking unavailable" before Harsh woke up at 4:20 AM, saw the alerts and deleted the three frozen Pods by hand. The next morning the team lead asked a fair question: "Isn't Kubernetes supposed to heal itself?" It is, but only for failures it can see.

![Map of this topic. A black header node, Self-Healing, points to six parts. Container restarts, the kubelet tries again. Health probes, liveness, readiness and startup. Lost Pods, the ReplicaSet replaces them. Dead nodes, Pods move elsewhere. Its limits, what it cannot fix. And interview questions, what they really ask.](../images/kubernetes-self-healing/1796028850936-274907361.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Self-Healing Means

> 💡 **In one line**
> 
> Self-healing is Kubernetes noticing that what is running no longer matches what you declared, and fixing it automatically by restarting containers, replacing Pods or moving them off failed nodes, without a human.

Self-healing is not magic and it is not one feature. It is the same reconciliation idea you saw with ReplicaSets, applied at three levels: the container, the Pod and the node. Each level has a different component watching, and each reacts in its own way.

The important word is **notice**. Kubernetes can only heal what it can detect. A crashed process is easy to detect. A frozen process that still holds its port open is invisible unless you tell Kubernetes how to check it. That is exactly the gap Harsh fell into.

> Kubernetes heals what it can see. Your job is to make failures visible.

---

## 2. The Three Layers of Healing

When something goes wrong, the first question is which layer reacted. The answer tells you where to look.

![Three rows of self-healing. First row: a container crashes or fails its liveness probe, the kubelet, highlighted in yellow, restarts it in place, and the result in black is the same Pod with a higher RESTARTS count. Second row: a Pod is deleted or evicted, the ReplicaSet, highlighted in yellow, creates a new Pod, and the result is a new Pod with a new name and IP. Third row: a node stops sending heartbeats, the node controller, highlighted in yellow, taints it and then evicts its Pods, and the result is Pods rebuilt on healthy nodes.](../images/kubernetes-self-healing/1796028851820-992858674.png)

*Three failure types, three different components reacting.*

| Failure | Who reacts | What you see | Typical time to heal |
|---|---|---|---|
| Container process exits | kubelet on the same node | Same Pod name, RESTARTS goes up | Seconds, longer with backoff |
| Liveness probe fails | kubelet on the same node | Unhealthy and Killing events | periodSeconds times failureThreshold |
| Pod deleted or evicted | ReplicaSet controller | New Pod name and new IP | A few seconds plus image pull |
| Node goes down | Node controller, then ReplicaSet | Node NotReady, Pods rebuilt elsewhere | About 5 to 6 minutes by default |

---

## 3. Layer One: Restarting Crashed Containers

Every Pod has a `restartPolicy`. For Pods made by a Deployment it is always `Always`, so whenever a container exits, the kubelet on that node starts it again inside the same Pod. No controller is involved and the Pod keeps its name and IP.

The outputs below are from a Kubernetes 1.31 cluster; your names and times will differ.

```bash
kubectl get pods -l app=tracking-api | head -4
kubectl get pod tracking-api-6d8f7b9c4d-q7wzk -o jsonpath='{.status.containerStatuses[0].lastState.terminated.reason}{"\n"}'
```

*The first command shows the first three of the six Pods. The second asks why the container died the last time.*

```plaintext
NAME                            READY   STATUS             RESTARTS      AGE
tracking-api-6d8f7b9c4d-2xlnv   1/1     Running            0             3d
tracking-api-6d8f7b9c4d-q7wzk   0/1     CrashLoopBackOff   5 (82s ago)   3d
tracking-api-6d8f7b9c4d-v9kmt   1/1     Running            0             3d
OOMKilled
```

If a container keeps dying, the kubelet waits longer between attempts: about 10 seconds, then 20, then 40, doubling up to a cap of 5 minutes. That wait is what **CrashLoopBackOff** means. It is not a separate failure, it is the kubelet protecting the node from a restart storm. If the container then runs fine for 10 minutes, the delay resets.

> **Note**
> 
> CrashLoopBackOff is a symptom, not a cause. The cause is in `kubectl logs --previous` and in the lastState reason, such as OOMKilled or Error with an exit code.

---

## 4. Health Probes: Teaching Kubernetes What Broken Looks Like

A process that hangs never exits, so layer one never fires. Probes fix that. The kubelet runs them on a schedule against each container.

- **Liveness probe:** is the container still working? If it fails `failureThreshold` times in a row, the kubelet kills and restarts the container.
- **Readiness probe:** can it take traffic right now? If it fails, the Pod is removed from Service endpoints but not restarted.
- **Startup probe:** has the app finished starting? Liveness and readiness wait until it passes, so slow starting apps are not killed during boot.

![Liveness probe flow from top to bottom. The kubelet probes /healthz every 10 seconds. A yellow decision asks whether there were 3 failures in a row. If no, the container is healthy and probing continues. If yes, the kubelet kills the container with SIGTERM and then SIGKILL. It restarts in the same Pod, highlighted in yellow, and RESTARTS goes up by 1. The final black node says if it is still failing, the Pod goes into CrashLoopBackOff with waits of up to 5 minutes.](../images/kubernetes-self-healing/1796028852635-484955283.png)

*A liveness probe turns a silent hang into a restart the kubelet can act on.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking-api
spec:
  replicas: 6
  selector:
    matchLabels:
      app: tracking-api
  template:
    metadata:
      labels:
        app: tracking-api
    spec:
      containers:
        - name: api
          image: registry.example.com/tracking-api:3.8.1
          ports:
            - containerPort: 8080
          startupProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
            failureThreshold: 30
          livenessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 10
            timeoutSeconds: 2
            failureThreshold: 3
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
            failureThreshold: 2
          resources:
            requests:
              cpu: 250m
              memory: 768Mi
            limits:
              memory: 768Mi
```

*tracking-api.yaml. The startup probe gives the JVM up to 150 seconds to boot. After that, a hang is detected in about 30 seconds.*

Keep `/healthz` cheap and local: it should answer only if the app's own request threads are working. Do not make it check the database. If the database has a blip and every liveness probe fails, Kubernetes restarts every Pod at once and turns a small problem into an outage. Dependency checks belong in readiness, if anywhere.

```bash
kubectl describe pod tracking-api-6d8f7b9c4d-2xlnv | tail -4
```

```plaintext
  Type     Reason     Age                From     Message
  ----     ------     ----               ----     -------
  Warning  Unhealthy  41s (x3 over 61s)  kubelet  Liveness probe failed: Get "http://10.244.2.31:8080/healthz": context deadline exceeded (Client.Timeout exceeded while awaiting headers)
  Normal   Killing    41s                kubelet  Container api failed liveness probe, will be restarted
```

---

## 5. Layer Two: Replacing Lost Pods

Sometimes the whole Pod disappears: someone deletes it, the node runs short of memory and evicts it, or a drain removes it for maintenance. The kubelet cannot restart something that no longer exists. Here the ReplicaSet controller notices it has 5 Pods instead of 6 and creates a new one from the template.

```bash
kubectl delete pod tracking-api-6d8f7b9c4d-v9kmt
kubectl get pods -l app=tracking-api -o wide | head -4
```

```plaintext
pod "tracking-api-6d8f7b9c4d-v9kmt" deleted
NAME                            READY   STATUS    RESTARTS      AGE   IP            NODE       NOMINATED NODE   READINESS GATES
tracking-api-6d8f7b9c4d-2xlnv   1/1     Running   1 (9m ago)    3d    10.244.2.31   worker-2   <none>           <none>
tracking-api-6d8f7b9c4d-q7wzk   1/1     Running   6 (4m ago)    3d    10.244.1.17   worker-1   <none>           <none>
tracking-api-6d8f7b9c4d-rp4kd   1/1     Running   0             9s    10.244.3.22   worker-3   <none>           <none>
```

The new Pod has a new name and a new IP. That is the fingerprint of layer two. It is also why clients should reach Pods through a Service, never by Pod IP. A bare Pod, created without any controller, gets none of this. Delete it and it is gone for good. The next topic goes deep into exactly how this replacement works.

---

## 6. Layer Three: Surviving a Dead Node

If a whole node loses power or network, its kubelet stops sending heartbeats. The node controller in the control plane waits for a grace period of about 40 to 50 seconds, depending on the version, then marks the node *NotReady* or *Unknown* and adds a `NoExecute` taint.

```bash
kubectl get nodes
kubectl describe pod tracking-api-6d8f7b9c4d-q7wzk | grep -A1 Tolerations
```

```plaintext
NAME       STATUS     ROLES    AGE   VERSION
worker-1   NotReady   <none>   61d   v1.31.4
worker-2   Ready      <none>   61d   v1.31.4
worker-3   Ready      <none>   61d   v1.31.4
Tolerations:                 node.kubernetes.io/not-ready:NoExecute op=Exists for 300s
                             node.kubernetes.io/unreachable:NoExecute op=Exists for 300s
```

Every Pod gets those two tolerations by default, which means: stay bound to a broken node for 300 seconds in case it comes back, then get evicted. After eviction, the ReplicaSet sees fewer Pods and creates replacements, and the scheduler puts them on healthy nodes. So a node failure heals in roughly 5 to 6 minutes unless you shorten `tolerationSeconds` for that workload.

> **Note**
> 
> StatefulSet Pods on an unreachable node are not replaced automatically, because Kubernetes cannot be sure the old Pod has really stopped writing. They wait until the node returns or an admin confirms it is gone.

---

## 7. What Self-Healing Cannot Fix

| Problem | Why healing does not help | What does help |
|---|---|---|
| A bug that crashes on every start | Restarts repeat the same crash | Roll back the image, fix the code |
| A hang with no liveness probe | Kubernetes sees a running process | An HTTP liveness probe on a real endpoint |
| Bare Pods | No controller exists to replace them | Always use a Deployment or similar |
| Too little cluster capacity | Replacements stay Pending | Spare capacity or a cluster autoscaler |
| Broken config or Secret | New Pods read the same bad value | Fix the config and roll out again |

---

## 8. Harsh's Outage, Done Properly

The team spent one afternoon on the fix, and Harsh wrote it up as a short checklist for every service.

1. **Add a real health endpoint:** `/healthz` runs a tiny task on the same request thread pool, so a deadlock makes it time out.
2. **Add probes:** a startup probe for the slow JVM boot, a liveness probe on `/healthz` and a readiness probe on `/ready`.
3. **Test the hang:** in staging, trigger the deadlock on purpose and confirm the kubelet restarts the container in about 30 seconds.
4. **Test a lost Pod:** delete one Pod and watch the ReplicaSet bring the count back to 6.
5. **Test a lost node:** stop the kubelet on one staging node and time how long the Pods take to reappear elsewhere.
6. **Alert on restarts:** page someone when RESTARTS climbs fast, because healing hides problems as well as fixing them.

Three weeks later the deadlock hit again at 1:40 AM. Two Pods failed their liveness probes, the kubelet restarted them in 34 seconds, and the readiness probe kept traffic away until they were back. Nobody was woken up. The restart alert opened a ticket, and the team fixed the deadlock itself in the next sprint.

> 💡 **What changed**
> 
> Kubernetes did not get smarter. Harsh told it what broken looks like. Self-healing is only as good as the signals you give it, and only as safe as the alerts that tell you it is happening.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: Kubernetes heals only failures it can detect, so probes matter.
- Reality: a restart buys time; the root cause still needs fixing.
- Reality: node failures take about 5 minutes to heal by default.
- Reality: only Pods owned by a controller are replaced when lost.

**❌ Cons**

- Myth: Kubernetes automatically knows when an app is broken.
- Myth: if Pods restart on their own, there is nothing to fix.
- Myth: a dead node's Pods move instantly to other nodes.
- Myth: every Pod comes back after it is deleted.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Liveness probe checks the database | A database blip restarts every Pod | Check only the app itself in liveness |
| No startup probe on a slow app | Liveness kills it during boot, forever | Add a startup probe with enough failureThreshold |
| Same endpoint and timing for both probes | Pods are restarted when they only needed a rest | Readiness reacts fast, liveness more patiently |
| Ignoring a rising restart count | Real bugs hide behind quiet restarts | Alert on restarts and read logs --previous |
| Running bare Pods in production | A deleted Pod never comes back | Use a Deployment, even for one replica |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it shows whether you have run real services.

| Question | What a strong answer includes |
|---|---|
| What does self-healing mean in Kubernetes? | Three layers: kubelet restarts, ReplicaSet replacement, node eviction and rescheduling |
| Liveness vs readiness probe? | Liveness restarts the container; readiness only removes the Pod from Service endpoints |
| What is CrashLoopBackOff? | Repeated crashes with growing waits up to 5 minutes; check logs --previous and lastState |
| How long until Pods leave a dead node? | Node grace period, then 300 second default tolerations, then rescheduling |
| Why should liveness not check the database? | A shared dependency failure would restart every Pod at once |

#### A weak answer and a strong one

> Kubernetes restarts Pods automatically when they fail, so the application stays up.

> It works at three levels. The kubelet restarts crashed containers in place, with backoff if they keep crashing. A ReplicaSet replaces Pods that are deleted or evicted. When a node dies, the Pods are evicted after the 300 second toleration and rebuilt elsewhere. But it only sees what you expose, so I add liveness probes for hangs, readiness probes for traffic, and alert on restart counts.

The strong answer names the components, gives real timings and shows the candidate knows healing has limits.

---

## 11. Try This Today

All of this runs for free on kind or minikube in about 25 minutes.

- **Layer one:** run `kubectl run crash --image=busybox:1.36 --restart=Always -- sh -c 'sleep 5; exit 1'` and watch RESTARTS and CrashLoopBackOff with `kubectl get pod crash -w`.
- **Probes:** create an nginx Deployment with a liveness probe on path `/missing`, then read the Unhealthy and Killing events with `kubectl describe pod`.
- **Layer two:** delete a Pod of a 3 replica Deployment and compare names and IPs with `kubectl get pods -o wide`.
- **Layer three:** on a 2 node kind cluster, run `docker stop kind-worker`, watch `kubectl get nodes -w`, and time how long the Pods take to move.
- **Clean up:** `kind delete cluster` when you are done.

---

## 12. Key Takeaways

- Self-healing works at three layers: the kubelet restarts containers, the ReplicaSet replaces Pods, and node failures trigger eviction and rescheduling.
- CrashLoopBackOff is the kubelet waiting longer between restarts, up to 5 minutes.
- Liveness probes catch hangs, readiness probes guard traffic, startup probes protect slow boots.
- A dead node's Pods move after about 5 to 6 minutes by default, and only controller owned Pods come back.
- Healing hides problems too, so alert on restarts and fix the root cause.
- Next up is **Pod Replacement**, which follows a single lost Pod step by step as the ReplicaSet creates its replacement.
