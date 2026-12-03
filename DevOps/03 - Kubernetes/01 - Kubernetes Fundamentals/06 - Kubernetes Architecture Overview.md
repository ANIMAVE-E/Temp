# Kubernetes Architecture Overview

*Kubernetes › Kubernetes Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubernetes-architecture-overview

Kartik ran the Kubernetes platform at a logistics company in Gurugram that tracked about 60,000 parcels a day. The cluster was self managed with kubeadm: one control plane VM and 12 worker VMs on a private cloud, running about 140 pods. It had worked for 14 months, so nobody thought much about the shape of it.

One Thursday at 11:05 PM a cost clean up script deleted a VM tagged as unused. It was the control plane. The strange part was that the tracking app kept working. Drivers still scanned parcels and customers still saw updates. But `kubectl` returned *connection refused*, the 11:30 PM deployment failed, and at 1:40 AM a worker rebooted and its 11 pods simply never came back. Kartik restored etcd from a snapshot that was 9 days old, and the team spent 3 hours and 20 minutes rebuilding the control plane and re applying 9 days of lost changes.

Kartik understood the pieces only after losing one of them. This topic gives you that understanding without the outage.

![Map of this topic. At the top is Kubernetes Architecture Overview. Below it are six parts: control plane, the brain of the cluster. Worker nodes, where pods actually run. On a real cluster, kubectl and static pods. How parts talk, everything via the API server. What fails when, control plane versus node. And interview questions, what they really ask.](../images/kubernetes-kubernetes-architecture-overview/1796028538428-838135899.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Big Picture

> 💡 **In one line**
> 
> A Kubernetes cluster is a control plane that stores the desired state and makes decisions, plus a set of worker nodes that run the actual containers, with every component talking through one central API server.

Think of the cluster as two halves. The **control plane** is the brain: it accepts your YAML, saves it, decides where pods go and keeps reconciling. The **worker nodes** are the muscle: each one runs an agent that starts containers and reports back. Your application pods run on worker nodes. In managed services like Amazon EKS, Azure Kubernetes Service and Google Kubernetes Engine, the cloud provider runs the control plane for you and you only see the nodes.

![Cluster architecture from top to bottom. kubectl, CI and users, shown in black, talk only to the API. They connect to the kube-apiserver, the front door on port 6443, highlighted in yellow. On its left is kube-scheduler, which picks nodes for pods, and on its right kube-controller-manager, which runs the control loops; both have two way arrows with the API server. Below, the API server writes to etcd, which stores all cluster state. Two arrows labelled watch go from the API server to kube-proxy and to the kubelet, both on every worker node. The kubelet points to containerd, shown in black, which runs the containers.](../images/kubernetes-kubernetes-architecture-overview/1796028539149-427274082.png)

*Every component connects to the API server, and it is the only one that talks to etcd.*

---

## 2. The Control Plane Components

| Component | Its job | Default port |
|---|---|---|
| kube-apiserver | The front door. Authenticates, authorises and validates every request, then reads or writes etcd | 6443 |
| etcd | A consistent key value store holding every object: pods, Deployments, Secrets, nodes | 2379 clients, 2380 peers |
| kube-scheduler | Watches for pods with no node and picks the best node using requests, affinity and taints | 10259 |
| kube-controller-manager | Runs built in controllers: Deployment, ReplicaSet, Node, Job, EndpointSlice and more | 10257 |
| cloud-controller-manager | Talks to the cloud: creates load balancers, labels nodes with zones, removes deleted VMs | 10258 |

- **kube-apiserver:** is stateless, so you can run several copies behind a load balancer. Every other component, and every human, goes through it.
- **etcd:** is the only stateful part. Lose etcd without a backup and you lose the cluster's memory of what should exist. It uses the Raft protocol, so 3 members survive 1 failure and 5 members survive 2.
- **kube-scheduler:** only decides. It writes the chosen node name into the pod and never starts anything itself.
- **kube-controller-manager:** is one binary running many loops, each reconciling one kind of object, exactly the desired state idea from Container Orchestration.

---

## 3. The Worker Node Components

- **kubelet:** the agent on every node. It watches the API server for pods assigned to its node, asks the container runtime to start them, runs probes, and reports node and pod status. It listens on port 10250 so the API server can fetch logs and run `kubectl exec`.
- **Container runtime:** usually containerd or CRI-O, reached through the Container Runtime Interface (CRI). Since Kubernetes 1.24 there is no built in Docker Engine support, but images built with Docker run fine because they follow the OCI image format.
- **kube-proxy:** turns Services into routing rules on each node, using iptables or IPVS, and in newer versions nftables. Some CNI plugins such as Cilium can replace kube-proxy entirely.

Two add ons are needed for a cluster to be useful, even though they are not core binaries: a **CNI plugin** (Calico, Cilium, Flannel, or the Amazon VPC CNI on EKS) that gives every pod an IP and connects pods across nodes, and **CoreDNS**, which answers Service name lookups.

---

## 4. Seeing the Architecture on a Real Cluster

You can see every piece from the command line. The outputs below are from a kind cluster with one control plane node and two workers; your versions and names will differ.

```bash
kubectl get nodes -o wide
```

```plaintext
NAME                STATUS   ROLES           AGE   VERSION   INTERNAL-IP   EXTERNAL-IP   OS-IMAGE                         KERNEL-VERSION     CONTAINER-RUNTIME
lab-control-plane   Ready    control-plane   9m    v1.34.0   172.18.0.4    <none>        Debian GNU/Linux 12 (bookworm)   6.10.14-linuxkit   containerd://2.1.3
lab-worker          Ready    <none>          9m    v1.34.0   172.18.0.2    <none>        Debian GNU/Linux 12 (bookworm)   6.10.14-linuxkit   containerd://2.1.3
lab-worker2         Ready    <none>          9m    v1.34.0   172.18.0.3    <none>        Debian GNU/Linux 12 (bookworm)   6.10.14-linuxkit   containerd://2.1.3
```

```bash
kubectl get pods -n kube-system
```

```plaintext
NAME                                        READY   STATUS    RESTARTS   AGE
coredns-674b8bbfcf-6qx2m                    1/1     Running   0          9m
coredns-674b8bbfcf-v8lzt                    1/1     Running   0          9m
etcd-lab-control-plane                      1/1     Running   0          9m
kindnet-2xq9b                               1/1     Running   0          9m
kindnet-7kz4w                               1/1     Running   0          9m
kindnet-pmh5r                               1/1     Running   0          9m
kube-apiserver-lab-control-plane            1/1     Running   0          9m
kube-controller-manager-lab-control-plane   1/1     Running   0          9m
kube-proxy-4bvnx                            1/1     Running   0          9m
kube-proxy-g9tzc                            1/1     Running   0          9m
kube-proxy-sl2wd                            1/1     Running   0          9m
kube-scheduler-lab-control-plane            1/1     Running   0          9m
```

Read it like a map. The four control plane components appear once, with the node name in their pod name. `kube-proxy` and the CNI agent `kindnet` appear three times, once per node, because they run as DaemonSets. The kubelet is missing from the list, because it is not a pod. It runs as a normal systemd service on each node.

```bash
docker exec lab-control-plane ls /etc/kubernetes/manifests
docker exec lab-control-plane systemctl is-active kubelet
```

*On kubeadm and kind clusters the control plane runs as static pods that the kubelet starts from files in this folder.*

```plaintext
etcd.yaml
kube-apiserver.yaml
kube-controller-manager.yaml
kube-scheduler.yaml
active
```

---

## 5. How the Components Talk

Kubernetes uses a hub and spoke design. No component calls another directly to say "start this pod". Each one **watches** the API server for the objects it cares about and writes its results back. Here is a short taste of what happens after `kubectl apply`; the next topic walks every step in detail.

![A short flow in two rows. First row: kubectl apply sends the Deployment. The API server checks and validates it, highlighted in yellow. etcd saves the object. Second row: the scheduler, which is watching, binds the new pod to a node. The kubelet on that node, also watching, sees a pod for it, highlighted in yellow. containerd starts the container, shown in black.](../images/kubernetes-kubernetes-architecture-overview/1796028539836-345773802.png)

*Each component reacts to changes it sees through the API server. Nobody gives direct orders.*

This design is why the parts can fail independently. If the scheduler is down for five minutes, pods just wait as *Pending*; when it comes back, it sees them and catches up.

---

## 6. What Fails When a Part Is Down

This table explains Kartik's strange night, where the app kept running while the cluster was "down".

| Part down | What keeps working | What stops |
|---|---|---|
| All API servers | Running pods keep serving; kube-proxy rules stay in place | kubectl, deploys, scaling, any self healing |
| etcd loses quorum | Running pods keep serving | Every write; without a backup, the state itself |
| kube-scheduler | Existing pods | New pods stay Pending |
| kube-controller-manager | Existing pods | Dead pods are not replaced, Deployments do not roll out |
| One worker node | Pods on other nodes | Its pods, until they are evicted and recreated elsewhere |
| kubelet on one node | Its containers keep running for a while | Node goes NotReady, no restarts or probes there |

> 💡 **Control plane down is not app down, at first**
> 
> Pods are just processes on worker nodes, and they do not need the control plane to keep running. What you lose is the ability to change or repair anything. That is why a dead control plane feels fine for an hour and then hurts badly, exactly like the worker reboot that left Kartik's 11 pods missing.

---

## 7. Kartik's Cluster, Rebuilt Properly

After the post mortem, Kartik made four changes.

1. **Three control plane nodes** in different racks behind an internal load balancer, so losing one changes nothing.
2. **Stacked etcd with 3 members**, one on each control plane node, so etcd keeps quorum with one node gone.
3. **Hourly etcd snapshots** copied to object storage, with a restore tested every month.
4. **Protection tags** on control plane VMs so clean up scripts skip them.

```bash
sudo kubeadm init --control-plane-endpoint "k8s-api.internal:6443" --upload-certs --pod-network-cidr=192.168.0.0/16
```

*The first control plane node. `--control-plane-endpoint` points at the load balancer so more control plane nodes can join later with kubeadm join --control-plane.*

```bash
#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="/var/backups/etcd"
SNAP="${BACKUP_DIR}/etcd-$(date +%F-%H%M).db"

mkdir -p "${BACKUP_DIR}"

etcdctl snapshot save "${SNAP}" \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key

aws s3 cp "${SNAP}" "s3://shipfast-etcd-backups/$(hostname)/"
find "${BACKUP_DIR}" -name 'etcd-*.db' -mtime +3 -delete
```

*etcd-backup.sh: run hourly from a systemd timer on a control plane node. Restores use etcdutl snapshot restore.*

On etcd 3.5 the last line printed is `Snapshot saved at /var/backups/etcd/etcd-2026-11-30-0200.db`, after a few JSON log lines.

Kartik also compared staying self managed with moving to a managed service.

|  | Self managed (kubeadm) | Managed (EKS, AKS, GKE) |
|---|---|---|
| Who runs the control plane | You | The cloud provider |
| etcd backups and upgrades | Your job | Handled by the provider |
| Control plane cost | Your VMs | A per cluster fee on EKS and GKE; AKS has a free tier |
| Access to control plane flags | Full | Limited |
| Typical fit | On premises, strict data rules, learning | Most cloud teams |

Five months later a control plane VM's disk failed during the festive rush. Nobody outside the platform team noticed. The load balancer sent API traffic to the other two, etcd kept quorum, and Kartik replaced the node the next afternoon in 25 minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: running pods keep serving when the control plane is down; you lose changes and repairs.
- Reality: only the API server talks to etcd; everything else goes through the API.
- Reality: containerd or CRI-O runs containers, and Docker built images still work.
- Reality: the scheduler only picks a node; the kubelet actually starts the pod.

**❌ Cons**

- Myth: if the control plane dies, every app goes down instantly.
- Myth: the scheduler and kubelet read and write etcd directly.
- Myth: Kubernetes needs Docker Engine installed on every node.
- Myth: the scheduler starts containers on the chosen node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| A single control plane node in production | One VM failure freezes the whole cluster | Run 3 control plane nodes or use a managed service |
| Running 2 or 4 etcd members | No extra fault tolerance over 1 or 3 | Use an odd number: 3 or 5 |
| No etcd backups, or never testing restore | A lost control plane means rebuilding from memory | Snapshot regularly and test the restore |
| Exposing port 6443 to the whole internet | Attackers probe the API server all day | Restrict access with private endpoints or IP allow lists |
| Scheduling apps on control plane nodes | A noisy app can starve the API server | Keep the default control plane taint |

---

## 10. Interview Questions on This Topic

This is one of the most asked Kubernetes questions at every level, from fresher to senior.

| Question | What a strong answer includes |
|---|---|
| Explain Kubernetes architecture | Control plane parts, node parts, and that all traffic goes through the API server |
| What does etcd store and why is it critical? | All cluster state, Raft quorum, odd member counts, backups |
| What runs on a worker node? | kubelet, kube-proxy, container runtime, CNI agent |
| What happens if the API server goes down? | Running pods continue; no changes, scaling or healing |
| Why is the kubelet not in kube-system pods? | It runs as a systemd service and starts static pods itself |

#### A weak answer and a strong one

> Kubernetes has a master node and worker nodes. The master controls the workers and the workers run containers.

> The control plane has the API server as the single front door, etcd as the state store behind it, the scheduler that assigns pods to nodes and the controller manager running reconciliation loops, plus a cloud controller on managed clusters. Each node runs the kubelet, kube-proxy and a CRI runtime like containerd. Every component watches the API server, so parts fail independently. When we lost our only control plane, apps kept running but nothing could heal, so we moved to three control plane nodes with hourly etcd snapshots.

The strong answer names every component with its job, explains the watch based design and shows a real lesson learned. It also avoids the old word master, which current Kubernetes docs replace with control plane.

---

## 11. Try This Today

Explore every component on your laptop with kind, free, in about 20 minutes.

1. Install Docker, `kubectl` and `kind`.
2. Create a config file with one `control-plane` node and two `worker` nodes, then run `kind create cluster --name lab --config kind-lab.yaml`.
3. Run `kubectl get nodes -o wide` and `kubectl get pods -n kube-system -o wide`, and note which pods run on which node.
4. Look at the static pod files with `docker exec lab-control-plane ls /etc/kubernetes/manifests`.
5. Break the scheduler: `docker exec lab-control-plane mv /etc/kubernetes/manifests/kube-scheduler.yaml /root/`, then create a Deployment and watch its pods stay Pending.
6. Move the file back, watch the pods get scheduled, then run `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- A cluster is a control plane (API server, etcd, scheduler, controller manager, cloud controller) plus worker nodes (kubelet, kube-proxy, container runtime).
- The API server is the only door, and the only component that talks to etcd.
- Components watch the API server and react, so each part can fail and recover on its own.
- A dead control plane does not stop running pods, but it stops every change and repair.
- Production needs 3 control plane nodes or a managed service, an odd number of etcd members and tested etcd backups.
- Next up is **Kubernetes Workflow**, which follows a single kubectl apply through every component step by step.
