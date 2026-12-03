# kubelet

*Kubernetes › Kubernetes Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubelet

Kartik worked as an SRE at an edtech company in Hyderabad that ran mock tests for about 3 lakh students. The platform lived on a Kubernetes cluster of 18 worker nodes, each with a 50 GB root disk. On the morning of a big result announcement, traffic jumped 6 times, and at 9:20 AM the dashboards went red. Pods were dying on three nodes, then on five. `kubectl get pods` showed rows and rows of `Evicted`.

Nobody had deleted anything. No deployment had changed. The pods were being thrown out by a component most of the team thought of as plumbing: the kubelet. The nodes were running out of disk because months of old container images and chatty logs had piled up, and the kubelet was doing exactly what it was configured to do. It took Kartik 70 minutes to understand that. This lesson gives you that understanding in advance.

![Map of this topic. A black header node reads kubelet and points to six parts in a dashed box. What it is, the agent on every node. How a pod starts, from the API to CRI to runc. Where it lives, systemd, files and ports. Its config file, KubeletConfiguration. Eviction and pressure, Kartik's results day. Interview questions, what they really ask.](../images/kubernetes-kubelet/1796028343994-15654221.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the kubelet Is

> 💡 **In one line**
> 
> The kubelet is the agent that runs on every Kubernetes node, watches the API server for pods assigned to its node, makes the container runtime start them, keeps them healthy and reports their status and the node's health back to the control plane.

The control plane decides *what* should run and *where*. The kubelet is the part that makes it actually happen on a machine. The scheduler can bind a pod to a node, but without a working kubelet on that node, nothing starts.

Three facts surprise beginners. First, the kubelet is **not a pod**. It is a normal Linux process, usually managed by systemd, because it has to exist before any pod can run. Second, it runs on control plane nodes too, where it starts the API server and friends as static pods. Third, it only cares about its own node. A kubelet in a 500 node cluster watches only the pods whose `spec.nodeName` matches its node.

---

## 2. How a Pod Actually Starts

Here is the path from a scheduled pod to a running container.

![Pod start flow in two rows. First row, left to right: the kube-apiserver in black, with a pod bound to this node. The kubelet in yellow sees the new pod. It prepares the pod: volumes, secrets and images. Second row: a CRI call to containerd over a socket. runc creates the container. Finally the kubelet reports probes and pod status back, shown in black.](../images/kubernetes-kubelet/1796028344650-847775325.png)

*The kubelet never creates containers itself. It asks the runtime through CRI.*

- **Watch:** the kubelet keeps a watch on the API server for pods bound to its node.
- **Prepare:** it creates the pod's directories, mounts volumes, fetches Secrets and ConfigMaps, and makes sure images are present, pulling them if needed.
- **CRI:** it calls the container runtime through the Container Runtime Interface, a gRPC API. On most clusters today that runtime is containerd or CRI-O, listening on a Unix socket such as `/run/containerd/containerd.sock`.
- **Run:** the runtime uses a low level tool such as runc to create the Linux namespaces and cgroups that make a container.
- **Watch over:** the kubelet runs liveness, readiness and startup probes (HTTP, TCP, exec or gRPC), restarts containers based on `restartPolicy`, and writes pod status back to the API server.

The kubelet also sends a heartbeat for its node. Every node has a Lease object in the `kube-node-lease` namespace that the kubelet renews about every 10 seconds. If renewals stop for long enough, the node lifecycle controller marks the node NotReady and, after a while, pods are evicted from it.

---

## 3. Where the kubelet Lives on a Node

On a kubeadm node these are the places you will look most often.

| Path or port | What it is |
|---|---|
| kubelet.service | The systemd unit; kubeadm adds a drop in file named 10-kubeadm.conf with its flags |
| /var/lib/kubelet/config.yaml | The KubeletConfiguration file with most settings |
| /etc/kubernetes/kubelet.conf | Kubeconfig the kubelet uses to talk to the API server |
| /var/lib/kubelet/pki/ | The kubelet's client and serving certificates |
| /etc/kubernetes/manifests/ | Static pod manifests the kubelet runs without the API server |
| /var/log/pods/ | Container log files that kubectl logs reads through the kubelet |
| Port 10250 | The kubelet API used for logs, exec and metrics, protected by TLS and auth |
| Port 10248 on localhost | A simple health endpoint, /healthz |

When a node misbehaves, start here. The outputs below are from an Ubuntu 24.04 worker node; your times and numbers will differ.

```bash
systemctl status kubelet --no-pager | head -5
curl -s http://localhost:10248/healthz; echo
sudo journalctl -u kubelet --since "15 min ago" --no-pager | grep -iE 'evict|unused' | head -2
```

*Is the service running, is it healthy, and what has it been saying about evictions and cleanup?*

```plaintext
● kubelet.service - kubelet: The Kubernetes Node Agent
     Loaded: loaded (/usr/lib/systemd/system/kubelet.service; enabled; preset: enabled)
    Drop-In: /usr/lib/systemd/system/kubelet.service.d
             └─10-kubeadm.conf
     Active: active (running) since Mon 2026-11-30 06:02:11 IST; 3h 18min ago
ok
Nov 30 09:21:04 worker-07 kubelet[1184]: I1130 09:21:04.512210    1184 eviction_manager.go:366] "Eviction manager: attempting to reclaim" resourceName="ephemeral-storage"
Nov 30 09:21:05 worker-07 kubelet[1184]: I1130 09:21:05.003471    1184 image_gc_manager.go:391] "Attempting to delete unused images"
```

---

## 4. The KubeletConfiguration File

Most kubelet behaviour is set in one YAML file. This is close to what Kartik ended up rolling out to every node.

```yaml
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
cgroupDriver: systemd
containerRuntimeEndpoint: unix:///run/containerd/containerd.sock
maxPods: 110
imageGCHighThresholdPercent: 75
imageGCLowThresholdPercent: 60
containerLogMaxSize: 20Mi
containerLogMaxFiles: 3
evictionHard:
  memory.available: "500Mi"
  nodefs.available: "10%"
  nodefs.inodesFree: "5%"
  imagefs.available: "15%"
systemReserved:
  cpu: "500m"
  memory: "1Gi"
kubeReserved:
  cpu: "250m"
  memory: "512Mi"
rotateCertificates: true
```

*Saved as /var/lib/kubelet/config.yaml. Restart the kubelet after changing it.*

- **cgroupDriver: systemd:** must match the container runtime's cgroup driver, or pods fail to start.
- **imageGCHighThresholdPercent and imageGCLowThresholdPercent:** when image disk use passes the high mark, the kubelet deletes unused images until it is back under the low mark. The defaults are 85 and 80.
- **containerLogMaxSize and containerLogMaxFiles:** rotate container logs so one noisy app cannot fill the disk.
- **evictionHard:** the levels at which the kubelet starts evicting pods. The defaults are 100Mi of memory, 10% nodefs, 15% imagefs and 5% inodes free.
- **systemReserved and kubeReserved:** keep CPU and memory back for the OS and Kubernetes daemons so pods cannot starve them. The node's allocatable value shrinks by these amounts.

You can read the live config of any node from your laptop, without SSH, through the API server.

```bash
kubectl get --raw "/api/v1/nodes/worker-07/proxy/configz" | python3 -m json.tool | grep -A4 evictionHard
```

```plaintext
        "evictionHard": {
            "imagefs.available": "15%",
            "memory.available": "500Mi",
            "nodefs.available": "10%",
            "nodefs.inodesFree": "5%"
```

---

## 5. Pressure, Garbage Collection and Eviction

This is what bit Kartik. The kubelet constantly measures a few signals and protects the node when one of them gets too low.

![Eviction flow in two rows. First row, left to right: the kubelet measures memory, disk and PIDs. A threshold is crossed, here nodefs under 10 percent, in yellow. The node gets the DiskPressure condition and taint, so no new pods arrive. Second row: the kubelet reclaims first by deleting unused images, in yellow. If the node is still short, it evicts pods, BestEffort first, shown in black.](../images/kubernetes-kubelet/1796028345402-328857366.png)

*The kubelet cleans up first and evicts pods only when cleanup is not enough.*

When pods must go, the kubelet ranks them. Pods using more than they requested go first, then by priority, then by how much they use. In practice BestEffort pods with no requests are the first victims, and Guaranteed pods are the last. You see the result like this.

```bash
kubectl describe node worker-07 | grep -A6 Conditions
kubectl get pods -n exams --field-selector=status.phase=Failed | head -3
```

```plaintext
Conditions:
  Type             Status  Reason                       Message
  ----             ------  ------                       -------
  MemoryPressure   False   KubeletHasSufficientMemory   kubelet has sufficient memory available
  DiskPressure     True    KubeletHasDiskPressure       kubelet has disk pressure
  PIDPressure      False   KubeletHasSufficientPID      kubelet has sufficient PID available
  Ready            True    KubeletReady                 kubelet is posting ready status
NAME                           READY   STATUS    RESTARTS   AGE
result-api-7c9d8f6b5d-2xkqp    0/1     Evicted   0          47m
result-api-7c9d8f6b5d-8mzrt    0/1     Evicted   0          47m
```

The time columns are trimmed here for width. The node stays Ready, but the `DiskPressure` condition adds a `node.kubernetes.io/disk-pressure` taint, so the scheduler stops sending new pods there.

---

## 6. Static Pods: Pods Without the API Server

The kubelet watches `/etc/kubernetes/manifests/` and runs any pod manifest it finds there, even if the API server is down. That is how kubeadm runs etcd, kube-apiserver, kube-controller-manager and kube-scheduler on control plane nodes. The kubelet also creates a read only *mirror pod* in the API so you can see it with kubectl, named with the node name as a suffix.

```bash
kubectl get pods -n kube-system -o wide | grep control-plane-1
```

```plaintext
etcd-control-plane-1                      1/1     Running   2          92d   10.0.1.15   control-plane-1
kube-apiserver-control-plane-1            1/1     Running   2          92d   10.0.1.15   control-plane-1
kube-controller-manager-control-plane-1   1/1     Running   3          92d   10.0.1.15   control-plane-1
kube-scheduler-control-plane-1            1/1     Running   3          92d   10.0.1.15   control-plane-1
```

> **Note**
> 
> Deleting a mirror pod with kubectl does nothing useful; the kubelet recreates it. To change or remove a static pod, edit or move its file in the manifests folder on that node.

---

## 7. Kartik's Results Day, Fixed Properly

1. **Stop the bleeding:** on the five affected nodes, `sudo crictl rmi --prune` removed unused images and freed about 19 GB per node.
2. **Find the real cause:** `sudo du -sh /var/lib/containerd /var/log/pods` showed 31 GB of images and 8 GB of container logs on a 50 GB disk.
3. **Rotate logs:** set `containerLogMaxSize: 20Mi` and `containerLogMaxFiles: 3`.
4. **Clean images earlier:** lowered the image GC marks to 75 and 60 percent.
5. **Protect the node:** added `systemReserved` and `kubeReserved` so the OS and kubelet always keep headroom.
6. **Fix the workloads:** gave the result API real CPU and memory requests so it was no longer BestEffort and the first to be evicted.
7. **Size the disks:** moved new nodes to 100 GB root volumes, a small cost next to an outage on results day.

```bash
kubectl get pods -A --no-headers | awk '$4=="Evicted"' | wc -l
```

*Count evicted pods across the cluster. Kartik ran this every hour for the next two days.*

```plaintext
0
```

> 💡 **What changed**
> 
> The kubelet was never broken. It protected the nodes exactly as configured, with default thresholds that did not suit 50 GB disks and noisy logs. Once Kartik tuned its config and gave the pods proper requests, the same kubelet kept the cluster stable through the next results day with 8 times normal traffic.

---

## 8. kubelet vs Its Neighbours

| Component | Runs as | Main job | If it stops |
|---|---|---|---|
| kubelet | systemd service on every node | Start pods, run probes, report node and pod status | Node turns NotReady and its pods are rescheduled after a timeout |
| Container runtime (containerd, CRI-O) | systemd service on every node | Pull images and run containers for the kubelet | No new containers can start on that node |
| kube-proxy | Usually a DaemonSet pod | Program Service routing rules on the node | Service traffic on that node breaks or goes stale |
| kube-scheduler | Static pod on control plane nodes | Pick a node for each new pod | New pods stay Pending; running pods are fine |

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the kubelet is a systemd service, because it must run before any pod can.
- Reality: the kubelet evicts pods to protect the node; the root cause is usually disk, memory or missing requests.
- Reality: the kubelet runs on control plane nodes too and starts the control plane as static pods.
- Reality: the kubelet only watches pods bound to its own node.

**❌ Cons**

- Myth: the kubelet runs as a pod in kube-system like everything else.
- Myth: evicted pods mean Kubernetes is unstable and randomly kills apps.
- Myth: control plane nodes do not need a kubelet.
- Myth: every kubelet keeps a copy of every pod in the cluster.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| cgroupDriver differs from containerd's | Pods fail to start or the kubelet crash loops | Use systemd for both on systemd based distros |
| Leaving swap on without configuring it | On many setups the kubelet refuses to start | Turn swap off, or configure the kubelet's swap support deliberately |
| No log rotation limits | One chatty app fills the disk and triggers evictions | Set containerLogMaxSize and containerLogMaxFiles |
| Pods with no requests | They are BestEffort and get evicted first | Set CPU and memory requests on every workload |
| Editing config.yaml and walking away | Nothing changes until the kubelet restarts | sudo systemctl restart kubelet and check configz |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the kubelet do? | Watches pods for its node, uses CRI to run them, probes, restarts, reports status and heartbeats |
| Why is the kubelet not a pod? | It must exist first to start pods, so systemd manages it |
| What are static pods? | Manifests in /etc/kubernetes/manifests run by the kubelet directly, with mirror pods in the API |
| Why were pods Evicted? | Node pressure crossed evictionHard; kubelet reclaimed images, then evicted by QoS and usage |
| A node is NotReady. Where do you look? | systemctl status kubelet, journalctl -u kubelet, runtime health, certificates, disk |

#### A weak answer and a strong one

> The kubelet is the node agent that runs pods.

> The kubelet is a systemd managed agent on every node. It watches the API server for pods bound to its node, prepares volumes and secrets, and asks containerd through CRI to run the containers. It runs probes, restarts failed containers, renews the node Lease for heartbeats, and evicts pods when memory or disk crosses its eviction thresholds. I once fixed a wave of evictions by adding log rotation and image GC settings in KubeletConfiguration and giving the pods real requests.

The strong answer covers the whole loop, from watch to CRI to status, and ends with a real tuning story the interviewer can explore.

---

## 11. Try This Today

A kind cluster runs a real kubelet inside a Docker container, so you can explore it for free on a laptop.

- **Create a cluster:** `kind create cluster --name kubelet-lab`.
- **Get onto the node:** `docker exec -it kubelet-lab-control-plane bash`.
- **Look around:** run `systemctl status kubelet`, `cat /var/lib/kubelet/config.yaml`, `ls /etc/kubernetes/manifests` and `crictl ps`.
- **Make a static pod:** write the manifest below into `/etc/kubernetes/manifests/node-hello.yaml`, then from your laptop run `kubectl get pods` and find `node-hello-kubelet-lab-control-plane`. Delete the file and watch it disappear.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: node-hello
  namespace: default
spec:
  containers:
    - name: hello
      image: nginx:1.27
      ports:
        - containerPort: 80
```

---

## 12. Key Takeaways

- The kubelet is the node agent: it watches pods for its node and makes the runtime run them through CRI.
- It runs as a systemd service, not a pod, and it runs on control plane nodes too.
- Most settings live in KubeletConfiguration at /var/lib/kubelet/config.yaml.
- It garbage collects images and evicts pods when memory or disk crosses its thresholds, BestEffort pods first.
- Static pods in /etc/kubernetes/manifests are how kubeadm runs the control plane.
- Next up is **kube-proxy**, which explains how every node turns a Service IP into traffic that reaches the right pods.
