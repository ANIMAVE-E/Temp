# OpenShift architecture

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-architecture

Esha was a platform engineer at a logistics company in Pune. The company ran its tracking and dispatch apps on an OpenShift cluster on VMware vSphere: 3 control plane nodes, 6 worker nodes and about 140 pods serving 40,000 delivery partners. On a Saturday night the team started a planned upgrade from OpenShift 4.18 to 4.19, with a maintenance window of two hours.

Two hours passed. Then three. The web console showed the upgrade stuck at 82%. Esha restarted the console pods, which did nothing, and then started reading Kubernetes upgrade guides that talked about kubeadm and apt packages, none of which existed on this cluster. At 2:40 AM a senior engineer joined the call, ran three `oc get` commands and found the blocker in four minutes. The difference was not skill with Kubernetes. It was knowing how OpenShift is put together, and which component is responsible for what.

![Map of this topic. A black header node reads OpenShift architecture and points to six parts. Node roles, who runs what. Control plane, Kubernetes plus extras. RHCOS and MCO, nodes as config. Operators run it, the CVO and friends. Networking, OVN, router and DNS. Interview questions, what they really ask.](../images/openshift-openshift-architecture/1796033344057-217401823.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Architecture Actually Is

> 💡 **In one line**
> 
> OpenShift architecture is a Kubernetes cluster of control plane and worker nodes, all running Red Hat Enterprise Linux CoreOS, where the operating system, the control plane and every platform service are installed, configured and upgraded by Operators that work towards one cluster version.

If you know Kubernetes, most of this is familiar. OpenShift keeps the API server, etcd, scheduler, kubelets and pods, and adds three big ideas.

- **An immutable node OS:** every node runs Red Hat Enterprise Linux CoreOS (RHCOS), and you change nodes through cluster objects, not by logging in and editing files.
- **Operators for everything:** the API server, etcd, DNS, ingress, the image registry and monitoring are each owned by a cluster operator that keeps them in the right state.
- **One version for the whole stack:** the OS, Kubernetes and all platform services move together from one release to the next.

> In OpenShift, you rarely fix a component by hand. You find the Operator that owns it and ask it why it is unhappy.

---

## 2. The Node Roles

A standard production cluster has a fixed control plane and a scalable set of compute nodes. Here is what each role does.

| Role | Typical count | What runs there | Notes |
|---|---|---|---|
| Control plane | Exactly 3 | kube-apiserver, etcd, scheduler, controller managers, OpenShift API server, OAuth server | Must run RHCOS; etcd needs 3 members for quorum |
| Worker (compute) | 2 or more | Your application pods | Scaled with MachineSets on supported platforms |
| Infra | Optional, usually 3 | Router, internal registry, monitoring, logging | Workers labelled node-role.kubernetes.io/infra |
| Bootstrap | 1, during install only | A temporary control plane that builds the real one | Removed once installation completes |

Smaller layouts exist too. A three node cluster runs workloads on the control plane nodes, and Single Node OpenShift puts everything on one machine for edge sites. With hosted control planes, the control plane runs as pods on a separate management cluster. The roles stay the same; only where they live changes.

Here is what Esha saw on the Pune cluster. The output is from OpenShift 4.18 on vSphere; your names and versions will differ.

```bash
oc get nodes
```

*`oc get nodes` lists every node with its roles and kubelet version.*

```plaintext
NAME                     STATUS                     ROLES                  AGE    VERSION
ocp-pn-7xq2k-master-0    Ready                      control-plane,master   212d   v1.32.8
ocp-pn-7xq2k-master-1    Ready                      control-plane,master   212d   v1.32.8
ocp-pn-7xq2k-master-2    Ready                      control-plane,master   212d   v1.32.8
ocp-pn-7xq2k-worker-0    Ready                      worker                 212d   v1.32.8
ocp-pn-7xq2k-worker-1    Ready                      worker                 212d   v1.32.8
ocp-pn-7xq2k-worker-2    Ready,SchedulingDisabled   worker                 212d   v1.31.11
ocp-pn-7xq2k-worker-3    Ready                      worker                 212d   v1.31.11
ocp-pn-7xq2k-worker-4    Ready                      worker                 212d   v1.31.11
ocp-pn-7xq2k-worker-5    Ready                      worker                 212d   v1.31.11
```

The control plane and two workers already showed the new kubelet, and `worker-2` was cordoned with `SchedulingDisabled`. That was the first clue, though Esha did not know it yet.

---

## 3. The Control Plane: Kubernetes Plus OpenShift APIs

The three control plane nodes run the same core as any Kubernetes cluster, plus a few OpenShift additions. Each piece lives in its own namespace and is managed by its own Operator.

| Component | Namespace | Job |
|---|---|---|
| kube-apiserver | openshift-kube-apiserver | The front door for every request, on port 6443 |
| etcd | openshift-etcd | Stores all cluster state, one member per control plane node |
| kube-scheduler and kube-controller-manager | openshift-kube-scheduler, openshift-kube-controller-manager | Place pods and run the core controllers |
| OpenShift API server | openshift-apiserver | Serves OpenShift resources like Routes, BuildConfigs, ImageStreams and Projects |
| OAuth server | openshift-authentication | Logs users in through identity providers and issues tokens |
| OpenShift controller manager | openshift-controller-manager | Runs controllers for builds, image streams and deployments |

The core Kubernetes components run as static pods on the control plane nodes. Their Operators write the pod manifests and roll out changes one node at a time, so the API stays available. You can see them like any other pod.

```bash
oc get pods -n openshift-etcd -l app=etcd -o wide
```

*Lists the etcd pods with the node each one runs on.*

```plaintext
NAME                         READY   STATUS    RESTARTS   AGE   IP            NODE
etcd-ocp-pn-7xq2k-master-0   4/4     Running   0          38d   10.20.4.11    ocp-pn-7xq2k-master-0
etcd-ocp-pn-7xq2k-master-1   4/4     Running   0          38d   10.20.4.12    ocp-pn-7xq2k-master-1
etcd-ocp-pn-7xq2k-master-2   4/4     Running   0          38d   10.20.4.13    ocp-pn-7xq2k-master-2
```

![Cluster layout. A white node for oc, the web console and CI on the api cluster domain on port 6443 points to the yellow node for 3 control plane nodes running kube-apiserver, etcd and OAuth. A white node for customer traffic on the apps domain on port 443 points to the infra nodes, which run the router, registry and monitoring. The control plane points to the infra nodes and to the worker nodes running your application pods. The infra nodes also point to the worker nodes. The worker nodes point to a black node saying every node runs RHCOS, the kubelet and CRI-O.](../images/openshift-openshift-architecture/1796033345694-433416296.png)

*Admins talk to the API on 6443. Users reach apps through the router on 443.*

---

## 4. RHCOS and the Machine Config Operator

Every node runs **RHCOS**, a minimal, image based version of RHEL built for containers. Its root file system is mostly read only, packages are not installed with `dnf`, and the OS version is part of the OpenShift release. Each node runs the kubelet as a systemd service and **CRI-O** as the container runtime.

So how do you change something on a node, like the time server? You write a **MachineConfig**. The **Machine Config Operator (MCO)** merges all MachineConfigs for a pool into one rendered config, and a daemon on each node applies it. Nodes are grouped into **MachineConfigPools**, by default `master` and `worker`.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfig
metadata:
  name: 99-worker-chrony
  labels:
    machineconfiguration.openshift.io/role: worker
spec:
  config:
    ignition:
      version: 3.2.0
    storage:
      files:
        - path: /etc/chrony.conf
          mode: 420
          overwrite: true
          contents:
            source: data:,server%20ntp.internal.example.com%20iburst%0A
```

*The role label picks the worker pool. The file content is URL encoded Ignition data, and mode 420 is decimal for 0644.*

When you apply it, the MCO updates workers one at a time by default: cordon, drain, write the file, reboot, uncordon. The same machinery rolls out a new RHCOS version during an upgrade. That is why a node that cannot drain can hold up a whole upgrade.

```bash
oc get mcp
```

*Shows each MachineConfigPool and how many of its machines are updated.*

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-5d0c7e41a9b8f2c36e14d7a0b9c3e852   True      False      False      3              3                   3                     0                      212d
worker   rendered-worker-a17f4c09d3e6b2851f0c9a7e4d2b6c13   False     True       False      6              2                   2                     0                      212d
```

---

## 5. Operators Run the Platform

At the top sits the **Cluster Version Operator (CVO)**. It reads a release image that lists every component and version for one OpenShift release, then makes sure about 30 **cluster operators** are deployed at those versions. Each cluster operator owns one area: etcd, ingress, DNS, networking, authentication, machine config, monitoring and so on.

```bash
oc get clusterversion
oc get clusteroperators | awk 'NR==1 || $3!="True" || $4!="False" || $5!="False"'
```

*The first line shows upgrade progress. The second keeps the header and hides healthy operators, so only the interesting ones remain.*

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.18.24   True        True          3h11m   Working towards 4.19.15: 761 of 925 done (82% complete), waiting on machine-config
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
machine-config   4.18.24   True        True          False      2h48m   Working towards 4.19.15
```

Read that like a chain. The CVO is waiting on `machine-config`. The machine config operator is still rolling the worker pool. The pool shows 2 of 6 workers updated, and `worker-2` is cordoned. Something on that node refuses to leave.

![Upgrade flow in two rows. First row: oc adm upgrade picks a version, then the yellow CVO, the Cluster Version Operator, reads the release image, then the cluster operators update in order. Second row: the yellow MCO, the Machine Config Operator, renders node config, then each pool drains and reboots its nodes, then a black node says done, new version.](../images/openshift-openshift-architecture/1796033347022-132982192.png)

*An upgrade is a chain of Operators. A stuck link stops everything after it.*

---

## 6. Networking and Ingress

OpenShift ships with its networking already wired. **OVN-Kubernetes** is the default network plugin, and the older OpenShift SDN plugin was removed in 4.17; OVN-Kubernetes gives every pod an IP and enforces NetworkPolicies. The **Ingress Operator** runs HAProxy based router pods in `openshift-ingress` that serve Routes and Ingress objects. The **DNS Operator** runs CoreDNS for service names inside the cluster.

| Endpoint or port | What it is for |
|---|---|
| api.CLUSTER.BASEDOMAIN:6443 | Kubernetes and OpenShift API for oc, the console backend and CI |
| *.apps.CLUSTER.BASEDOMAIN:443 and 80 | Application Routes and the web console, served by the router |
| 22623 on control plane nodes | Machine Config Server, which hands Ignition configs to new nodes |
| 2379 and 2380 | etcd client and peer traffic between control plane nodes |
| 10250 | Kubelet API on every node |

> **Note**
> 
> When the console opens but every app Route returns errors, look at the router pods first. When oc commands time out, look at the API endpoint and the load balancer in front of port 6443. They are separate paths.

---

## 7. Esha's Upgrade, Fixed Properly

Here is the four minute fix from that night, step by step.

1. **Ask the CVO:** `oc get clusterversion` said it was waiting on `machine-config`.
2. **Check the pools:** `oc get mcp` showed the worker pool at 2 of 6 updated.
3. **Find the stuck node:** `oc get nodes` showed `worker-2` as `SchedulingDisabled`.
4. **Read the controller logs:** the machine config controller kept retrying a drain that was blocked by a PodDisruptionBudget.
5. **Fix the budget:** the `tracking-db` PDB had `minAvailable: 3` with exactly 3 replicas, so zero disruptions were allowed.
6. **Watch it finish:** the drain went through, and the remaining workers updated in 41 minutes.

```bash
oc get pdb -n tracking
```

*ALLOWED DISRUPTIONS of 0 means no pod in this group can ever be evicted.*

```plaintext
NAME          MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
tracking-db   3               N/A               0                     96d
```

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: tracking-db
  namespace: tracking
spec:
  maxUnavailable: 1
  selector:
    matchLabels:
      app: tracking-db
```

*maxUnavailable: 1 lets one pod move at a time, so nodes can drain while the database keeps quorum.*

> 💡 **What changed**
> 
> Esha stopped treating OpenShift as a black box with a progress bar. The upgrade was a chain: CVO, then cluster operators, then the MCO, then each node draining. Following that chain pointed straight at one PodDisruptionBudget. The team now checks every PDB for zero allowed disruptions before each upgrade.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift runs standard Kubernetes; Pods, Deployments and Services behave the same.
- Reality: node changes go through MachineConfigs so every node stays identical and upgradable.
- Reality: the control plane is managed by Operators, but you still read their status to debug.
- Reality: infra nodes are optional and are simply workers with a label and taints.

**❌ Cons**

- Myth: OpenShift is a fork of Kubernetes with its own pod model.
- Myth: you SSH into nodes and install packages like on any RHEL server.
- Myth: managed by Operators means you never need to look inside.
- Myth: infra nodes are a special machine type you must buy separately.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing files on a node over SSH | The MCO marks the node degraded or overwrites the change | Use a MachineConfig for the right pool |
| Deleting static pods to restart them | The Operator recreates them, and you learn nothing | Check oc get co and the owning Operator's logs |
| PDBs with zero allowed disruptions | Drains hang and upgrades stall | Use maxUnavailable: 1 or keep spare replicas |
| Running 2 or 4 control plane nodes | etcd quorum is fragile or not supported | Keep exactly 3 control plane nodes |
| Confusing the API and apps domains | Wrong DNS or load balancer gets debugged | 6443 for the API, 443 for Routes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What runs on OpenShift control plane nodes? | kube-apiserver, etcd, scheduler, controller managers, OpenShift API server and OAuth server, on RHCOS |
| What is the Cluster Version Operator? | Reads the release image and keeps all cluster operators at that version; drives upgrades |
| How do you change a node setting? | A MachineConfig for a pool; the MCO drains and reboots nodes one by one |
| Why three control plane nodes? | etcd quorum survives the loss of one member |
| An upgrade is stuck. Where do you look? | clusterversion, then clusteroperators, then mcp, nodes and drain logs |

#### A weak answer and a strong one

> OpenShift has master nodes and worker nodes, like Kubernetes, and it has some extra Red Hat features.

> OpenShift is Kubernetes on RHCOS with everything run by Operators. Three control plane nodes run the API server, etcd and the OpenShift API and OAuth servers. The Cluster Version Operator keeps about 30 cluster operators at one release, and the Machine Config Operator manages node config through pools. Last quarter I traced a stuck upgrade from clusterversion to the worker pool to a PDB that blocked a drain.

The strong answer names the layers, shows who owns what, and ends with a real debugging path an interviewer can dig into.

---

## 11. Try This Today

Explore a real OpenShift layout on your own laptop with OpenShift Local, which is free with a Red Hat developer account. It needs about 4 CPU cores, 11 GB of free memory and 35 GB of disk.

- **Install:** download OpenShift Local and your pull secret from the Red Hat console, then run `crc setup` and `crc start`.
- **Log in:** run `eval "$(crc oc-env)"`, then log in as `kubeadmin` with the password `crc start` printed.
- **Explore:** run `oc get nodes`, `oc get clusterversion`, `oc get co` and `oc get mcp`. Note that one node holds both the control plane and worker roles.
- **Look inside:** run `oc get pods -n openshift-ingress` and `oc get pods -n openshift-apiserver`, and write down which Operator owns each namespace.

---

## 12. Key Takeaways

- An OpenShift cluster has 3 control plane nodes, worker nodes and optional infra nodes, all on RHCOS.
- The control plane is standard Kubernetes plus the OpenShift API server and OAuth server.
- Node changes go through MachineConfigs and MachineConfigPools, managed by the Machine Config Operator.
- The Cluster Version Operator keeps every cluster operator at one release, so debugging follows the chain clusterversion, co, mcp, nodes.
- The API lives on port 6443 and apps on the *.apps domain through the router on 443.
- Next up is **OpenShift editions**, which compares OpenShift Container Platform, OKE, Platform Plus and the managed services like ROSA and ARO so you know which one a company is really running.
