# Resource limits

*OpenShift › Projects & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-resource-limits

Tvisha was an SRE at a lending fintech in Gurugram. Customers paid their loan EMIs over UPI through a Spring Boot service called `payments-api`, which ran as 3 pods on the company's OpenShift cluster. On a Monday morning, the busiest day for EMI payments, the on call pager went off at 10:45 AM. The pods were restarting every few minutes.

By the time Tvisha opened the console, the three pods had restarted 46 times between them in under an hour. Each restart took about 3 minutes, because the JVM started slowly, and during those minutes the remaining pods were overloaded. Over three hours roughly 18,000 payment attempts failed and the support team got 2,400 angry calls. The status column kept flipping between *OOMKilled* and *CrashLoopBackOff*.

The YAML looked harmless: a memory limit of 2Gi and a CPU limit of 500m. The Dockerfile, written by someone who had left, started Java with `-Xmx3g`. The app was allowed a 3 GB heap inside a 2 GiB box. This topic is about that box: what limits are, what happens at the edge, and how to set them without hurting your own service.

![Map of this topic. A black header node reads Resource limits and points to six parts. What a limit is, a hard ceiling per container. CPU limit, throttling and not killing. Memory limit, OOMKilled with exit code 137. Seeing limits, through cgroup files and metrics. Project guard rails, LimitRange and quota. And interview questions, what they really ask.](../images/openshift-resource-limits/1796026965851-543009077.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Resource Limit Is

> 💡 **In one line**
> 
> A resource limit is the maximum CPU or memory a single container may use on its node; going over the CPU limit slows the container down by throttling, and going over the memory limit gets the container killed by the kernel.

In the previous topic you saw that a **request** is a reservation the scheduler uses to place a pod. A **limit** is different. The scheduler ignores it when choosing a node. It only matters on the node, where the kubelet writes it into the container's Linux cgroup and the kernel enforces it.

Limits protect neighbours. Without a memory limit, one leaking container can eat a node's memory until the kubelet starts evicting other pods. Without a CPU limit, one busy container can use all spare CPU on the node, although CPU requests still protect every container's fair share.

> A request decides where a pod lands. A limit decides how far it can stretch once it is there.

---

## 2. Limits in YAML

Here is Tvisha's fixed container spec. Limits sit next to requests under `resources`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: payments
spec:
  replicas: 3
  selector:
    matchLabels:
      app: payments-api
  template:
    metadata:
      labels:
        app: payments-api
    spec:
      containers:
        - name: payments-api
          image: quay.io/emikart/payments-api:2.8.1
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=75.0"
          ports:
            - containerPort: 8080
          startupProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            periodSeconds: 5
            failureThreshold: 36
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            periodSeconds: 10
          resources:
            requests:
              cpu: 500m
              memory: 2Gi
            limits:
              cpu: "2"
              memory: 2Gi
```

*Memory request equals memory limit, the JVM sizes its heap from the limit instead of a hard coded -Xmx, and the startup probe gives the app up to 3 minutes to start.*

A few rules apply to every container. If you set a limit but no request, the request is set equal to the limit. A request can never be higher than its limit; the API server rejects that pod. And because limits are not checked at scheduling, the total of all limits on a node can be well above its capacity, which is called **overcommit**.

|  | Request | Limit |
|---|---|---|
| Used by the scheduler | Yes, to pick a node | No |
| Enforced on the node | CPU weight, eviction order | Hard ceiling in the cgroup |
| Going over on CPU | Allowed if the node has spare CPU | Throttled |
| Going over on memory | Allowed, but evicted first under pressure | Container is OOMKilled |
| Sum across a node | Cannot exceed allocatable | Can exceed capacity |

---

## 3. Hitting the Memory Limit: OOMKilled

Memory cannot be slowed down the way CPU can. When a container tries to use more than its memory limit, the Linux kernel's out of memory killer stops the process with SIGKILL. The kubelet records the reason as `OOMKilled`, and the exit code is 137, which is 128 plus signal 9.

![Memory limit flow from top to bottom. A white node: memory use grows from heap, threads and buffers. A yellow node: it hits memory.max, the container's memory limit. A yellow node: the kernel OOM killer kills the process with exit code 137. A white node: the kubelet restarts it with reason OOMKilled. A black node: it repeats again and again, CrashLoopBackOff.](../images/openshift-resource-limits/1796026966685-947141954.png)

*A memory limit has no slow lane. The container is killed and restarted.*

This is what Tvisha saw. The output is from an OpenShift 4 cluster; pod names, times and counts will differ on yours.

```bash
oc get pods -n payments -l app=payments-api
```

```plaintext
NAME                           READY   STATUS             RESTARTS         AGE
payments-api-5b7d9c8f6-4hxtm   0/1     CrashLoopBackOff   15 (2m11s ago)   58m
payments-api-5b7d9c8f6-9pqzr   1/1     Running            16 (6m2s ago)    58m
payments-api-5b7d9c8f6-tl2vw   0/1     OOMKilled          15 (7m40s ago)   58m
```

```bash
oc describe pod payments-api-5b7d9c8f6-4hxtm -n payments | grep -A 16 'State:'
```

```plaintext
    State:          Waiting
      Reason:       CrashLoopBackOff
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Mon, 23 Nov 2026 10:41:07 +0530
      Finished:     Mon, 23 Nov 2026 10:44:52 +0530
    Ready:          False
    Restart Count:  15
    Limits:
      cpu:     500m
      memory:  2Gi
    Requests:
      cpu:     500m
      memory:  2Gi
    Liveness:     http-get http://:8080/actuator/health/liveness delay=60s timeout=1s period=10s #success=1 #failure=3
```

The heap alone was allowed to reach 3 GB, and a JVM also needs memory for metaspace, thread stacks and native buffers. As soon as traffic filled the heap past about 1.8 GB, the whole process crossed 2 GiB and was killed.

> **Note**
> 
> If a pod shows OOMKilled, compare the runtime's own memory settings (Java -Xmx, Node.js --max-old-space-size, Python worker counts) with the container limit. The limit must be larger than everything the process can grow to, not just the heap.

---

## 4. Hitting the CPU Limit: Throttling

CPU works differently. The Linux CFS scheduler gives each container a **quota** of CPU time per period, which is 100 milliseconds by default. A limit of 500m means 50ms of CPU time in every 100ms. A multi threaded JVM can burn that 50ms in the first few milliseconds of a period, and then every thread waits for the next period.

![CPU throttling flow in two rows. First row, left to right: the container wants CPU during a busy JVM startup, the yellow CFS quota node says 500m equals 50ms per 100ms, and the yellow node says the quota is used up early in the period. Second row: the container is throttled and waits for the next period, leading to the black node, slow responses while the process stays alive.](../images/openshift-resource-limits/1796026967501-296974803.png)

*Over the CPU limit, nothing is killed. The container just runs slower.*

That was Tvisha's second problem. With only 500m, the Spring Boot app took close to 3 minutes to start. The liveness probe began checking after 60 seconds and failed three times, so the kubelet restarted containers that were only slow, not broken. You can see throttling with this PromQL in *Observe* then *Metrics*:

```plaintext
sum(rate(container_cpu_cfs_throttled_periods_total{namespace="payments",container="payments-api"}[5m]))
/
sum(rate(container_cpu_cfs_periods_total{namespace="payments",container="payments-api"}[5m]))
```

*The share of CFS periods in which the container was throttled. Tvisha saw values near 0.9 during startup.*

The fix was a CPU limit of 2 with a request of 500m, so the container is placed as a half CPU pod but can burst to two CPUs while it warms up. Some teams leave CPU limits off for latency sensitive services and rely on requests for fairness, but almost everyone keeps a memory limit.

---

## 5. Seeing Limits From Inside and Outside

Change limits on a live deployment with `oc set resources`, then copy the change into Git.

```bash
oc set resources deployment/payments-api -n payments -c payments-api --requests=cpu=500m,memory=2Gi --limits=cpu=2,memory=2Gi
```

```plaintext
deployment.apps/payments-api resource requirements updated
```

Inside the container, the limits are plain cgroup files. On nodes using cgroup v2, the default for new OpenShift 4.14 and later clusters, you can read them directly:

```bash
oc exec deploy/payments-api -n payments -- cat /sys/fs/cgroup/memory.max /sys/fs/cgroup/cpu.max
```

```plaintext
2147483648
200000 100000
```

2147483648 bytes is exactly 2 GiB. `200000 100000` means 200ms of CPU time in every 100ms period, which is 2 CPUs. To confirm why a container last died, read its last state directly:

```bash
oc get pod payments-api-5b7d9c8f6-4hxtm -n payments -o jsonpath='{.status.containerStatuses[0].lastState.terminated.reason}{" "}{.status.containerStatuses[0].lastState.terminated.exitCode}{"\n"}'
```

```plaintext
OOMKilled 137
```

---

## 6. Project Guard Rails: LimitRange and Quota

Platform teams rarely trust every developer to set limits. OpenShift gives two project level objects for this.

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: payments-limits
  namespace: payments
spec:
  limits:
    - type: Container
      default:
        cpu: "1"
        memory: 1Gi
      defaultRequest:
        cpu: 200m
        memory: 512Mi
      max:
        cpu: "4"
        memory: 8Gi
```

*default fills in missing limits, defaultRequest fills in missing requests, and max rejects any container asking for more.*

| Object | What it controls | Example effect |
|---|---|---|
| LimitRange default | Limit added when a container has none | A pod with no limits gets 1 CPU and 1Gi |
| LimitRange max | Largest limit one container may set | A 10Gi limit is rejected |
| ResourceQuota limits.memory | Total of all memory limits in the project | New pods fail once the total is reached |
| ResourceQuota limits.cpu | Total of all CPU limits in the project | Every pod must then declare a CPU limit or get a default |

A container asking for more than the max is refused with a message like `maximum memory usage per Container is 8Gi, but limit is 10Gi`, shown in the ReplicaSet events for a deployment.

---

## 7. Tvisha's Monday, Replayed Properly

1. **Read the reason:** the last state said OOMKilled with exit code 137, so this was memory, not a code bug.
2. **Compare settings:** the image ran Java with `-Xmx3g` inside a 2Gi limit.
3. **Fix the runtime:** remove -Xmx and set `-XX:MaxRAMPercentage=75.0`, so the heap is about 1.5 GiB and the rest covers non heap memory.
4. **Fix CPU:** keep the 500m request, raise the CPU limit to 2 so startup is not throttled.
5. **Fix the probe:** add a startup probe so liveness checks wait until the app has actually started.
6. **Verify:** zero restarts over the next Monday peak, startup down to 40 seconds, memory steady near 1.6 GiB.

> 💡 **Why memory request equals memory limit here**
> 
> Tvisha set the memory request equal to the limit. That reserves the full 2 GiB on the node, so the pod is never placed on a node that cannot really hold it, and the pod is not evicted for using more than it asked for. For a payments service that is worth the extra reservation.

---

## 8. Common Myths

**✅ Pros**

- Reality: going over a CPU limit throttles the container; it is never killed for CPU.
- Reality: the scheduler ignores limits, so a node's total limits can exceed its capacity.
- Reality: a memory limit must cover heap plus everything else the process uses.
- Reality: a very low CPU limit can make healthy apps fail their probes.

**❌ Cons**

- Myth: a container that uses too much CPU gets killed.
- Myth: limits guarantee a pod will get that much on the node.
- Myth: setting -Xmx equal to the memory limit is safe.
- Myth: tighter CPU limits always make a cluster more stable.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Heap size larger than the memory limit | Repeated OOMKilled and CrashLoopBackOff | Size the heap from the limit with MaxRAMPercentage |
| Tiny CPU limit on a JVM or Node.js app | Slow startup, failed probes, restarts | Higher CPU limit or none, plus a startup probe |
| No memory limit at all | One leak can push the node into eviction | Always set a memory limit |
| Request higher than limit | The API server rejects the pod | Keep request less than or equal to limit |
| Treating exit code 137 as an app bug | Hours spent reading code | Check lastState reason for OOMKilled first |

---

## 10. Interview Questions on This Topic

Limits come up in almost every OpenShift interview, usually as an OOMKilled or slow pod scenario.

| Question | What a strong answer includes |
|---|---|
| Request vs limit? | Scheduling reservation vs hard ceiling enforced by the cgroup |
| What happens over the CPU limit? | CFS quota, throttling, slower responses, not killed |
| What happens over the memory limit? | Kernel OOM kill, OOMKilled, exit code 137, restart |
| How do you debug OOMKilled? | lastState, runtime memory settings, metrics, right sized limit |
| How do you enforce limits for all teams? | LimitRange defaults and max, ResourceQuota on limits |

#### A weak answer and a strong one

> Limits stop a pod from using too much. If a pod crashes, I increase its limit.

> A limit is a per container ceiling the kernel enforces through cgroups. Over the CPU limit the container is throttled by the CFS quota; over the memory limit it is OOMKilled with exit code 137. I once fixed a Spring Boot service running -Xmx3g inside a 2Gi limit by switching to MaxRAMPercentage 75, raising the CPU limit to 2 for startup and adding a startup probe. Restarts went from 46 an hour to zero.

The strong answer separates CPU and memory behaviour, names the exact signals and fixes a root cause instead of only raising a number.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. This exercise causes an OOM kill on purpose.

- **Create a pod:** save the pod YAML below as `memhog.yaml` and run `oc apply -f memhog.yaml`. It tries to grab 300 MiB inside a 128Mi limit.
- **Watch it:** `oc get pod memhog -w` until the status shows OOMKilled.
- **Read the reason:** use the jsonpath command from section 5 on `memhog` and confirm OOMKilled and 137.
- **Peek at the cgroup:** run a long lived pod and `cat /sys/fs/cgroup/memory.max` inside it.
- **Clean up:** `oc delete pod memhog`.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: memhog
spec:
  restartPolicy: Never
  containers:
    - name: memhog
      image: registry.access.redhat.com/ubi9/python-311
      command: ["python3", "-c", "x = bytearray(300 * 1024 * 1024)"]
      resources:
        requests:
          cpu: 100m
          memory: 64Mi
        limits:
          cpu: 200m
          memory: 128Mi
```

*memhog.yaml: a pod built to be OOMKilled.*

---

## 12. Key Takeaways

- A limit is a per container ceiling enforced by the kernel; the scheduler ignores it.
- Over the CPU limit a container is throttled; over the memory limit it is OOMKilled with exit code 137.
- Runtime memory settings such as Java heap must fit inside the memory limit with room to spare.
- Very low CPU limits can cause slow starts and probe failures, so pair them with startup probes.
- LimitRange sets defaults and maximums, and ResourceQuota caps the total limits in a project.
- Next up is **Labels**, which shows how key value tags let services, deployments and oc commands find the right pods.
