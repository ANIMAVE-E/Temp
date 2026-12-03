# OOMKilled

*Kubernetes › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-oomkilled

Yuvan was a DevOps engineer at a logistics company in Chennai. Every month, right after midnight on the 1st, a service called `invoice-worker` generated GST invoices for about 40,000 business customers. It ran as 4 Pods on Amazon EKS with a memory limit of 768Mi, and on a normal night it finished in about 50 minutes.

On 1 November the volume was almost three times higher because of the festival season. At 1:22 AM the first Pod disappeared mid batch. Then the second. By 2 AM all 4 Pods showed restart counts in double digits and two were in CrashLoopBackOff. Yuvan's first move was to double the memory limit to 1536Mi. It helped for 20 minutes, then the kills came back. Invoices went out 3 hours late and the support team spent Monday answering angry calls. The application logs showed nothing at all, because a process killed this way never gets a chance to write a last line.

![Map of this topic. A black header node OOMKilled points to six parts in a dashed box. What it means, the kernel killed it. How limits are enforced, cgroups and exit code 137. Requests, limits and QoS, who dies first. Kill, evict or system OOM, three different stories. Runtimes and memory, JVM, Node.js and Python. And interview questions, what they really ask.](../images/kubernetes-oomkilled/1796029638789-223264367.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OOMKilled Means

> 💡 **In one line**
> 
> OOMKilled means the Linux kernel killed a container's process because the container tried to use more memory than its limit allowed, and Kubernetes reports it with exit code 137.

OOM stands for **out of memory**. Kubernetes does not decide to kill the container. The Linux kernel does it, through a component called the OOM killer, and the kubelet simply records what happened. The process receives `SIGKILL`, which cannot be caught or handled. No shutdown hook runs, no final log line is written, no open request finishes.

Because the container exits, its restart policy kicks in. If it keeps hitting the limit after each restart, you will see CrashLoopBackOff on top of OOMKilled, exactly as in Yuvan's case. The previous topic's exit code table already listed 137; this topic explains where it comes from and how to stop it.

> CPU over the limit gets slowed down. Memory over the limit gets killed.

---

## 2. How Memory Limits Are Enforced

When you set `resources.limits.memory`, the kubelet passes it to the container runtime, which writes it into the container's **cgroup**. On modern nodes using cgroup v2 that value lands in a file called `memory.max`. The kernel counts every page the container's processes use and steps in the moment the total crosses that line.

![How a memory limit is enforced, from top to bottom. The app allocates memory for heap, buffers and threads. The container cgroup usage reaches the limit, highlighted in yellow. The kernel OOM killer picks a process inside the container, also highlighted. That process gets SIGKILL, with no cleanup and exit code 137. Finally the kubelet records it with Reason OOMKilled and restarts the container, shown in black.](../images/kubernetes-oomkilled/1796029639796-226021688.png)

*The limit is enforced by the kernel, not by Kubernetes. The kubelet only reports the result.*

- **Memory is not compressible:** CPU time can be shared out more slowly, so a CPU limit only throttles. Memory already in use cannot be taken back, so the only option is to kill.
- **Exit code 137:** 128 plus signal 9, which is SIGKILL. The Reason field OOMKilled tells you the kernel memory killer sent it.
- **What counts:** heap, native memory, thread stacks, memory mapped files and the parts of the page cache that cannot be dropped all count against the cgroup.

---

## 3. Spotting an OOMKill

The outputs below are from an EKS cluster running Kubernetes 1.33 on Amazon Linux 2023 nodes; your numbers will differ.

#### Step 1: read Last State

```bash
kubectl describe pod invoice-worker-7d4b9c8f5-k2m8p -n billing
```

*Look at the container's Last State, Restart Count and Limits.*

```plaintext
    State:          Running
      Started:      Sun, 01 Nov 2026 01:22:47 +0530
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Sun, 01 Nov 2026 01:14:02 +0530
      Finished:     Sun, 01 Nov 2026 01:22:31 +0530
    Ready:          True
    Restart Count:  6
    Limits:
      memory:  768Mi
    Requests:
      cpu:     500m
      memory:  512Mi
```

The Pod looks Running and Ready right now, which is why OOMKills are easy to miss. Last State and Restart Count tell the real story. For a quick check across Pods, pull just the reason.

```bash
kubectl get pods -n billing -l app=invoice-worker \
  -o custom-columns='NAME:.metadata.name,RESTARTS:.status.containerStatuses[0].restartCount,LAST:.status.containerStatuses[0].lastState.terminated.reason'
```

```plaintext
NAME                             RESTARTS   LAST
invoice-worker-7d4b9c8f5-k2m8p   6          OOMKilled
invoice-worker-7d4b9c8f5-p9x4r   7          OOMKilled
invoice-worker-7d4b9c8f5-t5w2z   5          OOMKilled
invoice-worker-7d4b9c8f5-z8n6q   6          OOMKilled
```

#### Step 2: watch live usage

```bash
kubectl top pod -n billing --containers
```

*Needs metrics-server. Shows current usage, refreshed about every 15 seconds, so short spikes can hide between samples.*

```plaintext
POD                              NAME             CPU(cores)   MEMORY(bytes)
invoice-worker-7d4b9c8f5-k2m8p   invoice-worker   812m         741Mi
invoice-worker-7d4b9c8f5-p9x4r   invoice-worker   790m         702Mi
```

#### Step 3: confirm on the node

```bash
sudo journalctl -k --since "01:00" | grep -i -E "oom-killer|killed process"
```

*Run on the worker node. The kernel log names the process, its memory and the cgroup.*

```plaintext
Nov 01 01:22:31 ip-10-0-3-57 kernel: java invoked oom-killer: gfp_mask=0xcc0(GFP_KERNEL), order=0, oom_score_adj=968
Nov 01 01:22:31 ip-10-0-3-57 kernel: Memory cgroup out of memory: Killed process 48213 (java) total-vm:4318200kB, anon-rss:781944kB, file-rss:21312kB, shmem-rss:0kB, UID:1000 pgtables:2044kB oom_score_adj:968
```

**Memory cgroup out of memory** confirms the container hit its own limit. The node itself had plenty of free RAM.

---

## 4. Requests, Limits and QoS Classes

Two numbers control memory for each container. The **request** is what the scheduler reserves on a node. The **limit** is the hard ceiling the kernel enforces. Together they decide the Pod's Quality of Service class, which decides who is killed first when a node runs short.

| QoS class | How you get it | When the node runs short |
|---|---|---|
| Guaranteed | Every container sets CPU and memory requests equal to limits | Killed or evicted last |
| Burstable | At least one request or limit set, but not Guaranteed | In the middle; higher usage over request means earlier |
| BestEffort | No requests or limits on any container | Evicted and killed first |

```bash
kubectl get pod invoice-worker-7d4b9c8f5-k2m8p -n billing -o jsonpath='{.status.qosClass}{"\n"}'
```

```plaintext
Burstable
```

Here is the fixed Deployment. The memory request now equals the limit, so the scheduler only places the Pod where the full 1536Mi really exists. CPU has a request but no limit, which keeps the Pod Burstable but avoids throttling during heavy PDF work.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: invoice-worker
  namespace: billing
spec:
  replicas: 4
  selector:
    matchLabels:
      app: invoice-worker
  template:
    metadata:
      labels:
        app: invoice-worker
    spec:
      containers:
        - name: invoice-worker
          image: registry.example.in/billing/invoice-worker:5.2.0
          env:
            - name: BATCH_SIZE
              value: "500"
          resources:
            requests:
              cpu: 500m
              memory: 1536Mi
            limits:
              memory: 1536Mi
```

*Memory request equals limit, and the worker now processes invoices in batches of 500 instead of loading the whole month.*

---

## 5. OOMKilled, Evicted and System OOM

Three different events all get called "memory issues" in incident channels. They have different causes and different fixes, so name the right one.

![Decision diagram from top to bottom. A container or Pod died, check describe first. Three arrows lead to three cases side by side. Last State OOMKilled, highlighted in yellow, means it hit its own memory limit, and the fix is to raise the limit or cut usage. Pod status Evicted means the kubelet freed node memory, and the fix is to set requests and add capacity. A SystemOOM node event means the whole node ran out, and the fix is to reserve memory for the system. Each fix is in a black box.](../images/kubernetes-oomkilled/1796029640687-484174308.png)

*Same symptom, three different mechanisms. The describe output tells you which one you have.*

|  | Container OOMKilled | Pod Evicted | System OOM |
|---|---|---|---|
| Who acts | Kernel, inside the container cgroup | kubelet, under node memory pressure | Kernel, for the whole node |
| Trigger | Container usage reaches its limit | Node available memory falls below the eviction threshold | Node truly runs out before the kubelet reacts |
| What you see | Last State OOMKilled, exit 137, same Pod restarts | Pod status Failed, reason Evicted, a new Pod is created | Node event SystemOOM, containers killed by oom_score |
| Usual fix | Right size the limit or fix the leak | Set realistic requests, add nodes | Tune system-reserved and eviction thresholds |

> **Note**
> 
> The default hard eviction threshold for memory is memory.available below 100Mi. Managed node groups often set their own values, so check the kubelet config on your nodes before assuming the default.

---

## 6. Runtimes That Ignore Your Limit

Many OOMKills are not leaks. The runtime simply does not know how much memory it is allowed, so it grows past the limit before its own garbage collector feels any pressure.

- **Java:** modern JDKs read the cgroup limit, but a hard coded `-Xmx` overrides that. Prefer `-XX:MaxRAMPercentage` so the heap scales with the limit and leaves room for native memory.
- **Node.js:** set `--max-old-space-size` in MiB to well below the container limit, for example 1024 for a 1536Mi limit.
- **Python:** there is no heap cap; memory grows with the data you load. Stream large files and process in batches instead of reading everything at once.

This was Yuvan's real bug. The Dockerfile still said `-Xmx1g` from the days of a 2 GB virtual machine. With a 768Mi limit, the JVM thought it had 1 GiB of heap to fill, so it never collected garbage hard enough before the kernel stepped in. Doubling the limit only moved the line. Here is the fixed Dockerfile.

```dockerfile
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY target/invoice-worker.jar app.jar
USER 1000
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75.0 -XX:+ExitOnOutOfMemoryError"
ENTRYPOINT ["java", "-jar", "app.jar"]
```

*Heap is capped at 75% of the container limit, leaving 25% for metaspace, threads and native buffers.*

- **MaxRAMPercentage=75.0:** with a 1536Mi limit the heap tops out around 1152Mi.
- **ExitOnOutOfMemoryError:** if the heap is truly exhausted, the JVM exits on its own with a clear Java error in the logs, instead of a silent kernel kill.
- **USER 1000:** runs as a non root user, a good habit for any image.

---

## 7. Yuvan's Incident, Replayed Properly

Here is the same month end with the right steps. The batch finishes on time and nobody guesses.

1. **Confirm the kill:** `kubectl describe pod` shows Last State OOMKilled with exit code 137 on all 4 Pods.
2. **Rule out the node:** the kernel log says *Memory cgroup out of memory*, so the container hit its own limit.
3. **Measure real usage:** a Grafana panel on `container_memory_working_set_bytes` shows each Pod climbing steadily to the limit during the batch.
4. **Find the cause:** the Dockerfile's `-Xmx1g` was larger than the 768Mi limit, and the worker loaded the whole month into memory.
5. **Fix both sides:** switch to `MaxRAMPercentage`, process invoices in batches of 500, and set the memory request and limit to 1536Mi.
6. **Guard the future:** alert when working set stays above 85% of the limit for 10 minutes, so the next spike pages someone before a kill.

```bash
kubectl apply -f invoice-worker.yaml
kubectl rollout status deployment/invoice-worker -n billing --timeout=5m
kubectl top pod -n billing --containers
```

*Apply the fix, wait for the rollout, then check usage during the next batch.*

```plaintext
deployment.apps/invoice-worker configured
deployment "invoice-worker" successfully rolled out
POD                              NAME             CPU(cores)   MEMORY(bytes)
invoice-worker-6f8c7d9b4-b7k3m   invoice-worker   934m         1018Mi
invoice-worker-6f8c7d9b4-h2q9x   invoice-worker   901m         987Mi
```

> 💡 **What changed**
> 
> Raising the limit alone was a guess. What fixed it was matching the runtime to the limit, cutting peak memory with batching, and giving the scheduler an honest request. Usage now peaks around 1 GiB, well under the 1536Mi line.

---

## 8. Common Myths

**✅ Pros**

- Reality: OOMKilled means the container hit its own limit, even when the node has free RAM.
- Reality: if the runtime is not sized to the limit, a bigger limit only delays the next kill.
- Reality: the kernel sends SIGKILL, so the app cannot log or clean up before it dies.
- Reality: no limit means the container can grow until the whole node is in trouble.

**❌ Cons**

- Myth: OOMKilled means the node ran out of memory.
- Myth: doubling the memory limit always fixes OOMKills.
- Myth: the application logs will show why it was killed.
- Myth: leaving out memory limits is the safest option.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coded -Xmx larger than the limit | The heap grows past the limit and the kernel kills the JVM | Use MaxRAMPercentage, or set Xmx well under the limit |
| Memory request far below the limit | Pods are packed tightly and evicted under node pressure | Set the memory request close to or equal to the limit |
| Sizing from kubectl top once | Short spikes are missed between samples | Size from peak working set over days in Prometheus |
| Looking only at current State | Running and Ready hides the OOMKill in Last State | Check Last State and Restart Count |
| Loading whole files or tables into memory | Usage grows with data volume until a busy day kills it | Stream and process in batches |

---

## 10. Interview Questions on This Topic

Memory questions appear in nearly every Kubernetes interview, often mixed with requests, limits and QoS.

| Question | What a strong answer includes |
|---|---|
| What does OOMKilled mean? | The kernel OOM killer sent SIGKILL because the cgroup hit its memory limit; exit 137 |
| CPU limit vs memory limit? | CPU is throttled; memory over the limit is killed |
| OOMKilled vs Evicted? | Container limit and kernel kill versus kubelet freeing node memory and replacing the Pod |
| What are QoS classes? | Guaranteed, Burstable, BestEffort, set by requests and limits; BestEffort goes first |
| A Java app keeps getting OOMKilled. Where do you look? | Xmx versus limit, MaxRAMPercentage, native memory, then real usage over time |

#### A weak answer and a strong one

> OOMKilled means the pod ran out of memory, so I would increase the memory limit.

> It means the container's cgroup hit its memory limit and the kernel OOM killer sent SIGKILL, so the exit code is 137 and the app cannot log anything. I confirm it in Last State, check the kernel log to rule out a node level OOM, and look at peak working set in Prometheus. Then I check the runtime: last month our JVM had Xmx1g inside a 768Mi limit. We moved to MaxRAMPercentage, batched the work and set request equal to limit.

The strong answer explains who kills, how to prove it, how it differs from node problems and ends with a fix that addresses the cause, not just the number.

---

## 11. Try This Today

Trigger an OOMKill on a free local kind cluster in about 10 minutes. This manifest asks a stress tool for 250M while the limit is only 100Mi.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: memhog
spec:
  containers:
    - name: memhog
      image: polinux/stress
      command: ["stress"]
      args: ["--vm", "1", "--vm-bytes", "250M", "--vm-hang", "1"]
      resources:
        requests:
          memory: 50Mi
        limits:
          memory: 100Mi
```

*Save as memhog.yaml.*

```bash
kind create cluster --name lab
kubectl apply -f memhog.yaml
kubectl get pod memhog -w
```

```plaintext
NAME     READY   STATUS              RESTARTS     AGE
memhog   0/1     ContainerCreating   0            1s
memhog   0/1     OOMKilled           0            6s
memhog   0/1     OOMKilled           1 (3s ago)   9s
memhog   0/1     CrashLoopBackOff    1 (12s ago)  18s
```

- **Read it:** run `kubectl describe pod memhog` and find Reason OOMKilled and Exit Code 137.
- **Fix it:** change `--vm-bytes` to `80M`, delete and reapply, and watch it stay Running.
- **Check QoS:** print `.status.qosClass` with the JSONPath command from section 4.
- **Clean up:** `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- OOMKilled means the kernel killed the container because it reached its memory limit; the exit code is 137.
- CPU over the limit is throttled, but memory over the limit is killed with no chance to clean up.
- Check Last State, the kernel log and peak working set, not just the current status.
- OOMKilled, Evicted and system OOM are different mechanisms with different fixes.
- Size the runtime to the limit with settings like MaxRAMPercentage, and keep memory requests honest.
- Next up is **Failed Scheduling**, which covers Pods that never reach a node at all because no node fits their requests, taints or rules.
