# OOMKilled

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oomkilled

Vanya looked after the claims platform at a health insurance company in Hyderabad. The `claims-api` service, a Spring Boot app on OpenShift, let hospitals upload bills and discharge summaries. One Monday the support team forwarded 1,200 complaints: uploads failing halfway with a 502. Vanya opened the console and saw the three pods had restarted 41, 38 and 44 times since midnight.

The first instinct was to blame the network, then the database. Two hours went into checking routes and connection pools. The real clue was one word in `oc describe pod`: **OOMKilled**. A template had set the JVM heap with `-Xmx1g` inside a container whose memory limit was also 1Gi. Every time a large PDF arrived, the process crossed the line and the Linux kernel ended it without warning. This lesson explains that line and how to stop crossing it.

![Map of this topic. A black header node says OOMKilled and points to six parts. What OOMKilled means, kernel kill and exit 137. The runtime trap, JVM heap and more. How limits work, cgroups and the kernel. Leak or small limit, measure before fixing. QoS and eviction, who dies first. Interview questions, what they really ask.](../images/openshift-oomkilled/1796028976683-360560293.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OOMKilled Really Means

> 💡 **In one line**
> 
> OOMKilled means the Linux kernel's out of memory killer ended a process in your container with SIGKILL because the container tried to use more memory than its limit, so the container exits with code 137 and OpenShift restarts it.

OOM stands for *out of memory*. The important word is *kernel*. OpenShift does not politely ask your app to stop. The kernel sends signal 9, which cannot be caught, so there is no graceful shutdown, no final log line and no chance to finish the request in flight. That is why Vanya's users saw half finished uploads.

Exit code 137 is simply 128 plus signal 9. Keep in mind that 137 alone does not prove an OOM kill. A container killed after a failed liveness probe or a slow shutdown can also end with 137. Only the reason field `OOMKilled` confirms that memory was the cause.

---

## 2. How Memory Limits Are Enforced

A memory limit is not a suggestion that the app reads. It is a hard ceiling that the node's kernel enforces through control groups, or **cgroups**. Recent OpenShift 4 clusters run cgroup v2 on Red Hat Enterprise Linux CoreOS nodes.

![Chain in two rows, left to right. Top row: limits.memory 1Gi in the pod spec. Then the cgroup memory.max value, set by CRI-O on the node. Then, highlighted in yellow, the app passes 1Gi with heap, threads and buffers. Bottom row: the kernel OOM killer sends SIGKILL, also yellow. The kubelet records it as OOMKilled with exit 137. Finally, in black, the container restarts, and repeated kills lead to CrashLoopBackOff.](../images/openshift-oomkilled/1796028977747-550571045.png)

*The limit becomes a kernel setting. Crossing it ends the process instantly.*

- **Request:** what the scheduler reserves on a node. It decides placement, not killing.
- **Limit:** the cgroup ceiling. Memory above it cannot be borrowed, unlike CPU, which is only throttled.
- **Restart:** the kubelet restarts the container according to `restartPolicy`. After several quick crashes the back off grows and the pod shows `CrashLoopBackOff`.

> **Note**
> 
> CPU and memory behave differently at the limit. Too much CPU makes an app slow because it gets throttled. Too much memory makes it dead. That is why memory limits deserve more care.

---

## 3. Spotting an OOM Kill

The pod list gives the first hint: a climbing restart count. The outputs below are from an OpenShift 4 cluster during Vanya's incident; your names and times will differ.

```bash
oc get pods -n claims
oc describe pod claims-api-7c5d9f8b6-2xkqv -n claims | grep -A 13 '    State:'
```

```plaintext
NAME                         READY   STATUS      RESTARTS       AGE
claims-api-7c5d9f8b6-2xkqv   1/1     Running     41 (3m ago)    14h
claims-api-7c5d9f8b6-8hd2m   1/1     Running     38 (11m ago)   14h
claims-api-7c5d9f8b6-vq7zt   0/1     OOMKilled   44 (1s ago)    14h

    State:          Running
      Started:      Mon, 30 Nov 2026 14:02:11 +0530
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Mon, 30 Nov 2026 13:41:52 +0530
      Finished:     Mon, 30 Nov 2026 14:02:09 +0530
    Ready:          True
    Restart Count:  41
    Limits:
      memory:  1Gi
    Requests:
      cpu:     500m
      memory:  1Gi
```

The *Last State* block is the evidence. It survives the restart, so you can read it even when the pod looks healthy right now. To check every pod in a project at once, print the last termination reason with jsonpath:

```bash
oc get pods -n claims -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.containerStatuses[0].lastState.terminated.reason}{"\n"}{end}'
```

```plaintext
claims-api-7c5d9f8b6-2xkqv	OOMKilled
claims-api-7c5d9f8b6-8hd2m	OOMKilled
claims-api-7c5d9f8b6-vq7zt	OOMKilled
```

---

## 4. QoS Classes and Node Eviction

A container hitting its own limit is one problem. A whole node running short of memory is another. When a node is under memory pressure, the kubelet **evicts** pods to protect itself, and it picks victims partly by Quality of Service class.

| QoS class | How you get it | Under node memory pressure |
|---|---|---|
| Guaranteed | Every container has requests equal to limits for CPU and memory | Evicted last |
| Burstable | At least one request or limit set, but not Guaranteed | Evicted when usage is well above requests |
| BestEffort | No requests or limits at all | Evicted first |

The symptoms differ, so read them carefully. An OOM kill restarts the *container* in the same pod and shows `OOMKilled`. An eviction ends the whole *pod*; it shows `Status: Failed` and `Reason: Evicted` with a message like *The node was low on resource: memory*, and the ReplicaSet creates a new pod somewhere else. Check a pod's class with `oc get pod NAME -o jsonpath='{.status.qosClass}'`.

---

## 5. The Runtime Trap: JVM, Node.js and Friends

Vanya's bug is the most common OOM story in Java shops. The JVM heap is only part of the memory a Java process uses. Metaspace, thread stacks, the JIT code cache, garbage collector structures and direct buffers all live outside the heap. With `-Xmx1g` and a 1Gi limit, the heap alone could fill the container, and everything else pushed it over.

- **Java 17 and later:** the JVM reads the cgroup limit. Use `-XX:MaxRAMPercentage` instead of a fixed `-Xmx`, so the heap scales with the limit and leaves room for the rest.
- **Node.js:** set `--max-old-space-size` in MiB below the limit, for example 1536 for a 2Gi container.
- **Python and Go:** no single heap flag, so measure real usage and size the limit from it.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
spec:
  replicas: 3
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/claims/claims-api:3.8.2
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=70.0 -XX:+ExitOnOutOfMemoryError"
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 1536Mi
            limits:
              memory: 1536Mi
```

*Requests equal limits for memory, the heap is 70% of the container, and the JVM exits cleanly on a Java heap error instead of limping on.*

With a 1536Mi limit and 70%, the maximum heap is about 1075Mi, leaving roughly 460Mi for everything outside the heap. Setting memory request equal to limit also means the scheduler reserves what the app can really use.

> **Note**
> 
> A Java heap dump with -XX:+HeapDumpOnOutOfMemoryError is written only when the JVM itself throws OutOfMemoryError. A kernel OOM kill is SIGKILL, so the JVM gets no chance to write anything.

---

## 6. Measure First: Leak or Limit Too Small

Raising the limit without looking is how a leak quietly costs you more nodes every month. First check real usage, then decide.

```bash
oc adm top pod -n claims --containers
oc exec -n claims claims-api-7c5d9f8b6-2xkqv -- cat /sys/fs/cgroup/memory.max /sys/fs/cgroup/memory.current /sys/fs/cgroup/memory.events
```

*The first uses the metrics API. The second reads the container's own cgroup v2 files.*

```plaintext
POD                          NAME   CPU(cores)   MEMORY(bytes)
claims-api-7c5d9f8b6-2xkqv   api    212m         987Mi
claims-api-7c5d9f8b6-8hd2m   api    188m         941Mi
claims-api-7c5d9f8b6-vq7zt   api    96m          402Mi
1073741824
1034969088
low 0
high 0
max 1834
oom 41
oom_kill 41
```

`memory.max` is the 1Gi limit in bytes, `memory.current` is about 987Mi in use, and `oom_kill 41` matches the restart count. For the trend over time, use the built in monitoring in the console under Observe, Metrics with a query on `container_memory_working_set_bytes`, the same number the kubelet compares with the limit.

```plaintext
max by (pod) (container_memory_working_set_bytes{namespace="claims", container="api"})
```

*PromQL for the working set memory of each claims-api pod.*

![Decision tree. A black start node says container OOMKilled, check memory over 24 hours. It leads to a yellow question: does usage keep climbing? If yes and it never drops, it is likely a leak: profile, take a heap dump and fix the code. If no, usage is steady and then spikes, so the limit is too small for normal peak load, which leads to a yellow node: raise the limit with headroom and size the runtime to it.](../images/openshift-oomkilled/1796028978841-118809677.png)

*The shape of the memory graph tells you which fix is right.*

---

## 7. Vanya's Incident, Replayed Properly

Here is the same Monday handled in about 20 minutes instead of a lost morning.

1. **Confirm the cause:** `oc describe pod` shows Last State Terminated, Reason OOMKilled, Exit Code 137.
2. **Look at the shape:** the memory graph is flat around 700Mi and jumps to the limit only when large PDFs arrive, so this is not a leak.
3. **Find the mismatch:** `-Xmx1g` inside a 1Gi limit leaves no room outside the heap.
4. **Fix the spec:** limit and request of 1536Mi, `-XX:MaxRAMPercentage=70.0` instead of `-Xmx`.
5. **Roll out and watch:** `oc rollout status deployment/claims-api -n claims`, then check restarts the next day.
6. **Prevent a repeat:** add an alert on restarts with reason OOMKilled so the next one pages someone before users notice.

```bash
oc set env deployment/claims-api -n claims JAVA_TOOL_OPTIONS='-XX:MaxRAMPercentage=70.0 -XX:+ExitOnOutOfMemoryError'
oc set resources deployment/claims-api -n claims --requests=memory=1536Mi --limits=memory=1536Mi
oc rollout status deployment/claims-api -n claims
```

```plaintext
deployment.apps/claims-api updated
deployment.apps/claims-api resource requirements updated
Waiting for deployment "claims-api" rollout to finish: 1 out of 3 new replicas have been updated...
deployment "claims-api" successfully rolled out
```

> 💡 **What changed**
> 
> Vanya did not throw memory at the problem blindly. The graph proved there was no leak, the JVM flags were sized to the container, and the restart count stayed at zero for the next 30 days while peak usage settled near 1.2Gi.

---

## 8. Common Myths

**✅ Pros**

- Reality: the kernel sends SIGKILL, so the app gets no warning and writes no final log.
- Reality: exit code 137 only means SIGKILL; the reason field must say OOMKilled.
- Reality: the heap is one part; JVM memory outside the heap often needs hundreds of MiB.
- Reality: a leak grows into any limit, so measure the trend before raising it.

**❌ Cons**

- Myth: the app will log an error before it is OOMKilled.
- Myth: every exit code 137 is an out of memory kill.
- Myth: setting -Xmx equal to the container limit is safe.
- Myth: a bigger limit always fixes OOMKilled.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Heap size equal to the limit | Memory outside the heap pushes it over | Use MaxRAMPercentage around 65 to 75 |
| No memory limit at all | One pod can starve the whole node | Set requests and limits on every container |
| Memory request far below the limit | Node overcommits and evicts under pressure | Keep memory request equal or close to limit |
| Waiting for a heap dump after a kill | SIGKILL leaves nothing behind | Profile live or use ExitOnOutOfMemoryError |
| Confusing eviction with OOM kill | Wrong fix in the wrong place | Read Reason: Evicted versus OOMKilled |

---

## 10. Interview Questions on This Topic

OOMKilled is a classic on call question because it mixes Linux, Kubernetes and application runtime knowledge.

| Question | What a strong answer includes |
|---|---|
| What is OOMKilled? | Kernel OOM killer, cgroup memory limit, SIGKILL, exit 137, restart |
| How do you confirm it? | Last State in oc describe pod, Reason OOMKilled, memory.events oom_kill |
| OOM kill versus eviction? | Container limit versus node pressure; restart versus pod Failed Evicted |
| Why does a Java app get killed with Xmx below the limit? | Metaspace, threads, code cache, direct buffers live outside the heap |
| Leak or small limit? | Trend of working set over time; climbing never drops versus spikes at peak |

#### A weak answer and a strong one

> OOMKilled means the pod ran out of memory, so I increase the memory limit until it stops.

> It means the kernel OOM killer sent SIGKILL because the container crossed its cgroup memory limit, so it exits with 137 and restarts. I confirm it from Last State in oc describe pod, then check the working set trend. If it keeps climbing, I treat it as a leak. If it spikes only at peak, I size the limit and the runtime together. I once fixed 40 restarts a day by replacing -Xmx1g in a 1Gi container with MaxRAMPercentage and a 1.5Gi limit.

The strong answer separates the mechanism from the fix and shows the candidate measures before changing numbers.

---

## 11. Try This Today

Cause an OOM kill on purpose in about 15 minutes, for free, on the Red Hat Developer Sandbox or OpenShift Local. A kind cluster with `kubectl` works too.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: memhog
spec:
  restartPolicy: Never
  containers:
    - name: hog
      image: registry.access.redhat.com/ubi9/python-312
      command: ["python3", "-c", "import time; b = bytearray(200 * 1024 * 1024); time.sleep(60)"]
      resources:
        requests:
          memory: 64Mi
        limits:
          memory: 100Mi
```

*This pod tries to hold 200 MiB inside a 100 MiB limit.*

- **Apply it:** save the YAML as `memhog.yaml` and run `oc apply -f memhog.yaml`.
- **Watch it die:** run `oc get pod memhog -w` until the status shows `OOMKilled`.
- **Read the evidence:** run `oc describe pod memhog` and find the terminated reason and exit code 137.
- **Fix it:** delete the pod, raise the limit to `300Mi`, apply again and confirm it runs for 60 seconds and completes.

---

## 12. Key Takeaways

- OOMKilled means the kernel killed a process with SIGKILL because the container crossed its memory limit.
- Exit code 137 alone is not proof; the reason field in Last State must say OOMKilled.
- A memory limit is a hard cgroup ceiling; CPU is throttled but memory is killed.
- Eviction under node pressure ends the whole pod and follows QoS classes; an OOM kill restarts one container.
- Size the runtime to the container, for example MaxRAMPercentage for Java, and measure the trend before raising limits.
- Next up is **Node NotReady**, which explains what happens when a whole worker stops reporting and how to bring it back.
