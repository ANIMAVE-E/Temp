# Node Not Ready

*Kubernetes › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-node-not-ready

Harsh ran the platform team at a food delivery company in Hyderabad. Their Kubernetes cluster was built with kubeadm on 18 virtual machines in a colocation data centre, each with 16 vCPUs and 32 GiB of RAM. On a Friday at 8:41 PM, right in the dinner rush, Slack lit up. Three worker nodes showed *NotReady*. Five minutes later the Pods on them were evicted, the remaining 15 nodes got crowded, and a fourth node went NotReady too.

For about nine minutes order tracking was patchy and roughly 2,300 orders showed a spinning map to customers. Harsh rebooted the broken nodes and they came back Ready, so everyone went back to dinner. The next Friday it happened again, at almost the same minute. Rebooting was treating the symptom. This lesson follows how Harsh found the real cause and made sure the third Friday was quiet.

![Map of this topic. A black header node, Node Not Ready, points to a dashed box with six parts. What NotReady means: True, False and Unknown. Heartbeats: leases and grace period. First look: describe node and leases. On the node: kubelet, containerd and dmesg. Pods at risk: taints and eviction. Interview questions: what they really ask.](../images/kubernetes-node-not-ready/1796029594045-552857422.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What NotReady Actually Means

> 💡 **In one line**
> 
> A node shows NotReady when its Ready condition is not True, either because the kubelet is reporting a real problem such as a dead container runtime (False) or because the control plane has stopped hearing from the kubelet at all (Unknown).

`kubectl get nodes` shows only one word, but the Ready condition has three possible values, and each points to a different kind of problem.

| Ready status | Who decided it | Typical meaning | Where to look first |
|---|---|---|---|
| True | kubelet | Runtime, network plugin and kubelet are healthy | Nothing to fix |
| False | kubelet | kubelet is alive and reporting a fault, for example the runtime or CNI is down | The condition message, then the kubelet logs |
| Unknown | Node lifecycle controller | kubelet stopped posting status: crash, freeze, power loss or network cut | The machine itself: console, SSH, memory, network |

This split is the single most useful idea in this lesson. **False** means the node is talking and telling you what hurts. **Unknown** means the node has gone silent, and the API server can only guess.

---

## 2. How Heartbeats Work

Every node has a Lease object in the `kube-node-lease` namespace. The kubelet renews it about every 10 seconds. Separately, it updates the full node status when something changes, and at least every 5 minutes. The node lifecycle controller inside kube-controller-manager watches these.

![Heartbeat flow from top to bottom. The kubelet renews its Lease every 10 seconds. The API server stores the Lease and node status. The node lifecycle controller, highlighted in yellow, watches for missed renewals. The flow splits. If the kubelet is still renewing, Ready stays True and nothing changes. If the node is silent too long, past the grace period, Ready becomes Unknown and unreachable taints are added, highlighted in yellow. After 300 seconds, Pods are evicted and recreated elsewhere, shown in black.](../images/kubernetes-node-not-ready/1796029595073-922243473.png)

*A silent node is first marked Unknown, and only after the toleration window do its Pods move.*

- **Grace period:** `--node-monitor-grace-period` on kube-controller-manager. It was 40 seconds for years, and Kubernetes 1.32 raised the default to 50 seconds. Harsh's 1.31 cluster used 40.
- **Taints:** an Unknown node gets `node.kubernetes.io/unreachable`; a False node gets `node.kubernetes.io/not-ready`. Both come as NoSchedule and NoExecute.
- **Default toleration:** the DefaultTolerationSeconds admission plugin gives every Pod 300 seconds of tolerance for both NoExecute taints. That is the five minute gap Harsh saw.

---

## 3. The First Look From kubectl

Start from your laptop before touching any machine. The outputs below are from Harsh's kubeadm 1.31 cluster; your names will differ.

```bash
kubectl get nodes -o custom-columns='NAME:.metadata.name,READY:.status.conditions[?(@.type=="Ready")].status,REASON:.status.conditions[?(@.type=="Ready")].reason'
```

*Shows the Ready status and reason for every node in one view.*

```plaintext
NAME        READY     REASON
worker-05   True      KubeletReady
worker-06   True      KubeletReady
worker-07   Unknown   NodeStatusUnknown
worker-11   Unknown   NodeStatusUnknown
worker-14   Unknown   NodeStatusUnknown
```

```bash
kubectl describe node worker-07 | sed -n '/Taints:/,/Unschedulable/p;/Conditions:/,/Addresses:/p'
```

```plaintext
Taints:             node.kubernetes.io/unreachable:NoExecute
                    node.kubernetes.io/unreachable:NoSchedule
Unschedulable:      false
Conditions:
  Type             Status    LastHeartbeatTime                 LastTransitionTime                Reason              Message
  ----             ------    -----------------                 ------------------                ------              -------
  MemoryPressure   Unknown   Fri, 27 Nov 2026 20:40:58 +0530   Fri, 27 Nov 2026 20:41:41 +0530   NodeStatusUnknown   Kubelet stopped posting node status.
  DiskPressure     Unknown   Fri, 27 Nov 2026 20:40:58 +0530   Fri, 27 Nov 2026 20:41:41 +0530   NodeStatusUnknown   Kubelet stopped posting node status.
  PIDPressure      Unknown   Fri, 27 Nov 2026 20:40:58 +0530   Fri, 27 Nov 2026 20:41:41 +0530   NodeStatusUnknown   Kubelet stopped posting node status.
  Ready            Unknown   Fri, 27 Nov 2026 20:40:58 +0530   Fri, 27 Nov 2026 20:41:41 +0530   NodeStatusUnknown   Kubelet stopped posting node status.
Addresses:
```

Every condition is Unknown and the message is *Kubelet stopped posting node status*. The last heartbeat was 20:40:58 and the transition came 43 seconds later, just past the 40 second grace period. The lease confirms it.

```bash
kubectl get lease -n kube-node-lease -o custom-columns=NAME:.metadata.name,RENEWED:.spec.renewTime
```

```plaintext
NAME        RENEWED
worker-05   2026-11-27T15:12:44.118302Z
worker-06   2026-11-27T15:12:41.904771Z
worker-07   2026-11-27T15:10:58.226017Z
```

> **Note**
> 
> Lease times are in UTC. 15:10:58 UTC is 20:40:58 IST, the same moment the heartbeats stopped. Healthy nodes show a time within the last 10 seconds or so.

---

## 4. False or Unknown: Common Causes

| What you see | Likely cause | First check |
|---|---|---|
| Ready False, "container runtime is down" | containerd stopped or crashed | systemctl status containerd |
| Ready False, "cni plugin not initialized" | CNI DaemonSet Pod not running or config missing in /etc/cni/net.d | CNI Pods on that node and their logs |
| Ready False, "PLEG is not healthy" | Runtime too slow to answer, often heavy load or too many containers | crictl ps response time, node load |
| Ready Unknown on one node | kubelet stopped, node frozen, out of memory or powered off | Console or SSH, then dmesg and memory |
| Ready Unknown on many nodes at once | Network cut between nodes and API server, or API server overloaded | Network path and control plane health |
| Unknown after about a year on kubeadm | kubelet client certificate expired | journalctl -u kubelet for x509 errors |

Pressure conditions such as MemoryPressure and DiskPressure are different. They add NoSchedule taints and make the kubelet evict Pods, but Ready usually stays True. A node that is NotReady because of memory has usually gone past pressure into a full freeze.

---

## 5. Investigating on the Node

Harsh could still SSH into worker-07 after the leaking process finally died. On an Ubuntu 22.04 worker the checks look like this.

```bash
systemctl status kubelet containerd --no-pager | grep -E 'Active|Main PID'
journalctl -u kubelet --since '20:35' --until '20:50' --no-pager | tail -1
free -h
journalctl -k --since '20:35' --no-pager | grep -i 'out of memory'
```

*Service state, kubelet logs around the incident, current memory and kernel OOM messages.*

```plaintext
     Active: active (running) since Fri 2026-11-27 18:02:11 IST; 2h 51min ago
   Main PID: 1187 (kubelet)
     Active: active (running) since Fri 2026-11-27 18:02:09 IST; 2h 51min ago
   Main PID: 1012 (containerd)
Nov 27 20:47:12 worker-07 kubelet[1187]: E1127 20:47:12.402118    1187 kubelet_node_status.go:535] "Error updating node status, will retry" err="error getting node \"worker-07\": Get \"https://10.40.0.10:6443/api/v1/nodes/worker-07?timeout=10s\": context deadline exceeded"
               total        used        free      shared  buff/cache   available
Mem:            31Gi        6.2Gi        23Gi       4.0Mi       1.9Gi        24Gi
Swap:             0B          0B          0B
Nov 27 20:47:05 worker-07 kernel: Out of memory: Killed process 48213 (python3) total-vm:31245880kB, anon-rss:30408704kB, file-rss:0kB, shmem-rss:0kB, UID:1000 pgtables:58720kB oom_score_adj:1000
```

The story is in four lines. kubelet never stopped running, but between 20:41 and 20:47 it could not even finish an API call. The kernel finally killed a `python3` process holding about 29 GiB. Its `oom_score_adj` of 1000 is what Kubernetes sets for BestEffort Pods, ones with no requests or limits. That was the `recommendation-worker` batch job a data team had deployed two weeks earlier.

If SSH itself hangs, use the cloud or hypervisor serial console. On a cloud VM you can also check the provider's status checks before rebooting, so you do not destroy the evidence in memory.

---

## 6. What Happens to the Pods

While the node is Unknown, its Pods still show *Running* in the API because nobody can confirm otherwise. After the 300 second toleration ends, the controller evicts them.

- **Deployment and ReplicaSet Pods:** get replacement Pods on healthy nodes. The old ones stay as Terminating until the node returns or is deleted.
- **StatefulSet Pods:** are not replaced while the old Pod might still be running, because two copies with the same identity could corrupt data. If the node is truly gone, delete the Node object or add the `node.kubernetes.io/out-of-service` taint so Kubernetes can clean up and move them.
- **DaemonSet Pods:** tolerate these taints and simply wait for the node.

Five minutes is long for a latency sensitive API. A Pod can ask to move sooner.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: tracking-api
spec:
  tolerations:
    - key: node.kubernetes.io/unreachable
      operator: Exists
      effect: NoExecute
      tolerationSeconds: 60
    - key: node.kubernetes.io/not-ready
      operator: Exists
      effect: NoExecute
      tolerationSeconds: 60
  containers:
    - name: api
      image: registry.example.in/tracking-api:3.8.0
```

*In real use this goes in the Deployment's Pod template. Short values move Pods faster but can cause churn during brief network blips.*

---

## 7. Harsh's Incident, Replayed Properly

![The incident chain in two rows. First row: a Pod with no limit leaks to 29 GiB, the node memory fills because nothing is reserved, and the kubelet starves so its Lease is not renewed, highlighted in yellow. Second row: the node becomes Unknown and gets taints after 40 seconds, highlighted in yellow, Pods are evicted and load moves to the other nodes, and finally it is fixed for good with limits plus reserved memory, shown in black.](../images/kubernetes-node-not-ready/1796029595935-10644362.png)

*One Pod without a memory limit could take down a whole node, and eviction spread the load to the next one.*

1. **Classify:** custom columns showed Ready Unknown, not False, so the node had gone silent.
2. **Read the timeline:** describe node and the Lease agreed the last heartbeat was 20:40:58.
3. **Check the machine:** kernel logs showed the OOM kill of a 29 GiB BestEffort process at 20:47.
4. **Find the owner:** the Pod had no requests or limits and its namespace had no LimitRange.
5. **Protect the node:** reserve memory for the kubelet and system so a greedy Pod is evicted before the node freezes.
6. **Protect the namespace:** add a LimitRange so no container runs without a memory limit again.

```yaml
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
kubeReserved:
  cpu: 200m
  memory: 1Gi
systemReserved:
  cpu: 100m
  memory: 512Mi
evictionHard:
  memory.available: "500Mi"
  nodefs.available: "10%"
  imagefs.available: "15%"
```

*Merged into /var/lib/kubelet/config.yaml on each worker, followed by a kubelet restart during a quiet window.*

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: default-memory
  namespace: recommendations
spec:
  limits:
    - type: Container
      defaultRequest:
        cpu: 250m
        memory: 512Mi
      default:
        memory: 2Gi
      max:
        memory: 8Gi
```

*Containers without values get a 2Gi memory limit by default, and nobody can ask for more than 8Gi.*

> 💡 **What changed**
> 
> Harsh stopped rebooting and started reading. The node was never broken; it was starved. With reserved memory and a hard eviction threshold, the next leak got the offending Pod evicted in seconds while the node stayed Ready. The third Friday dinner rush passed without a single NotReady node.

---

## 8. Common Myths

**✅ Pros**

- Reality: NotReady can be False or Unknown, and they need different investigations.
- Reality: Pods on an Unknown node keep running for 300 seconds before eviction by default.
- Reality: a reboot clears memory and the evidence, so the problem comes back.
- Reality: memory pressure normally keeps Ready True and adds NoSchedule taints instead.

**❌ Cons**

- Myth: NotReady always means the machine is dead.
- Myth: Pods move off a NotReady node the moment it fails.
- Myth: rebooting a NotReady node is a fix.
- Myth: MemoryPressure is the same as NotReady.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebooting before collecting logs | Kernel and kubelet evidence is lost | Check dmesg, journalctl and free first |
| Ignoring False versus Unknown | You debug the network when the runtime is down | Read the Ready reason and message first |
| Running Pods without memory limits | One leak can freeze a whole node | Use a LimitRange and set limits |
| Leaving kubeReserved and systemReserved empty | kubelet starves under load | Reserve CPU and memory for system daemons |
| Force deleting StatefulSet Pods on an unreachable node | Two copies may write the same data | Confirm the node is gone or use the out-of-service taint |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does NotReady mean? | Ready condition is False or Unknown, and who sets each one |
| How does Kubernetes know a node is down? | Leases in kube-node-lease, grace period in the node lifecycle controller |
| Why do Pods stay for five minutes? | unreachable and not-ready NoExecute taints with a default 300 second toleration |
| How do you debug a NotReady node? | describe node, lease, then kubelet, runtime, CNI, memory and dmesg on the machine |
| What about StatefulSets? | No replacement until the old Pod is confirmed gone; out-of-service taint |

#### A weak answer and a strong one

> When a node is NotReady I restart the kubelet or reboot the node, and then it becomes Ready again.

> First I check whether Ready is False or Unknown. False means the kubelet is reporting a fault like the runtime or CNI, so I read its message and logs. Unknown means heartbeats stopped, so I check the Lease and then the machine. In one incident the kernel log showed an OOM kill of a 29 GiB BestEffort Pod, so we added kubeReserved, eviction thresholds and a LimitRange instead of rebooting every Friday.

The strong answer classifies the problem first, knows where the heartbeat lives, and ends with a lasting fix rather than a restart.

---

## 11. Try This Today

Watch a node go NotReady on your laptop with kind, free and in about 15 minutes.

```bash
kind create cluster --name node-lab --config kind.yaml
kubectl get nodes -w
```

*Use a kind config with one control plane and two workers, as in the Failed Scheduling lesson.*

- **Silence the kubelet:** in a second terminal run `docker exec node-lab-worker systemctl stop kubelet`. kind nodes are containers running systemd.
- **Watch the timing:** after roughly 40 to 50 seconds, node-lab-worker turns NotReady. Run `kubectl describe node node-lab-worker` and find the Unknown conditions and the unreachable taints.
- **Check the lease:** `kubectl get lease -n kube-node-lease` and compare renew times.
- **Recover:** `docker exec node-lab-worker systemctl start kubelet` and watch it return to Ready.
- **Clean up:** `kind delete cluster --name node-lab`.

---

## 12. Key Takeaways

- NotReady means the Ready condition is False (kubelet reporting a fault) or Unknown (kubelet silent).
- Heartbeats are Leases in kube-node-lease, renewed about every 10 seconds.
- After the grace period the node gets unreachable or not-ready taints, and Pods move after 300 seconds by default.
- Collect describe node, Lease, kubelet logs and dmesg before any reboot.
- Memory limits, a LimitRange and kubeReserved with eviction thresholds stop one Pod from freezing a node.
- Next up is **Service Not Reachable**, which traces why traffic to a Service fails even when every node and Pod looks healthy.
