# Memory optimization

*OpenShift › Performance Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-memory-optimization

Yuvan looked after the platform at a general insurance company in Pune. Month end was claims season: hospitals and garages uploaded bills, photos and discharge summaries, and the `claims-service` on OpenShift processed them. On the last Friday of October, its 12 pods restarted 31 times each in a single day. Every restart dropped the uploads in flight, and by evening 1,800 customers had seen "Upload failed, please try again".

The team had already raised the memory limit twice, from 1Gi to 2Gi and then to 4Gi, and the restarts kept coming. Worse, at 6 PM two other teams reported their pods vanishing from the same worker nodes with a status of *Evicted*. Yuvan stopped raising numbers and started asking a different question: where is all this memory actually going, and who is OpenShift really protecting?

![Map of this topic. A black header node says Memory optimization and points to six parts. Requests and limits, scheduling and memory.max. OOMKilled or Evicted, a container or a node problem. Working set, the number that counts. Runtime heap settings for the JVM, Node.js and Go. Yuvan's month end, 31 restarts down to zero. Interview questions, what they really ask.](../images/openshift-memory-optimization/1796029048619-8150523.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Memory Optimization Means on OpenShift

> 💡 **In one line**
> 
> Memory optimization on OpenShift is the work of setting each container's memory request and limit from what it really uses, making the runtime inside respect that limit, and keeping nodes from promising more memory than they have, so pods are neither OOMKilled nor evicted and you do not pay for idle RAM.

The big difference from CPU is that memory is **not compressible**. When a container wants more CPU than it may have, it is slowed down. When it wants more memory than it may have, something is killed. There is no gentle middle ground, so mistakes show up as restarts, not as slowness.

Memory is written in bytes with binary suffixes: `512Mi` is 512 mebibytes, `1Gi` is 1024Mi. Watch the case and the `i`: `1G` is a decimal gigabyte, and `1m` would mean one thousandth of a byte, which is a real and painful typo.

---

## 2. How OpenShift Enforces Memory

The request and the limit do two separate jobs, and they fail in two separate ways.

![How memory settings are enforced. A pod spec with a request of 1Gi and a limit of 1536Mi splits into two yellow nodes. The memory request, which the scheduler reserves on a node. The memory limit, which the kubelet writes as memory.max. The request leads to a white node: when the node runs low, the kubelet evicts pods that use more than their request. The limit leads to a black node: when the container goes over its limit, the kernel OOM kills it with exit code 137.](../images/openshift-memory-optimization/1796029049332-15819764.png)

*A limit problem kills one container. A request problem can empty a node.*

- **Request:** the scheduler only places a pod where that much memory is still unreserved. Later, if the node itself runs short, the kubelet evicts pods that use more than their request first.
- **Limit:** CRI-O writes it into the cgroup v2 file `memory.max`. If the container's memory goes past it, the kernel OOM killer ends a process inside, and OpenShift reports `OOMKilled` with exit code 137, which is 128 plus signal 9.
- **Node allocatable:** each worker keeps some memory back for the OS, CRI-O and the kubelet. Only the rest, the *allocatable* memory, is offered to pods.

Requests can add up to at most the allocatable memory of a node. Limits can add up to far more, which is called **overcommit**. Overcommit is safe only while pods stay near their requests. Yuvan's pods asked for 512Mi each and were allowed 4Gi, so a busy month end could promise the same RAM to several pods at once.

---

## 3. Finding Out What Really Happened

#### OOMKilled or Evicted?

```bash
oc get pods -n claims -l app=claims-service
oc describe pod claims-service-6b8d9c7f4-xk2lp -n claims | grep -A 6 'Last State'
```

```plaintext
NAME                             READY   STATUS    RESTARTS        AGE
claims-service-6b8d9c7f4-xk2lp   1/1     Running   31 (12m ago)    19h
claims-service-6b8d9c7f4-p9wqd   1/1     Running   29 (26m ago)    19h
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Fri, 30 Oct 2026 16:58:02 +0530
      Finished:     Fri, 30 Oct 2026 17:41:47 +0530
    Ready:          True
    Restart Count:  31
```

*From Yuvan's cluster on the day of the incident.*

An evicted pod looks different. It is not restarted in place; it stays behind with a status of `Failed` and a message from the kubelet.

```plaintext
Status:   Failed
Reason:   Evicted
Message:  The node was low on resource: memory. Threshold quantity: 100Mi, available: 87232Ki. Container report-worker was using 2811904Ki, request is 256Mi, has larger consumption of memory.
```

![Decision flow after a pod restarts or disappears. Start at the black node: pod restarted or gone, run oc describe pod. A yellow question asks which reason is shown. If OOMKilled, the container hit its own limit, so fix the heap settings or raise the limit. If Evicted, the node ran out of memory, so fix requests and overcommit. If Error, a grey node says it is not memory, so read the app logs.](../images/openshift-memory-optimization/1796029050201-844151242.png)

*The reason field tells you whether to fix the container or the node.*

#### Read the cgroup directly

```bash
oc exec -n claims deploy/claims-service -- cat /sys/fs/cgroup/memory.max /sys/fs/cgroup/memory.current /sys/fs/cgroup/memory.events
```

```plaintext
4294967296
4171849728
low 0
high 0
max 1913
oom 31
oom_kill 31
```

*memory.max is the 4Gi limit in bytes. memory.events counts how many times the limit was hit and how many processes were OOM killed.*

#### Working set: the number that counts

The metric to watch is `container_memory_working_set_bytes`. It is the memory in use minus file cache that the kernel can easily drop. The kubelet uses the working set for eviction decisions, and it is what `oc adm top pods` shows. Raw usage includes cache and always looks scary. In **Observe** and then **Metrics** in the console, compare working set with the limit:

```plaintext
max by (pod) (container_memory_working_set_bytes{namespace="claims", container="claims-service"})
  /
max by (pod) (kube_pod_container_resource_limits{namespace="claims", container="claims-service", resource="memory"})
```

*A ratio that climbs past 0.9 and drops to zero again is the shape of an OOMKill loop.*

---

## 4. Right Sizing Requests and Limits

As with CPU, start with real data. A VPA in `Off` mode records memory use and recommends a target without touching any pod. For memory, many teams set the request *equal* to the limit on important services, because a pod that uses more than its request is first in line when the node runs short.

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: claims-service-vpa
  namespace: claims
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: claims-service
  updatePolicy:
    updateMode: "Off"
  resourcePolicy:
    containerPolicies:
      - containerName: claims-service
        controlledResources: ["memory"]
        minAllowed:
          memory: 512Mi
        maxAllowed:
          memory: 4Gi
```

*Recommend memory only, within sensible bounds.*

```bash
oc get vpa claims-service-vpa -n claims -o jsonpath='{.status.recommendation.containerRecommendations[0]}'
```

```plaintext
{"containerName":"claims-service","lowerBound":{"memory":"1048576000"},"target":{"memory":"1273339904"},"uncappedTarget":{"memory":"1273339904"},"upperBound":{"memory":"1610612736"}}
```

*Output after two weeks, once heap settings were fixed. The target is about 1.19Gi.*

Yuvan rounded the target up to 1536Mi and used it for both request and limit. That leaves headroom above the VPA target, and every byte the pod may use is a byte the scheduler has truly reserved.

---

## 5. Make the Runtime Respect the Limit

This was the real cause of Yuvan's restarts. Someone had set `-XX:MaxRAMPercentage=95` so the JVM heap could use 95% of the container limit. But a JVM also needs memory outside the heap: metaspace, thread stacks, the JIT code cache, direct buffers for file uploads. With the heap at 95%, those pushed the container over every time, at 1Gi, 2Gi and 4Gi alike. Raising the limit only made the heap bigger.

| Runtime | Default behaviour in a container | What to set |
|---|---|---|
| Java 17 and later | Max heap is 25% of the container limit | MaxRAMPercentage around 60 to 75, leaving room for off heap memory |
| Node.js | V8 picks a heap size that may not match your limit | --max-old-space-size in MiB, below the limit |
| Go 1.19 and later | GC does not know the limit unless told | GOMEMLIMIT a little under the container limit |
| Python with Gunicorn | Each worker is a separate process with its own memory | Workers times per worker memory, below the limit |

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-service
  namespace: claims
spec:
  replicas: 12
  selector:
    matchLabels:
      app: claims-service
  template:
    metadata:
      labels:
        app: claims-service
    spec:
      containers:
        - name: claims-service
          image: image-registry.openshift-image-registry.svc:5000/claims/claims-service:5.3.1
          env:
            - name: JAVA_TOOL_OPTIONS
              value: "-XX:MaxRAMPercentage=70 -XX:+ExitOnOutOfMemoryError"
          resources:
            requests:
              cpu: 600m
              memory: 1536Mi
            limits:
              memory: 1536Mi
```

*Request equals limit, heap at 70% of 1536Mi, and the JVM exits cleanly if the heap itself is exhausted.*

> **Note**
> 
> `-XX:+ExitOnOutOfMemoryError` makes the JVM exit on a heap OutOfMemoryError instead of limping on in a broken state. OpenShift then restarts it, and the log says exactly why.

---

## 6. Keep Nodes Honest

Evictions are a node level problem. Check how much each worker has promised:

```bash
oc describe node ip-10-0-63-114.ap-south-1.compute.internal | grep -A 8 'Allocated resources'
```

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests       Limits
  --------           --------       ------
  cpu                5210m (69%)    9 (120%)
  memory             13442Mi (45%)  41984Mi (141%)
  ephemeral-storage  0 (0%)         0 (0%)
```

*From a 32 GiB worker before the fix. Requests look relaxed, limits promise 141% of the RAM.*

Memory limits at 141% of allocatable means that if every pod uses its full limit, the node is short by about 12 GiB, and the kubelet starts evicting. The cure is to bring requests closer to real use, so the scheduler stops packing pods that will grow.

| Setting | Where it lives | Use it for |
|---|---|---|
| Request equal to limit | Pod spec | Critical services that must not be evicted first |
| LimitRange defaults | Namespace | Giving every container sane defaults |
| ResourceQuota on memory | Namespace | Capping a team's total requests and limits |
| Cluster Resource Override Operator | Cluster or namespace | Deliberate overcommit as a percent of limit |
| autoSizingReserved in KubeletConfig | Machine config pool | Reserving memory for the OS and kubelet |

---

## 7. Yuvan's Month End, Fixed Properly

1. **Read the reason:** `oc describe pod` showed OOMKilled with exit code 137, while the other teams' pods showed Evicted.
2. **Checked the cgroup:** `memory.events` showed 31 OOM kills against a 4Gi `memory.max`.
3. **Found the cause:** a heap at 95% of the limit left no room for metaspace, threads and upload buffers.
4. **Fixed the runtime:** set `MaxRAMPercentage=70` and `ExitOnOutOfMemoryError`.
5. **Right sized:** watched a VPA for two weeks and set request and limit to 1536Mi.
6. **Cleaned up the nodes:** memory limits on the workers fell from 141% to 96% of allocatable.

The November month end processed 2.4 lakh uploads with zero OOMKills and zero evictions. Each pod now reserved 1.5Gi instead of being allowed 4Gi, so the 12 pods fit comfortably and two other teams stopped losing workloads at 6 PM.

> 💡 **What changed**
> 
> The limit went down, not up, and the restarts stopped. The memory was never too small. The JVM had been told to grab almost all of it for the heap, and the nodes had been told a story about requests that was far from the truth.

---

## 8. Common Myths

**✅ Pros**

- Reality: if the runtime sizes itself from the limit, a bigger limit just means a bigger heap.
- Reality: Evicted means the node ran short; OOMKilled means the container hit its own limit.
- Reality: working set, not raw usage, is what the kubelet acts on.
- Reality: memory cannot be throttled, so going over the limit kills a process.

**❌ Cons**

- Myth: raising the memory limit always stops OOMKills.
- Myth: Evicted and OOMKilled are the same thing.
- Myth: memory usage including cache is the number to alert on.
- Myth: a container over its memory limit is just slowed down like CPU.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Heap set close to the limit | Off heap memory pushes it over, exit 137 | Keep heap near 60 to 75% of the limit |
| Tiny request, huge limit | Node overcommits and evicts other pods | Set request near real use, often equal to limit |
| Writing 1G or 1m instead of 1Gi | Wrong units, surprising limits | Always use Mi and Gi |
| Alerting on usage with cache | Constant false alarms | Alert on working set against the limit |
| Only restarting the pod | The OOM loop returns within the hour | Read the reason and memory.events first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| OOMKilled versus Evicted? | Container over its limit and killed by the kernel, versus node under pressure and kubelet removing pods |
| What does exit code 137 mean? | 128 plus signal 9, SIGKILL, usually the OOM killer |
| Which memory metric matters? | container_memory_working_set_bytes, used by the kubelet for eviction |
| Why can a JVM be OOMKilled with a big limit? | Heap percentage too high, off heap memory such as metaspace, threads and buffers |
| Should memory request equal limit? | Often yes for critical pods: no overcommit and lower eviction risk |

#### A weak answer and a strong one

> When a pod gets OOMKilled I increase the memory limit until it stops.

> First I check whether it is OOMKilled or Evicted, because one is the container's limit and the other is node pressure. For an OOMKill I read memory.events and the working set against the limit, then check the runtime. At my last job a JVM had MaxRAMPercentage at 95, so raising the limit from 1Gi to 4Gi changed nothing. Setting it to 70 and making request equal to a VPA based limit of 1536Mi took us from 31 restarts a day to zero.

The strong answer separates the two failure modes, names exact files and metrics, and shows that the limit went down while reliability went up.

---

## 11. Try This Today

On the free Developer Sandbox for Red Hat OpenShift or on OpenShift Local, cause an OOMKill on purpose and read the evidence. It takes about 10 minutes.

```bash
oc create deployment memhog --image=registry.access.redhat.com/ubi9/python-311 -- python3 -c "import time; data = b'x' * (300 * 1024 * 1024); time.sleep(3600)"
oc set resources deployment/memhog --requests=memory=128Mi --limits=memory=200Mi
oc get pods -l app=memhog -w
```

*The program fills 300 MiB of real memory, which cannot fit under a 200Mi limit.*

- **Step 1:** watch the pod go to `OOMKilled` and then `CrashLoopBackOff`. Press Ctrl+C to stop watching.
- **Step 2:** run `oc describe pod -l app=memhog` and find the Reason and the Exit Code 137.
- **Step 3:** raise the limit to 512Mi with `oc set resources`, then run `oc adm top pods` and compare the working set with the new limit.
- **Clean up:** `oc delete deployment memhog`.

---

## 12. Key Takeaways

- Memory cannot be throttled: over the limit means an OOM kill with exit code 137.
- Requests drive scheduling and eviction order; limits become memory.max in the cgroup.
- OOMKilled is a container problem, Evicted is a node problem; read the reason before acting.
- Watch the working set, and keep runtime heaps well below the container limit.
- Set requests from VPA data, often equal to the limit for critical services, and keep node overcommit in check.
- Next up is **Resource requests**, which looks closely at how requests drive scheduling, quotas and capacity planning across the whole cluster.
