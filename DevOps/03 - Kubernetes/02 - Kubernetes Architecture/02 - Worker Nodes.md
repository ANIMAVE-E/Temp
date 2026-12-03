# Worker Nodes

*Kubernetes › Kubernetes Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-worker-nodes

Aadhya ran the platform team at a fashion e-commerce company in Hyderabad. Their big Diwali sale opened at 8 PM, and the shop ran on 12 worker nodes on Amazon EKS, each with 4 vCPUs and 16 GiB of memory. The checkout pods had no memory requests set, so the scheduler kept packing them onto whichever nodes looked free. At 8:07 PM three nodes ran so low on memory that the operating system itself started to struggle.

The kubelet on those nodes could not post its heartbeat in time, and the control plane marked all three as NotReady. Five minutes later their pods were evicted and recreated on the other nine nodes, which were already full, and two more nodes tipped over. Checkout failed for about 18 minutes at peak traffic, and the business team later estimated around 22 lakh rupees in lost orders. Nothing was wrong with the code. The worker nodes had simply never been protected.

![Map of this topic. A black header node named Worker Nodes points to six parts arranged in two rows. What runs on a node: three agents per node, highlighted in yellow. Reserving resources: allocatable and eviction, highlighted in yellow. How a pod starts: from API to container. Cordon and drain: safe maintenance. Heartbeats: Ready, NotReady, eviction. Interview questions: what they really ask, shown in grey.](../images/kubernetes-worker-nodes/1796028357184-513052344.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Worker Node Is

> 💡 **In one line**
> 
> A worker node is a Linux (or Windows) machine, virtual or physical, that runs your application Pods using three pieces of software: the kubelet, a container runtime and kube-proxy, while taking all its instructions from the control plane.

The control plane decides. Worker nodes do. A node has no idea which Deployments exist or how many replicas you want. It only knows which Pods have been assigned to it, and its job is to keep exactly those Pods running and to report honestly on how it is doing.

A cluster usually has a few control plane nodes and many workers, from three in a small team to thousands in a large company. On EKS, AKS and GKE you see only the workers, grouped into node groups or node pools, because the provider hides the control plane.

---

## 2. What Runs on Every Worker Node

Each piece has its own topic later in this module. Here is how they fit together.

| Component | What it does | Where you see it |
|---|---|---|
| kubelet | Agent that watches the API server for Pods assigned to this node, starts them, runs probes and reports status | systemd service, port 10250 |
| Container runtime | Pulls images and runs containers. containerd and CRI-O are the common choices; Docker Engine support through dockershim was removed in v1.24 | systemd service, talked to through the CRI socket |
| kube-proxy | Programs iptables, IPVS or nftables rules so Service IPs reach the right Pods | DaemonSet pod in kube-system |
| CNI plugin | Gives every Pod an IP and connects it to the cluster network (Calico, Cilium, AWS VPC CNI) | DaemonSet pod plus binaries in /opt/cni/bin |
| Node level agents | Log shippers, monitoring exporters, security scanners | Usually DaemonSets |

> **Note**
> 
> Some CNI plugins such as Cilium can replace kube-proxy completely. If you do not see kube-proxy pods, check whether the CNI is doing that job.

---

## 3. How a Pod Starts on a Node

The moment the scheduler writes a node name into a Pod, the work moves to that node.

![Pod start flow in two rows. Top row from left to right: the scheduler writes nodeName worker-3. The kubelet on worker-3, highlighted in yellow, sees the new Pod. containerd, called through the CRI, pulls the image. Bottom row from left to right: the CNI plugin gives the Pod an IP. The containers start and probes begin. Finally the kubelet reports Pod Running to the API server, shown in black.](../images/kubernetes-worker-nodes/1796028357991-978587965.png)

*Everything after scheduling happens on the node itself, driven by the kubelet.*

If a Pod is stuck, this chain tells you where to look. `ContainerCreating` for a long time usually means an image pull or CNI problem. `ImagePullBackOff` is the runtime failing to fetch the image. `CrashLoopBackOff` means the container started and keeps exiting. All of these are node side problems, not scheduler problems.

---

## 4. Inspecting a Node

The outputs below are from an EKS cluster running Kubernetes v1.34 on Amazon Linux 2023 nodes; your names and numbers will differ.

#### List nodes with details

```bash
kubectl get nodes -o wide
```

*`-o wide` adds IPs, OS image, kernel and container runtime.*

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION               INTERNAL-IP    EXTERNAL-IP   OS-IMAGE                       KERNEL-VERSION                    CONTAINER-RUNTIME
ip-10-0-12-41.ap-south-1.compute.internal    Ready    <none>   9d    v1.34.1-eks-113cf36   10.0.12.41     <none>        Amazon Linux 2023.9.20251117   6.12.53-75.123.amzn2023.x86_64    containerd://2.1.4
ip-10-0-27-118.ap-south-1.compute.internal   Ready    <none>   9d    v1.34.1-eks-113cf36   10.0.27.118    <none>        Amazon Linux 2023.9.20251117   6.12.53-75.123.amzn2023.x86_64    containerd://2.1.4
```

#### Read the node conditions

```bash
kubectl get node ip-10-0-12-41.ap-south-1.compute.internal \
  -o jsonpath='{range .status.conditions[*]}{.type}{"\t"}{.status}{"\t"}{.reason}{"\n"}{end}'
```

*Four pressure conditions and Ready. During Aadhya's incident MemoryPressure was True and Ready was Unknown.*

```plaintext
MemoryPressure	False	KubeletHasSufficientMemory
DiskPressure	False	KubeletHasNoDiskPressure
PIDPressure	False	KubeletHasSufficientPID
Ready	True	KubeletReady
```

#### Capacity versus allocatable

```bash
kubectl describe node ip-10-0-12-41.ap-south-1.compute.internal | grep -A 6 -E '^(Capacity|Allocatable)'
```

```plaintext
Capacity:
  cpu:                4
  ephemeral-storage:  101430960Ki
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  memory:             15928336Ki
  pods:               58
Allocatable:
  cpu:                3920m
  ephemeral-storage:  93478772736
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  memory:             14911504Ki
  pods:               58
```

**Capacity** is the hardware. **Allocatable** is what the scheduler may hand to Pods after reservations for the operating system, the kubelet and the eviction threshold. The scheduler only compares Pod requests against allocatable. On EKS the pods limit of 58 comes from how many IPs the AWS VPC CNI can attach to that instance type.

#### On the node itself

```bash
systemctl status kubelet --no-pager | head -3
sudo crictl ps --name checkout
sudo journalctl -u kubelet --since '30 min ago' | grep -i evict | head -2
```

*`crictl` talks to the container runtime directly, so it works even when the API server is unreachable.*

```plaintext
● kubelet.service - Kubernetes Kubelet
     Loaded: loaded (/etc/systemd/system/kubelet.service; enabled; preset: disabled)
     Active: active (running) since Fri 2026-11-20 09:14:02 UTC; 1 week 3 days ago
CONTAINER           IMAGE               CREATED             STATE               NAME                ATTEMPT             POD ID              POD
3f9a1c2b7d4e1       6c1e2f0a8b9d3       2 hours ago         Running             checkout            0                   8b2d4e6f1a3c5       checkout-7d9f8c6b5-x2kqp
Nov 29 20:07:41 ip-10-0-12-41 kubelet[1187]: I1129 20:07:41.112233    1187 eviction_manager.go:369] "Eviction manager: attempting to reclaim" resourceName="memory"
Nov 29 20:07:41 ip-10-0-12-41 kubelet[1187]: I1129 20:07:41.118904    1187 eviction_manager.go:380] "Eviction manager: must evict pod(s) to reclaim" resourceName="memory"
```

---

## 5. Heartbeats and What NotReady Really Means

A node proves it is alive through a small **Lease** object in the `kube-node-lease` namespace. The kubelet renews it about every 10 seconds. The node lifecycle controller in the control plane watches those leases.

![Node health decision from top to bottom. The kubelet heartbeat renews the node Lease every 10 seconds. A yellow decision asks whether the Lease has not been renewed for about 40 to 50 seconds. If no, the node stays Ready and pods keep running. If yes, the node is marked Unknown and shown as NotReady. Then a taint is added: unreachable with effect NoExecute. Finally, shown in black, after the 300 second toleration the pods are recreated elsewhere.](../images/kubernetes-worker-nodes/1796028358860-976189792.png)

*A busy or broken node first goes NotReady, and only minutes later do its pods move.*

- **Grace period:** the controller waits for the node monitor grace period, about 40 to 50 seconds by default depending on the version, before marking the node Unknown.
- **Taint:** it then adds `node.kubernetes.io/unreachable:NoExecute` or `node.kubernetes.io/not-ready:NoExecute`.
- **Toleration:** Pods get a default toleration for those taints of 300 seconds, so they are evicted and recreated on other nodes after about five minutes.

This is exactly the five minute gap in Aadhya's story. It protects you from a short network blip moving every Pod, but it also means a really dead node keeps its Pods for five minutes unless you lower `tolerationSeconds` for critical workloads.

---

## 6. Reserving Resources So a Node Protects Itself

Aadhya's nodes failed because Pods could use memory the operating system and kubelet needed. The fix is to reserve resources in the kubelet configuration and to set eviction thresholds, so the kubelet removes low priority Pods before the node itself starts failing.

```yaml
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
systemReserved:
  cpu: "250m"
  memory: "512Mi"
kubeReserved:
  cpu: "250m"
  memory: "1Gi"
evictionHard:
  memory.available: "500Mi"
  nodefs.available: "10%"
  nodefs.inodesFree: "5%"
  imagefs.available: "15%"
enforceNodeAllocatable:
  - pods
```

*On a kubeadm node this lives in /var/lib/kubelet/config.yaml. On managed node groups you pass it through the node bootstrap configuration.*

- **systemReserved:** kept for the OS, sshd, journald and other system daemons.
- **kubeReserved:** kept for the kubelet and the container runtime.
- **evictionHard:** when free memory drops below 500Mi, the kubelet evicts Pods, starting with those using the most beyond their requests.
- **All four eviction signals:** on many versions, setting evictionHard means signals you leave out lose their defaults, so list every one you care about.

Reservations only work if Pods declare what they need. Aadhya's team also added memory requests and limits to every checkout container, so the scheduler stopped packing nodes beyond what they could carry.

```yaml
resources:
  requests:
    cpu: "500m"
    memory: "768Mi"
  limits:
    memory: "1Gi"
```

*Part of the checkout container spec. Memory limit set, CPU limit left out so the container can use spare CPU.*

> 💡 **What changed**
> 
> The nodes were the same size. Now the OS and kubelet had guaranteed room, the kubelet evicted a few low priority Pods early instead of the whole node freezing, and the scheduler saw real requests. At the next sale, peak memory reached 88% on the busiest node and every node stayed Ready.

---

## 7. Cordon and Drain for Safe Maintenance

Nodes need kernel patches, AMI updates and Kubernetes upgrades. The safe way to take a node out is cordon, drain, work, uncordon.

1. **Cordon** the node so the scheduler places nothing new on it.
2. **Drain** it so existing Pods are evicted through the Eviction API, which respects PodDisruptionBudgets.
3. **Do the maintenance:** patch, reboot or replace the node.
4. **Uncordon** it, or let the new node join, and check it is Ready.

```bash
NODE=ip-10-0-12-41.ap-south-1.compute.internal
kubectl cordon "$NODE"
kubectl drain "$NODE" --ignore-daemonsets --delete-emptydir-data --timeout=10m
kubectl uncordon "$NODE"
```

*`--ignore-daemonsets` is needed because DaemonSet Pods would come straight back. `--delete-emptydir-data` accepts that emptyDir scratch data is lost.*

```plaintext
node/ip-10-0-12-41.ap-south-1.compute.internal cordoned
Warning: ignoring DaemonSet-managed Pods: kube-system/kube-proxy-7xk9p, kube-system/aws-node-q2w8d
evicting pod shop/checkout-7d9f8c6b5-x2kqp
evicting pod shop/cart-5b8c7d9f4-m4n7r
pod/checkout-7d9f8c6b5-x2kqp evicted
pod/cart-5b8c7d9f4-m4n7r evicted
node/ip-10-0-12-41.ap-south-1.compute.internal drained
node/ip-10-0-12-41.ap-south-1.compute.internal uncordoned
```

---

## 8. Common Myths

**✅ Pros**

- Reality: Pods can use only allocatable resources, which is less than the machine's capacity.
- Reality: a NotReady node keeps its Pods for about five minutes by default before they move.
- Reality: containerd and CRI-O run the same OCI images that Docker builds.
- Reality: worker nodes are cattle; replace a broken node rather than nursing it.

**❌ Cons**

- Myth: a 16 GiB node gives Pods all 16 GiB.
- Myth: when a node goes NotReady, its Pods move instantly.
- Myth: Kubernetes stopped supporting Docker images after v1.24.
- Myth: every broken worker node must be debugged and repaired by hand.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No requests on Pods | The scheduler overpacks nodes and they run out of memory | Set CPU and memory requests on every container |
| No system or kube reservations | The OS and kubelet starve and the node goes NotReady | Set systemReserved, kubeReserved and evictionHard |
| Setting only one evictionHard value | Other signals can lose their defaults | List every eviction signal you rely on |
| Rebooting a node without draining | Pods die abruptly and PodDisruptionBudgets are ignored | Cordon, drain, then reboot |
| Debugging only with kubectl | Useless when the node cannot reach the API server | SSH in and use crictl and journalctl -u kubelet |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What runs on a worker node? | kubelet, container runtime through CRI, kube-proxy, CNI plugin, DaemonSet agents |
| Capacity vs allocatable? | Allocatable is capacity minus system and kube reservations and eviction threshold; the scheduler uses allocatable |
| What happens when a node goes NotReady? | Lease not renewed, Unknown status, NoExecute taint, Pods moved after the 300 second toleration |
| How do you patch a node safely? | Cordon, drain with PodDisruptionBudgets respected, patch, uncordon |
| Pod stuck in ContainerCreating, where do you look? | kubectl describe pod events, then crictl and kubelet logs on the node, image pull and CNI |

#### A weak answer and a strong one

> A worker node is a server where pods run. If it fails, Kubernetes moves the pods.

> A worker node runs the kubelet, a CRI runtime such as containerd and kube-proxy. The kubelet renews a Lease every 10 seconds; if it stops, the node goes Unknown, gets a NoExecute taint, and Pods are evicted after the default 300 second toleration. We once lost three nodes during a sale because Pods had no requests and nodes had no reservations, so now every node has systemReserved, kubeReserved and evictionHard set.

The strong answer names the moving parts, gives the real timing and ends with a fix the candidate shipped.

---

## 11. Try This Today

Use kind on your laptop for free. You need Docker and about 4 GB of free memory.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
```

*Save as nodes-lab.yaml. Each kind node is a Docker container running a real kubelet and containerd.*

```bash
kind create cluster --name nodes-lab --config nodes-lab.yaml
kubectl create deployment web --image=nginx --replicas=4
kubectl get pods -o wide
docker exec nodes-lab-worker crictl ps
kubectl drain nodes-lab-worker --ignore-daemonsets
kubectl get pods -o wide
kubectl uncordon nodes-lab-worker
```

- **Notice:** after the drain, every web Pod runs on nodes-lab-worker2.
- **Then try:** `docker stop nodes-lab-worker2` and run `kubectl get nodes -w` to watch it turn NotReady after about 40 to 50 seconds.
- **Clean up:** `kind delete cluster --name nodes-lab`.

---

## 12. Key Takeaways

- Worker nodes run Pods using the kubelet, a CRI container runtime, kube-proxy and a CNI plugin.
- The scheduler uses allocatable, not capacity, so reservations and requests decide how full a node gets.
- A missed Lease makes a node NotReady, and its Pods move after about five minutes by default.
- systemReserved, kubeReserved and evictionHard keep a busy node alive instead of letting it freeze.
- Cordon, drain, patch and uncordon is the safe maintenance routine.
- Next up is **API Server**, which follows every request through authentication, authorization and admission into etcd.
