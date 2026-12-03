# Debugging Pods

*Kubernetes › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-debugging-pods

Advik was the on call SRE at a food delivery startup in Hyderabad. On a Friday at 7:40 PM, right as the dinner rush started, the team shipped version 2.41 of the order service. Within three minutes the Deployment showed 4 of 12 Pods ready. The rest kept flipping between Running and CrashLoopBackOff, and the restart counter climbed past 9 on every one of them.

Advik did what most of us do under pressure. Restart the Deployment. Exec into a Pod that was still alive. Scroll through the current logs, which showed a clean startup and nothing else. Roll back, roll forward, restart again. It took 55 minutes to find the real cause, and the business team later estimated about ₹3.2 lakh of orders lost during that hour. The answer had been sitting in one line of `kubectl describe` the whole time: *Reason: OOMKilled, Exit Code: 137*.

This lesson is the method Advik wrote down the next morning. It puts the tools you already know (get, describe, logs, exec, events) into one order, so you stop guessing and start reading.

![Map of this topic. A black header node reads Debugging Pods and points to six parts. Read the status, where one word picks the path. describe and Events, the story of a Pod. Logs and exit codes, why the container died. exec and kubectl debug, to look inside a live Pod. Running but not Ready, about probes and endpoints. And interview questions, what they really ask.](../images/kubernetes-debugging-pods/1796029224909-834499923.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Debugging a Pod Really Means

> 💡 **In one line**
> 
> Debugging a Pod means reading the evidence Kubernetes already records, the Pod status, its Events, the container's last state and its logs, in a fixed order, so you find why a container is not running or not serving before you change anything.

A Pod can fail at three very different moments. It can fail **before it starts**: the scheduler finds no node, or the image cannot be pulled. It can fail **while starting or running**: the process exits, gets killed for using too much memory, or crashes on a missing config value. Or it can be **running but useless**: the process is alive, yet the readiness probe fails and no traffic reaches it.

Each moment leaves evidence in a different place. Logs are empty for a Pod that never started. Events are quiet for a Pod that is running fine but returning errors. That is why the first step is never a favourite tool. The first step is always to find out which moment you are in.

---

## 2. Read the STATUS Column First

Start every investigation with the same command. The wide output adds the node and Pod IP, which you will need later.

```bash
kubectl get pods -n prod -l app=order-api -o wide
```

This is what Advik saw on the EKS cluster that Friday. Your names and numbers will differ.

```plaintext
NAME                         READY   STATUS             RESTARTS        AGE   IP             NODE
order-api-7c9d8b6f5-k2xq9    0/1     CrashLoopBackOff   9 (2m11s ago)   24m   10.42.3.117    ip-10-42-3-50.ap-south-1.compute.internal
order-api-7c9d8b6f5-m8vtw    0/1     CrashLoopBackOff   9 (1m58s ago)   24m   10.42.1.64     ip-10-42-1-22.ap-south-1.compute.internal
order-api-7c9d8b6f5-qz4rn    1/1     Running            8 (41s ago)     24m   10.42.2.201    ip-10-42-2-18.ap-south-1.compute.internal
```

The STATUS word tells you where to look next. Keep this table close; it covers most real incidents.

| STATUS you see | What it means | Where to look first |
|---|---|---|
| Pending | No node accepted the Pod yet | describe: FailedScheduling event |
| ContainerCreating for minutes | Volume mount, CNI or image pull is stuck | describe: FailedMount or network events |
| ErrImagePull / ImagePullBackOff | The node cannot pull the image | describe: exact pull error, then tag and pull secret |
| CreateContainerConfigError | A referenced ConfigMap or Secret is missing | describe: the missing object's name |
| CrashLoopBackOff | The container keeps exiting and Kubernetes waits before each restart | Last State, exit code, then logs --previous |
| Running but 0/1 READY | Process is up, readiness probe is failing | describe: probe failures, then exec |
| Terminating for a long time | A finalizer or a stuck node is holding it | Pod finalizers and the node's condition |

![Decision flow for debugging a Pod. A black node at the top says kubectl get pods, read the STATUS column. It branches into three white nodes. Pending or ImagePullBackOff, the container never ran, leads to a yellow node: kubectl describe pod, read the Events. CrashLoopBackOff, started then died, leads to a yellow node: Last State and logs, exit code then --previous. Running with 0 of 1 Ready, up but not serving, leads to a yellow node: probes and exec, check endpoints and test inside. All three yellow nodes lead to a black node at the bottom: fix the cause, then watch the rollout.](../images/kubernetes-debugging-pods/1796029225969-153578511.png)

*The status word decides the path. You only need one tool to start, not all five.*

---

## 3. describe and Events: The Story of a Pod

`kubectl describe pod` joins the Pod spec, the current state of every container and the recent Events into one page. For any Pod that is not Running and Ready, read it from the bottom up: Events first, then the container state.

```bash
kubectl describe pod order-api-7c9d8b6f5-k2xq9 -n prod
```

The middle and the end of Advik's output looked like this. The two lines that mattered are *Last State* and *Reason*.

```plaintext
Containers:
  order-api:
    Image:          123456789012.dkr.ecr.ap-south-1.amazonaws.com/order-api:2.41
    State:          Waiting
      Reason:       CrashLoopBackOff
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Fri, 27 Nov 2026 19:52:10 +0530
      Finished:     Fri, 27 Nov 2026 19:52:41 +0530
    Ready:          False
    Restart Count:  9
    Limits:
      memory:  512Mi
    Requests:
      cpu:     250m
      memory:  512Mi
Events:
  Type     Reason   Age                 From     Message
  ----     ------   ----                ----     -------
  Normal   Pulled   12m (x10 over 24m)  kubelet  Container image "123456789012.dkr.ecr.ap-south-1.amazonaws.com/order-api:2.41" already present on machine
  Warning  BackOff  2m (x41 over 23m)   kubelet  Back-off restarting failed container order-api in pod order-api-7c9d8b6f5-k2xq9_prod(3f1c2a9e-8d4b-4c71-9a0e-5b2f7d6c1e88)
```

Other failures leave equally clear messages. A Pod stuck in Pending usually shows something like `0/6 nodes are available: 6 Insufficient memory` or a taint it does not tolerate. An image problem shows the registry's exact error, such as *not found* or *unauthorized*. A missing Secret shows `Error: secret "order-db" not found`.

#### Events for the whole namespace

Events are separate API objects, so you can list them on their own, sorted by time. This is useful when you do not yet know which Pod to blame.

```bash
kubectl get events -n prod --sort-by=.lastTimestamp | tail -20
kubectl get events -n prod --field-selector type=Warning,involvedObject.name=order-api-7c9d8b6f5-k2xq9
kubectl events -n prod --for pod/order-api-7c9d8b6f5-k2xq9
```

*The first shows the latest 20 events, the second filters to warnings for one Pod, and the third uses the newer kubectl events command.*

> **Note**
> 
> Events do not live forever. The API server keeps them for one hour by default, so an incident from last night may have no Events left this morning. Teams that need history ship Events to their logging system.

---

## 4. Logs and Exit Codes: Why the Container Died

For a crashing container, the **exit code** in Last State narrows things down before you read a single log line. Codes above 128 mean the process was killed by a signal: subtract 128 to get the signal number.

| Exit code | Usual meaning | What to check |
|---|---|---|
| 0 | Process finished normally | A long running service should not exit; check the command |
| 1 | Application error | Logs from the previous container |
| 126 / 127 | Command not executable or not found | Image entrypoint, command and file permissions |
| 137 | Killed with SIGKILL (9), often OOMKilled | Reason field, memory limit, kubectl top |
| 139 | Segmentation fault (SIGSEGV, 11) | Native libraries, image architecture |
| 143 | Stopped with SIGTERM (15) | Graceful shutdown, liveness probe restarts |

Now the logs. The single most useful flag in Pod debugging is `--previous`. Without it, you read the fresh container that just restarted and has printed only its startup banner. With it, you read the container that actually crashed.

```bash
kubectl logs order-api-7c9d8b6f5-k2xq9 -n prod --previous --tail=50
kubectl logs order-api-7c9d8b6f5-k2xq9 -n prod -c order-api --since=15m
kubectl logs -n prod -l app=order-api --all-containers --prefix --tail=20
```

*--previous reads the last terminated container, -c picks a container in a multi container Pod, and -l with --prefix reads every matching Pod with the Pod name on each line.*

```plaintext
2026-11-27T19:52:12.031+05:30  INFO  Starting order-api 2.41 on JVM 21
2026-11-27T19:52:19.884+05:30  INFO  Warming menu cache for 1840 restaurants
2026-11-27T19:52:38.210+05:30  INFO  Menu cache loaded: 412 MB
2026-11-27T19:52:40.977+05:30  INFO  Tomcat started on port 8080
```

Notice there is no error at all. An OOM kill comes from the kernel, not from the app, so the app never gets a chance to log anything. That is exactly why Advik's log reading went nowhere: the evidence was in describe, and the logs only confirmed that the new menu cache was large.

![How kubectl logs works, shown in two rows. First row: kubectl logs --previous on your laptop sends a request to the API server, which checks your RBAC permissions, and passes it to the kubelet on the node, which finds the container. Second row: the kubelet reads the log files under /var/log/pods that containerd wrote, and the log lines come back to your terminal.](../images/kubernetes-debugging-pods/1796029226984-750221276.png)

*Logs come from files on the node. The kubelet keeps the previous container's log, which is what --previous reads.*

This flow explains two common surprises. If the node is gone, the logs are gone with it. And if a container restarted twice since the crash you care about, `--previous` shows only the most recent dead container, not older ones.

---

## 5. Getting Inside: exec, kubectl debug and port-forward

When the Pod is running, you can test from inside it: is the config file there, can it reach the database, does the health endpoint answer?

```bash
kubectl exec -it order-api-7c9d8b6f5-qz4rn -n prod -- sh
kubectl exec order-api-7c9d8b6f5-qz4rn -n prod -- env | grep DB_
kubectl top pod order-api-7c9d8b6f5-qz4rn -n prod --containers
```

*kubectl top needs the Metrics Server installed in the cluster.*

Many production images are minimal or distroless and have no shell at all. Then exec fails with an error like this one:

```plaintext
error: Internal error occurred: Internal error occurred: error executing command in container: failed to exec in container: failed to start exec "8c1f...": OCI runtime exec failed: exec failed: unable to start container process: exec: "sh": executable file not found in $PATH: unknown
```

`kubectl debug` solves this by adding an **ephemeral container** with your own tools to the running Pod. With `--target`, it shares the process namespace of the app container, so you can see its processes. The copy mode is the trick for a CrashLoopBackOff Pod: it makes a copy of the Pod with a different command, so the container stays up long enough to inspect.

```bash
kubectl debug -it order-api-7c9d8b6f5-qz4rn -n prod --image=busybox:1.36 --target=order-api
kubectl debug order-api-7c9d8b6f5-k2xq9 -n prod -it --copy-to=order-api-debug --container=order-api -- sh
kubectl debug node/ip-10-42-3-50.ap-south-1.compute.internal -it --image=ubuntu:24.04
```

*Line one adds an ephemeral container, line two copies a crashing Pod with sh as the command, and line three opens a shell on the node with the host file system at /host.*

Finally, `kubectl port-forward pod/order-api-7c9d8b6f5-qz4rn 8080:8080 -n prod` lets you call the Pod from your laptop, skipping the Service and Ingress. If the Pod answers directly but not through the Service, the problem is in routing, not in the Pod. Delete copied debug Pods when you are done.

---

## 6. Running but Not Ready: Probes and Endpoints

A Pod showing *Running* with *0/1* under READY is alive but excluded from its Service. The readiness probe is failing, so Kubernetes removes the Pod's IP from the Service's EndpointSlices. describe shows the probe failures in Events, for example `Readiness probe failed: HTTP probe failed with statuscode: 503`.

```bash
kubectl get endpointslices -n prod -l kubernetes.io/service-name=order-api
kubectl get pod order-api-7c9d8b6f5-qz4rn -n prod -o jsonpath='{.status.containerStatuses[0].lastState.terminated.reason}'
```

*The first command shows which Pod IPs the Service will actually send traffic to. The second pulls one field without scrolling through describe.*

```plaintext
NAME              ADDRESSTYPE   PORTS   ENDPOINTS     AGE
order-api-x7k2p   IPv4          8080    10.42.2.201   41d
OOMKilled
```

Only one IP is listed, so only one Pod out of twelve was serving the dinner rush. A **liveness** probe is different: when it fails, the kubelet kills and restarts the container, which shows up as exit code 137 or 143 with a *Liveness probe failed* event. A liveness probe that is too strict can create a CrashLoopBackOff by itself.

---

## 7. Advik's Incident, Replayed Properly

Here is the same Friday with the method. It takes about six minutes, not 55.

1. **Status:** `kubectl get pods -l app=order-api -o wide` shows CrashLoopBackOff on most Pods, all on version 2.41.
2. **Describe one:** Last State says *OOMKilled*, exit code 137, with a 512Mi memory limit.
3. **Confirm with logs:** `kubectl logs --previous` shows the new menu cache loading 412 MB just before the kill.
4. **Stop the bleeding:** `kubectl rollout undo deployment/order-api -n prod` brings back 2.40 while the fix is prepared.
5. **Fix the cause:** raise the memory request and limit in the manifest and cap the JVM heap as a share of the container memory.
6. **Verify:** `kubectl rollout status deployment/order-api -n prod` waits until all 12 Pods are Ready.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-api
  namespace: prod
spec:
  replicas: 12
  selector:
    matchLabels:
      app: order-api
  template:
    metadata:
      labels:
        app: order-api
    spec:
      containers:
        - name: order-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/order-api:2.41
          ports:
            - containerPort: 8080
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=70"
          resources:
            requests:
              cpu: 250m
              memory: 1Gi
            limits:
              memory: 1Gi
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: 8080
            periodSeconds: 5
            failureThreshold: 3
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            initialDelaySeconds: 30
            periodSeconds: 10
```

*The fixed Deployment: 1Gi of memory, a heap capped at 70 percent of it, and separate readiness and liveness endpoints.*

```plaintext
Waiting for deployment "order-api" rollout to finish: 9 of 12 updated replicas are available...
Waiting for deployment "order-api" rollout to finish: 11 of 12 updated replicas are available...
deployment "order-api" successfully rolled out
```

> 💡 **What changed**
> 
> Advik used the same five commands on the same cluster. What changed was the order: status first, then describe and Last State, then logs with --previous, and only then exec or a fix. Reading before acting turned an hour of guessing into a short checklist.

---

## 8. Common Myths

**✅ Pros**

- Reality: describe and the Last State often explain a crash before any log line does.
- Reality: restarting a crashing Pod changes nothing if the cause is in the spec or image.
- Reality: kubectl debug works on images with no shell by adding your own tools.
- Reality: Running only means the process is alive; READY decides if it gets traffic.

**❌ Cons**

- Myth: logs always contain the reason a Pod failed.
- Myth: deleting the Pod is a good first fix.
- Myth: you cannot debug a distroless container.
- Myth: a Running Pod is a healthy Pod.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading logs without --previous | You see a clean startup, not the crash | Use kubectl logs --previous on a crashing Pod |
| Running logs on a Pending Pod | Nothing comes back because no container ran | Read describe and its Events |
| Deleting Pods to clear errors | The Deployment recreates the same failure and evidence is lost | Read describe first, then roll back if needed |
| Ignoring the exit code | Hours spent in app logs for a kernel OOM kill | Check Last State and the exit code first |
| Waiting until the next morning | Events older than one hour are gone | Capture describe output during the incident |

---

## 10. Interview Questions on This Topic

Pod debugging is one of the most common practical questions in Kubernetes interviews, often asked as a live scenario.

| Question | What a strong answer includes |
|---|---|
| A Pod is in CrashLoopBackOff. What do you do? | describe for Last State and exit code, then logs --previous, then fix the cause |
| What does exit code 137 mean? | SIGKILL, 128 plus 9, very often OOMKilled at the memory limit |
| Why is a Pod stuck in Pending? | Scheduling: resources, taints, node selectors or an unbound PVC, seen in FailedScheduling |
| How do you debug a container with no shell? | kubectl debug with an ephemeral container and --target, or a copy of the Pod |
| Pod is Running but users get errors. Why? | Readiness failing, empty EndpointSlices, or app errors; test with port-forward |

#### A weak answer and a strong one

> I would check the logs and restart the Pod. If that does not work I would delete it and redeploy.

> First I check the STATUS with kubectl get pods. For CrashLoopBackOff I run describe to read the Last State and exit code, because a 137 with OOMKilled points to the memory limit, not the code. Then I read logs with --previous to see the crashed instance. If the image has no shell I use kubectl debug with an ephemeral container. Once I recovered a Friday rush by spotting OOMKilled in describe and raising the limit.

The strong answer has an order, names the flags that matter and connects an exit code to a cause. Interviewers listen for that structure more than for any single command.

---

## 11. Try This Today

Break three Pods on purpose on a free local cluster and debug each one in under five minutes. Use kind, minikube or Docker Desktop's Kubernetes.

- **Crash:** `kubectl run crash --image=busybox:1.36 -- sh -c 'echo starting; sleep 3; exit 1'`, then find exit code 1 with describe and the message with `logs --previous`.
- **Bad image:** `kubectl run badimg --image=nginx:9.99-doesnotexist`, then read the pull error in Events.
- **Pending:** `kubectl run greedy --image=nginx:1.27 --overrides='{"spec":{"containers":[{"name":"greedy","image":"nginx:1.27","resources":{"requests":{"memory":"500Gi"}}}]}}'`, then read the FailedScheduling message.
- **Bonus:** run `kubectl debug -it crash --image=busybox:1.36 --copy-to=crash-debug --container=crash -- sh` and look around, then delete every Pod you created.

---

## 12. Key Takeaways

- Start with kubectl get pods; the STATUS word decides where you look next.
- Pending and image errors live in describe and its Events, not in logs.
- For CrashLoopBackOff, read Last State and the exit code, then logs with --previous.
- Exit code 137 is SIGKILL and very often OOMKilled at the memory limit.
- kubectl debug adds tools to a Pod with no shell, and Running is not the same as Ready.
- Next up is **Prometheus (Concept)**, which keeps metric history so you can see a Pod's memory climbing long before the OOM kill.
