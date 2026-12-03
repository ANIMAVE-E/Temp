# Control Plane

*Kubernetes › Kubernetes Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-control-plane

Advik was the only platform engineer at a payroll software company in Pune. The product ran on a self managed Kubernetes cluster built with kubeadm on nine worker VMs and one control plane VM. That single control plane machine had never caused trouble in fourteen months, so nobody thought about it. Then on the 28th of the month, payday for most of their 3,000 client companies, the physical host under that VM failed at 11:40 AM.

The strange part was that the website kept working. Pods already running on the workers kept serving traffic. But `kubectl` timed out, the release pipeline hung, and when one worker node crashed twenty minutes later, its payroll pods were never recreated anywhere else. For 52 minutes the cluster was frozen exactly as it was. Salary slips for about 400 companies were delayed, and the support team took 600 calls that afternoon. Advik had learnt the hard way what the control plane actually does.

![Map of this topic. A black header node named Control Plane points to six parts arranged in two rows. Five components: apiserver, etcd, scheduler, highlighted in yellow. High availability: three nodes, one endpoint, highlighted in yellow. How a deploy flows: from kubectl to a node. Managed control planes: EKS, AKS, GKE. Seeing it live: static pods and health. Interview questions: what they really ask, shown in grey.](../images/kubernetes-control-plane/1796028200267-323818686.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Control Plane Actually Is

> 💡 **In one line**
> 
> The control plane is the set of Kubernetes components that store the desired state of the cluster, make every scheduling and repair decision, and expose the only API through which anything in the cluster can be changed.

A Kubernetes cluster has two halves. **Worker nodes** run your application containers. The **control plane** is the brain that decides what should run where, notices when reality drifts from what you asked for, and fixes it. It does not run your app. It runs the logic that keeps your app running.

The key word is *desired state*. You never tell Kubernetes "start a container on server 4". You say "I want three replicas of payroll-api", and the control plane works continuously to make that true. When a node dies, it is the control plane that notices the missing replicas and asks for new ones. That is exactly what was missing during Advik's 52 minutes.

---

## 2. The Five Components and Their Jobs

Every control plane, whether you built it with kubeadm or AWS runs it for you, has the same core components. Each one has a narrow job.

| Component | Job | Default port | Runs as |
|---|---|---|---|
| kube-apiserver | The front door. Every read and write goes through it, and it is the only component that talks to etcd | 6443 on kubeadm (443 on most managed clusters) | Static pod on kubeadm |
| etcd | Distributed key value store holding all cluster state: Deployments, Pods, Secrets, ConfigMaps | 2379 for clients, 2380 for peers | Static pod (stacked) or separate machines (external) |
| kube-scheduler | Picks a node for every new Pod based on requests, taints, affinity and spread rules | 10259 (secure health and metrics) | Static pod, one active leader |
| kube-controller-manager | Runs the control loops: Deployment, ReplicaSet, Node, Job, EndpointSlice and many more | 10257 (secure health and metrics) | Static pod, one active leader |
| cloud-controller-manager | Talks to the cloud provider for load balancers, node lifecycle and routes | 10258 | Only on clusters integrated with a cloud |

Notice the pattern. Only the API server touches etcd. The scheduler and controllers never talk to each other directly; they all watch the API server and write their decisions back to it. That keeps each component simple and independent.

---

## 3. How a Deployment Flows Through the Control Plane

Follow one command from Advik's release pipeline, `kubectl apply -f payroll-api.yaml`, asking for three replicas.

![Flow of one deployment in two rows. Top row from left to right: kubectl apply sends a Deployment with 3 replicas. The kube-apiserver, highlighted in yellow, checks it and stores it. etcd saves the desired state. Bottom row from left to right: the controller manager creates 3 Pod objects. The scheduler, highlighted in yellow, picks a node for each Pod. The kubelet on the workers, shown in black, starts the containers.](../images/kubernetes-control-plane/1796028201182-236781566.png)

*Each component reacts to a change in the API server and writes its own small decision back.*

1. **kube-apiserver** authenticates the request, checks RBAC, runs admission rules and validates the object.
2. It writes the Deployment to **etcd** and replies to kubectl. The command returns long before any container exists.
3. The Deployment controller inside **kube-controller-manager** sees the new Deployment and creates a ReplicaSet. The ReplicaSet controller then creates three Pod objects with no node assigned.
4. **kube-scheduler** sees three unscheduled Pods, scores the nodes, and writes a node name into each Pod.
5. The **kubelet** on each chosen worker sees a Pod assigned to it and starts the containers.

Now Advik's outage makes sense. With the control plane gone, steps 1 to 4 could not happen. Running containers were untouched because the kubelet keeps restarting them locally, but nothing new could be created or moved.

---

## 4. Seeing the Control Plane on a Real Cluster

On a kubeadm cluster, control plane components run as **static pods**. The kubelet on the control plane node reads YAML files straight from disk and starts them without asking the scheduler, which solves the chicken and egg problem of scheduling the scheduler. The outputs below are from a kubeadm v1.34 cluster on Ubuntu 24.04 VMs; names and ages will differ on yours.

#### Which nodes are control plane nodes?

```bash
kubectl get nodes
```

*The ROLES column comes from the node-role.kubernetes.io/control-plane label.*

```plaintext
NAME       STATUS   ROLES           AGE   VERSION
cp-1       Ready    control-plane   41d   v1.34.2
worker-1   Ready    <none>          41d   v1.34.2
worker-2   Ready    <none>          41d   v1.34.2
```

#### Where do the components run?

```bash
kubectl get pods -n kube-system -l tier=control-plane
sudo ls /etc/kubernetes/manifests
```

*The first command lists the mirror pods the kubelet reports to the API server. The second runs on the control plane node itself and shows the static pod files.*

```plaintext
NAME                           READY   STATUS    RESTARTS   AGE
etcd-cp-1                      1/1     Running   0          41d
kube-apiserver-cp-1            1/1     Running   0          41d
kube-controller-manager-cp-1   1/1     Running   1          41d
kube-scheduler-cp-1            1/1     Running   1          41d

etcd.yaml  kube-apiserver.yaml  kube-controller-manager.yaml  kube-scheduler.yaml
```

Editing one of those manifest files and saving it makes the kubelet restart that component. That is how you change an API server flag on kubeadm, and it is also the emergency lever when the API server is too broken for kubectl to work.

#### Is the control plane healthy?

```bash
kubectl get --raw='/readyz?verbose' | grep -E 'etcd|passed'
sudo kubeadm certs check-expiration | head -3
```

*The old `kubectl get componentstatuses` is deprecated; use the /readyz and /livez endpoints instead.*

```plaintext
[+]etcd ok
[+]etcd-readiness ok
readyz check passed

CERTIFICATE                EXPIRES                  RESIDUAL TIME   CERTIFICATE AUTHORITY   EXTERNALLY MANAGED
admin.conf                 Oct 20, 2027 06:12 UTC   324d            ca                      no
apiserver                  Oct 20, 2027 06:12 UTC   324d            ca                      no
```

> **Note**
> 
> kubeadm issues control plane certificates valid for one year and renews them during `kubeadm upgrade`. A cluster that is never upgraded will lock everyone out on its first birthday. Put the expiry date in your calendar.

---

## 5. High Availability: Three Nodes Behind One Address

A production control plane runs on three (sometimes five) nodes. Two ideas make that work.

- **One stable endpoint:** kubectl, every kubelet and every CI job talk to a load balancer address such as `k8s-api.internal:6443`, never to one node's IP. Any API server behind it can answer, because API servers are stateless.
- **etcd quorum:** etcd uses the Raft consensus protocol and needs a majority of members to accept writes. Three members tolerate one failure, five tolerate two. Two members tolerate zero, which is why even numbers are a trap.
- **Leader election:** the scheduler and controller manager run on every control plane node, but only one copy of each is active. The active copy holds a Lease object and renews it every couple of seconds. If it stops renewing, a standby takes over within about 15 seconds.

![High availability layout from top to bottom. kubectl, kubelets and CI all use one address and connect to a load balancer at k8s-api.internal:6443, highlighted in yellow. The load balancer sends traffic to three control plane nodes in a dashed box. cp-1 runs apiserver and etcd and is the scheduler leader. cp-2 runs apiserver and etcd and is the controllers leader. cp-3 runs apiserver and etcd with standby copies. All three feed into the final black node: etcd quorum survives losing any one node.](../images/kubernetes-control-plane/1796028202028-802391724.png)

*API servers share traffic, etcd keeps a majority, and leader election keeps one active scheduler and controller manager.*

```bash
kubectl get lease -n kube-system kube-scheduler kube-controller-manager
```

*The HOLDER column tells you which node is currently leader.*

```plaintext
NAME                      HOLDER                                      AGE
kube-scheduler            cp-1_8a2e61d4-5b9c-4f0e-9d7a-1c3b2e4f6a80   41d
kube-controller-manager   cp-2_3f1c9b72-0e4d-4a6b-8c25-7d9e1f0a2b34   41d
```

In the default **stacked** topology, each control plane node runs its own etcd member. In the **external** topology, etcd lives on separate machines, which survives more failures but doubles the machines to patch.

---

## 6. Managed Control Planes

On EKS, AKS and GKE you never see a control plane node. The provider runs the API server and etcd across zones, patches them and backs them up. You get an endpoint and a bill.

|  | Self managed (kubeadm) | Amazon EKS | Azure AKS | Google GKE |
|---|---|---|---|---|
| Who runs etcd and the API server | You | AWS, across multiple AZs | Azure | Google |
| Control plane nodes visible? | Yes, with SSH | No | No | No |
| Control plane cost | Your VMs | Hourly fee per cluster | Free tier without SLA, paid Standard tier with SLA | Hourly fee per cluster, with a monthly free tier credit |
| Upgrades | kubeadm upgrade, node by node | Console, CLI or Terraform, one minor version at a time | Same idea, plus auto upgrade channels | Release channels with auto upgrade |
| Static pod manifests to edit | Yes | No, configure through the API | No | No |

At the time of writing the paid tiers cost around 0.10 US dollars per cluster per hour, but check current pricing pages before you budget. Managed does not mean ignorable: you still pick the version, upgrade before support ends, and live within API server limits.

---

## 7. Advik's Payday, Replayed Properly

Moving to a managed service needed a budget approval that would take a quarter. So Advik rebuilt the self managed control plane the right way over one weekend.

1. **Create the endpoint first:** an internal TCP load balancer named `k8s-api.internal` on port 6443 with health checks on `/readyz`.
2. **Initialise the first node against that endpoint,** not against its own IP, and upload the certificates so other control plane nodes can fetch them.
3. **Join two more control plane nodes** on different physical hosts with the printed join command.
4. **Back up etcd every hour** with `etcdctl snapshot save` to storage outside the cluster.
5. **Test failure:** power off cp-1 during office hours and confirm kubectl, deploys and rescheduling still work.

```bash
sudo kubeadm init \
  --control-plane-endpoint "k8s-api.internal:6443" \
  --upload-certs \
  --pod-network-cidr 10.244.0.0/16
```

*`--control-plane-endpoint` is the setting that cannot easily be added later, so always set it, even for one node.*

```plaintext
Your Kubernetes control-plane has initialized successfully!

You can now join any number of control-plane nodes running the following command on each as root:

  kubeadm join k8s-api.internal:6443 --token 9vr73a.a8uxyaju799qwdjv \
	--discovery-token-ca-cert-hash sha256:7c2e69131a36ae2a042a339b33381c6d0d43887e2de83720eff5359e26aec866 \
	--control-plane --certificate-key f8902e114ef118304e561c3ecd4d0b543adc226b7a07f675f56564185ffe0c07
```

The uploaded certificate key expires after two hours, so join the other control plane nodes soon after. When Advik powered off cp-1 in the test, kubectl paused for about 3 seconds while the load balancer marked it unhealthy, the scheduler lease moved to cp-3, and a test deploy went through. The next month a host failure took down cp-2 during payroll processing, and nobody outside the platform channel noticed.

> 💡 **What changed**
> 
> The components were the same five. What changed was that none of them had a single copy any more: three API servers behind one address, three etcd members with a quorum, and standby schedulers and controllers waiting on a lease.

---

## 8. Common Myths

**✅ Pros**

- Reality: running pods keep serving when the control plane is down, but nothing can be created, rescheduled or scaled.
- Reality: managed services run the control plane for you, but versions, upgrades and API usage are still your job.
- Reality: three control plane nodes is the normal production minimum because etcd needs a majority.
- Reality: the scheduler only writes a node name into the Pod; the kubelet on that node starts the containers.

**❌ Cons**

- Myth: if the control plane goes down, every application goes down instantly.
- Myth: on EKS or GKE you can forget the control plane exists.
- Myth: two control plane nodes are twice as safe as one.
- Myth: the scheduler starts containers on the chosen node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running two control plane nodes | etcd loses quorum when either node fails, so you doubled the failure points | Use three or five, always an odd number |
| kubeconfig pointing at one node IP | That node dies and every client breaks even though the others are fine | Point everything at a load balancer endpoint |
| Removing the control plane taint to fit more apps | A memory hungry app starves the API server and etcd | Keep the NoSchedule taint and add worker nodes |
| No etcd backups | A corrupted etcd means rebuilding every object by hand | Snapshot etcd on a schedule and test a restore |
| Never upgrading a kubeadm cluster | Certificates expire after a year and the API rejects everyone | Upgrade regularly or renew with kubeadm certs renew |

---

## 10. Interview Questions on This Topic

Control plane questions are a favourite for checking whether someone understands Kubernetes or has only used kubectl.

| Question | What a strong answer includes |
|---|---|
| What are the control plane components? | API server, etcd, scheduler, controller manager, cloud controller manager, and the job of each |
| What happens if the control plane goes down? | Running pods continue, but no scheduling, scaling, self healing or kubectl |
| Why three control plane nodes and not two? | etcd Raft quorum needs a majority; three tolerate one failure, two tolerate none |
| How do scheduler replicas avoid conflicts? | Leader election with a Lease in kube-system; only the holder acts |
| What are static pods? | Manifests in /etc/kubernetes/manifests started by the kubelet directly, used to bootstrap the control plane |

#### A weak answer and a strong one

> The control plane is the master node that manages the cluster and runs the scheduler.

> The control plane holds desired state and makes decisions. The API server is the only door and the only client of etcd. Controllers and the scheduler watch the API server and write back small decisions. In production I run three nodes behind a load balancer because etcd needs a majority, and only one scheduler and controller manager is active at a time through lease based leader election. When our single node control plane failed, running pods survived but nothing got rescheduled, so that is how I explain the difference.

The strong answer explains how the components cooperate, ties node count to quorum and uses a real failure.

---

## 11. Try This Today

Build a three node control plane on your laptop for free with kind (Kubernetes in Docker). You need Docker Desktop or any Docker engine with about 6 GB of free memory.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: control-plane
  - role: control-plane
  - role: worker
```

*Save this as ha-lab.yaml. With more than one control plane node, kind also starts a small load balancer container in front of them.*

```bash
kind create cluster --name ha-lab --config ha-lab.yaml
kubectl get nodes
kubectl get lease -n kube-system kube-scheduler
docker stop ha-lab-control-plane
kubectl create deployment web --image=nginx --replicas=2
kubectl get pods -o wide
```

*Stop the first control plane container and confirm the API still answers and new pods still get scheduled.*

- **Watch:** run `kubectl get lease -n kube-system kube-scheduler` again and see whether the holder moved to another node.
- **Look inside:** run `docker exec ha-lab-control-plane2 ls /etc/kubernetes/manifests` to see the static pod files.
- **Clean up:** `kind delete cluster --name ha-lab` when you are done.

---

## 12. Key Takeaways

- The control plane stores desired state and makes every decision; worker nodes only run what it decides.
- kube-apiserver is the single front door and the only component that talks to etcd.
- The scheduler picks nodes and controllers fix drift, both by watching the API server.
- If the control plane is down, running pods continue but nothing is created, moved or repaired.
- Production means three control plane nodes, one load balanced endpoint, etcd backups and lease based leader election.
- Next up is **Worker Nodes**, which looks at the kubelet, the container runtime and kube-proxy that actually run your containers.
