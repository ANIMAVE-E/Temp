# Pod Lifecycle

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-lifecycle

Yuvan worked as an SRE at a payments company in Hyderabad. The payment gateway ran as six pods on Kubernetes and handled UPI requests for about 40 merchant apps. The team shipped four releases a week, and every release came with the same small, ugly spike: roughly 40 seconds of 502 errors on the load balancer dashboard. Each spike meant about 2,300 failed UPI requests. Merchants retried most of them, but support still got angry calls, and one large merchant asked for a written explanation.

The developers insisted the app was fine. The pods came up healthy, the new version worked, and nothing crashed. Yuvan suspected the trouble lived in the few seconds when old pods were being shut down, a part of Kubernetes most people never look at. To prove it, Yuvan had to learn exactly how a pod is born, how it lives and how it dies.

![Map of this topic. At the top is Pod Lifecycle. Below it are six parts: five pod phases, from Pending to Succeeded. Container states, Waiting, Running and Terminated. Pod conditions, when a pod is Ready. Restarts and backoff, CrashLoopBackOff explained. Graceful shutdown, preStop, SIGTERM and SIGKILL. And interview questions, what they really ask.](../images/kubernetes-pod-lifecycle/1796028260559-589436101.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Pod Lifecycle Is

> 💡 **In one line**
> 
> The pod lifecycle is the fixed path every pod follows from creation to deletion: a high level phase (Pending, Running, Succeeded, Failed or Unknown), a detailed state for each container, a set of conditions such as Ready, and a defined shutdown sequence when the pod is removed.

Kubernetes tracks a pod at three levels at the same time. The **phase** is a one word summary. The **container states** say what each container is doing and why. The **conditions** say whether the pod has passed specific checkpoints, the most important being whether it is ready for traffic. Reading all three together is how you debug almost any pod problem.

Remember from the last topic that a pod is never revived. Once it reaches Succeeded or Failed, it stays there until it is deleted. Containers inside a running pod can restart, but the pod itself moves only forward.

---

## 2. The Five Pod Phases

![Pod phases from top to bottom. A pod is created and stored by the API server, in black. It enters Pending while it is scheduled and images are pulled. Then Running, in yellow, once it is bound to a node and a container has started. From Running it ends in Succeeded, in black, when all containers exited with code 0, or Failed, when a container exited with a non zero code. A dotted line leads to Unknown, in grey, when the node stops reporting.](../images/kubernetes-pod-lifecycle/1796028262172-297354352.png)

*The phase is a summary. It never moves backwards.*

| Phase | What it means | Common reasons you see it |
|---|---|---|
| Pending | Accepted by the cluster, but not all containers are running yet | No node has enough CPU or memory, image still pulling, volume not attached |
| Running | Bound to a node and at least one container is running, starting or restarting | Normal state for any long running app |
| Succeeded | All containers exited with code 0 and will not restart | A Job or migration that finished |
| Failed | All containers stopped and at least one exited non zero or was killed | Job with restartPolicy Never that crashed |
| Unknown | The control plane cannot get the pod's state | Node lost network or the kubelet stopped |

Here is the catch that confuses beginners: the `STATUS` column in `kubectl get pods` is *not* the phase. kubectl shows the most useful reason it can find, such as `ContainerCreating`, `CrashLoopBackOff`, `Completed` or `Terminating`. To see the real phase, ask for it directly.

```bash
kubectl get pods
kubectl get pod pay-gateway-7f9d6c5b8-x2k4p -o jsonpath='{.status.phase}{"\n"}'
```

On a cluster with one crashing pod the output looks like this; your names will differ.

```plaintext
NAME                          READY   STATUS             RESTARTS      AGE
pay-gateway-7f9d6c5b8-m9tqd   1/1     Running            0             2d4h
pay-gateway-7f9d6c5b8-x2k4p   0/1     CrashLoopBackOff   4 (62s ago)   3m10s
Running
```

A pod stuck in CrashLoopBackOff is still in the Running phase, because its container keeps being restarted.

---

## 3. Container States Inside a Phase

Every container in a pod has one of three states, and each comes with a reason.

- **Waiting:** not running yet. Reasons include `ContainerCreating`, `ErrImagePull`, `ImagePullBackOff`, `CreateContainerConfigError` (often a missing Secret or ConfigMap) and `CrashLoopBackOff`.
- **Running:** the process is up. The state records when it started.
- **Terminated:** the process ended. It records the exit code, a reason such as `Completed`, `Error` or `OOMKilled`, and start and finish times.

```bash
kubectl describe pod pay-gateway-7f9d6c5b8-x2k4p
kubectl logs pay-gateway-7f9d6c5b8-x2k4p --previous
```

*`--previous` shows logs from the last crashed run, which is usually where the real error is.*

```plaintext
    State:          Waiting
      Reason:       CrashLoopBackOff
    Last State:     Terminated
      Reason:       Error
      Exit Code:    1
      Started:      Mon, 30 Nov 2026 11:02:14 +0530
      Finished:     Mon, 30 Nov 2026 11:02:16 +0530
    Ready:          False
    Restart Count:  4
```

| Exit code | Usual meaning | Where to look |
|---|---|---|
| 0 | Clean exit | Fine for Jobs; for a web app, check why it stopped |
| 1 | Application error | kubectl logs --previous |
| 137 | Killed with SIGKILL (128 + 9) | OOMKilled reason, or grace period ran out |
| 143 | Stopped by SIGTERM (128 + 15) | Normal during a graceful shutdown |

---

## 4. Pod Conditions: When Is a Pod Ready?

Conditions are true or false checkpoints. The `Ready` condition matters most, because Services only send traffic to pods that are Ready. A pod can be Running and still not Ready, for example while its readiness probe is failing.

```plaintext
Conditions:
  Type                        Status
  PodReadyToStartContainers   True
  Initialized                 True
  Ready                       True
  ContainersReady             True
  PodScheduled                True
```

*From `kubectl describe pod` on a healthy pod in a recent cluster.*

- **PodScheduled:** a node has been chosen.
- **PodReadyToStartContainers:** the sandbox and network are set up.
- **Initialized:** all init containers finished successfully.
- **ContainersReady:** every container passes its readiness probe.
- **Ready:** the pod can receive traffic and is added to Service endpoints.

---

## 5. Restart Policy and CrashLoopBackOff

The `restartPolicy` field decides what the kubelet does when a container exits. It applies to all containers in the pod.

| restartPolicy | Behaviour | Used by |
|---|---|---|
| Always (default) | Restart the container whenever it exits, even with code 0 | Deployments, StatefulSets, DaemonSets |
| OnFailure | Restart only on a non zero exit | Jobs that should retry in place |
| Never | Do not restart; the pod ends as Succeeded or Failed | Jobs where the Job controller creates new pods |

When a container keeps crashing, the kubelet waits longer between each restart: about 10 seconds, then 20, then 40, doubling up to a cap of five minutes. That waiting period is what **CrashLoopBackOff** means. It is not an error by itself; it is Kubernetes politely backing off. The timer resets once the container runs for 10 minutes without trouble.

> **Note**
> 
> CrashLoopBackOff tells you that something crashes, never why. The why is in `kubectl logs --previous` and the Last State exit code.

---

## 6. How a Pod Shuts Down

This was the part Yuvan cared about. When a pod is deleted, by you, a rollout or a node drain, Kubernetes follows a fixed sequence.

![Pod shutdown sequence from top to bottom. kubectl delete pod sets a deletionTimestamp. The pod is Terminating and the grace period clock starts, in yellow. Two things then happen in parallel: endpoints are updated so the Service stops sending new traffic, and the preStop hook runs, here a sleep of 10 seconds while routes update. After the hook, SIGTERM is sent to PID 1 and the app finishes open requests, in yellow. Finally the container exits on its own, or gets SIGKILL when the grace period ends, in black.](../images/kubernetes-pod-lifecycle/1796028263517-38501480.png)

*Endpoint removal and the shutdown signal happen at the same time, not one after the other.*

1. The API server sets a deletion timestamp and the pod shows `Terminating`. The grace period, 30 seconds by default, starts now.
2. In parallel, the pod is marked not ready in its EndpointSlices, so kube-proxy and ingress controllers stop routing to it. This takes a few seconds to reach every node and load balancer.
3. The kubelet runs the `preStop` hook, if there is one, and waits for it to finish.
4. The kubelet sends **SIGTERM** to PID 1 in each container.
5. If anything is still running when the grace period ends, the kubelet sends **SIGKILL**, and the exit code becomes 137.

Yuvan now saw the bug. The gateway exited within a second of SIGTERM, but load balancers kept sending requests to it for several more seconds, because endpoint updates had not reached them yet. Those requests hit a dead pod and became 502s.

---

## 7. Yuvan's Fix

The fix had three parts: delay the shutdown until routing caught up, let the app finish in flight requests, and give the whole process enough time.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: pay-gateway
spec:
  replicas: 6
  selector:
    matchLabels:
      app: pay-gateway
  template:
    metadata:
      labels:
        app: pay-gateway
    spec:
      terminationGracePeriodSeconds: 45
      containers:
        - name: pay-gateway
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/pay-gateway:5.12.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
            failureThreshold: 2
          lifecycle:
            preStop:
              exec:
                command: ["sleep", "10"]
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*The preStop sleep keeps the pod serving for 10 seconds while routes update. The grace period covers sleep plus drain.*

```yaml
server:
  shutdown: graceful
spring:
  lifecycle:
    timeout-per-shutdown-phase: 25s
```

*application.yaml for the Spring Boot gateway: on SIGTERM, stop taking new requests and finish open ones within 25 seconds.*

```dockerfile
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY target/pay-gateway.jar app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

*Exec form ENTRYPOINT makes Java PID 1, so SIGTERM reaches the app instead of a shell.*

The numbers add up: 10 seconds of preStop plus up to 25 seconds of draining is 35 seconds, safely under the 45 second grace period. The base image includes `sleep`; for distroless images, recent Kubernetes versions offer a built in `sleep` action for preStop that needs no binary in the image.

The next release went out on a Tuesday afternoon. The load balancer graph stayed flat, with zero 502s across all six pod replacements. Yuvan sent the merchant a one page explanation with the before and after graphs.

> 💡 **What changed**
> 
> The app code barely changed. What changed was respecting the order of events: stop routing first, then stop accepting, then finish the work, and only then exit.

---

## 8. Common Myths

**✅ Pros**

- Reality: STATUS is a display reason; the phase lives in status.phase.
- Reality: CrashLoopBackOff is a restart delay; the cause is in the previous logs.
- Reality: endpoint removal and SIGTERM happen in parallel, so traffic can still arrive.
- Reality: a pod can be Running but not Ready, and then it gets no Service traffic.

**❌ Cons**

- Myth: the STATUS column shows the pod phase.
- Myth: CrashLoopBackOff is a Kubernetes bug or a cluster problem.
- Myth: a pod receives no traffic after it starts Terminating.
- Myth: Running means the app is serving users.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Shell form CMD in the Dockerfile | sh is PID 1 and SIGTERM may never reach the app | Use exec form ENTRYPOINT or CMD |
| App exits instantly on SIGTERM | Requests still routed to it fail with 502 | Add a short preStop sleep and graceful shutdown |
| preStop longer than the grace period | Container is SIGKILLed mid drain | Keep preStop plus drain under terminationGracePeriodSeconds |
| Reading only kubectl logs on a crash | You see the new, empty run | Use kubectl logs --previous |
| Treating exit code 137 as an app bug | You miss an OOMKill or a slow shutdown | Check Last State reason and memory limits |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Name the pod phases. | Pending, Running, Succeeded, Failed, Unknown, and that STATUS is not the phase |
| What is CrashLoopBackOff? | Restart backoff doubling from 10 seconds to 5 minutes; debug with logs --previous |
| Running vs Ready? | Ready condition depends on readiness probes; only Ready pods get Service traffic |
| What happens when a pod is deleted? | Terminating, endpoint removal in parallel, preStop, SIGTERM, grace period, SIGKILL |
| What does exit code 137 mean? | SIGKILL, usually OOMKilled or a grace period timeout |

#### A weak answer and a strong one

> When you delete a pod, Kubernetes stops it and starts a new one.

> Deleting a pod sets it Terminating and starts a 30 second grace period by default. Endpoint removal and the preStop hook run in parallel, then the kubelet sends SIGTERM and finally SIGKILL. Because routing updates lag, I add a short preStop sleep and graceful shutdown in the app. That removed about 40 seconds of 502s from every release on a payment gateway I looked after.

The strong answer knows the order of events, explains the race and proves it with a measured result.

---

## 11. Try This Today

Use kind on your laptop or the free Killercoda Kubernetes playground. About 20 minutes.

1. Create a crash loop: `kubectl run crasher --image=busybox:1.37 -- sh -c 'sleep 5; exit 1'`, then watch it with `kubectl get pod crasher -w` and note the growing gaps between restarts.
2. Run `kubectl describe pod crasher` and find the Last State exit code.
3. Create a one shot pod: `kubectl run once --image=busybox:1.37 --restart=Never -- sh -c 'echo done'` and check its phase with `-o jsonpath='{.status.phase}'`.
4. Start `kubectl run sleeper --image=busybox:1.37 -- sleep 3600`, then time `kubectl delete pod sleeper`. It takes about 30 seconds, because sleep as PID 1 ignores SIGTERM and has to be killed.

---

## 12. Key Takeaways

- A pod has a phase, per container states and conditions; read all three when debugging.
- The kubectl STATUS column is a display reason, not the phase.
- CrashLoopBackOff is a growing restart delay; the cause is in `logs --previous`.
- Only Ready pods receive Service traffic.
- On delete, routing updates and SIGTERM race each other, so use preStop, graceful shutdown and a fitting grace period.
- Next up is **Multi-Container Pods**, which shows when to put a sidecar, adapter or ambassador next to your app and how they share a pod.
