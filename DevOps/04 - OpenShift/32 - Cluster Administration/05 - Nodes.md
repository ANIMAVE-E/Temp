# Nodes

*OpenShift › Cluster Administration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-nodes-2

Kartik was a platform engineer at an edtech company in Noida that ran mock tests and published results for about 2 lakh students. The apps ran on an OpenShift 4.18 cluster on AWS in the Mumbai region: three control plane nodes and six workers, each an m6i.2xlarge with 8 vCPUs and 32 GiB of memory. On result day at 10 AM traffic jumped five times, and the autoscaler asked for 14 more pods of the results service.

Most of those pods stayed *Pending*. The events said `Insufficient memory`. Kartik opened the monitoring dashboard and saw the workers at about 45% memory use. For 40 minutes the team argued that OpenShift was broken while 12,000 students refreshed a results page that showed a spinner. The fix, when it came, took six minutes. The problem was not memory. It was not understanding what a node really offers the scheduler.

![Map of this topic. At the top is Nodes. Below it are six parts: what a node is, RHCOS, kubelet and CRI-O. Node roles, control plane, worker and infra. Capacity and allocatable, what the scheduler sees. Labels and taints, who runs where. How a node joins, Machines and CSRs. And interview questions, what they really ask.](../images/openshift-nodes-2/1796031260434-55002481.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Node Is in OpenShift

> 💡 **In one line**
> 
> A node is a machine, virtual or bare metal, that runs Red Hat Enterprise Linux CoreOS with a kubelet and the CRI-O container runtime, registers itself with the API server as a Node object, and runs the pods the scheduler places on it.

There are two sides to every node. One is the real machine with CPUs, memory and disks. The other is the **Node object** in the API, which describes that machine: its labels, taints, conditions like `Ready` and `MemoryPressure`, its capacity, and what it can actually give to pods. The kubelet on the machine keeps the object up to date.

As a cluster admin you mostly work with the object. You read it to understand problems, label it to steer workloads, and taint it to keep workloads away. You rarely log in to the machine itself.

---

## 2. Node Roles: Control Plane, Worker and Infra

OpenShift shows roles in the ROLES column of `oc get nodes`. A role is simply a label of the form `node-role.kubernetes.io/ROLE`.

| Role | What runs there | Notes |
|---|---|---|
| Control plane (master) | API server, etcd, controllers, scheduler | Tainted NoSchedule so app pods stay off; usually exactly 3 |
| Worker | Your application pods | Most of the cluster; scaled with MachineSets on cloud |
| Infra | Router, image registry, monitoring, logging | A worker with an extra label and taint; under Red Hat's rules, nodes running only platform components can be left out of subscription counts |
| Single node and compact | Everything on one or three nodes | For edge sites and small labs; roles are combined |

Infra nodes matter for capacity. In Kartik's cluster the router pods and a 2 replica Prometheus sat on the same workers as the results service, quietly reserving memory the apps could have used.

---

## 3. Inside a Node: RHCOS, Kubelet and CRI-O

- **RHCOS:** an immutable, image based OS. The Machine Config Operator owns its config and updates.
- **Kubelet:** the agent that registers the node, starts pods through the runtime, runs probes and reports status.
- **CRI-O:** the container runtime that pulls images and runs containers. There is no Docker daemon on nodes.
- **Node level pods:** DaemonSets for networking (OVN Kubernetes), DNS, node tuning and monitoring run on every node.

```bash
oc get nodes -o wide
```

*The wide view adds IPs, OS image, kernel and runtime. Output from an OpenShift 4.18 cluster on AWS, trimmed to two nodes; your values will differ.*

```plaintext
NAME                                         STATUS   ROLES                  AGE    VERSION   INTERNAL-IP   EXTERNAL-IP   OS-IMAGE                                                KERNEL-VERSION                 CONTAINER-RUNTIME
ip-10-0-14-201.ap-south-1.compute.internal   Ready    control-plane,master   188d   v1.31.6   10.0.14.201   <none>        Red Hat Enterprise Linux CoreOS 418.94.202503121131-0   5.14.0-427.57.1.el9_4.x86_64   cri-o://1.31.6-3.rhaos4.18.gitf3e1d2a.el9
ip-10-0-61-27.ap-south-1.compute.internal    Ready    worker                 188d   v1.31.6   10.0.61.27    <none>        Red Hat Enterprise Linux CoreOS 418.94.202503121131-0   5.14.0-427.57.1.el9_4.x86_64   cri-o://1.31.6-3.rhaos4.18.gitf3e1d2a.el9
```

To read kubelet or CRI-O logs without logging in, use `oc adm node-logs ip-10-0-61-27.ap-south-1.compute.internal -u kubelet`. For deeper checks, `oc debug node/NAME` followed by `chroot /host` gives you a shell on the host.

---

## 4. Capacity, Allocatable and Requests

This is the section that would have saved Kartik 40 minutes. The scheduler never looks at how much memory a node is actually using. It compares a new pod's **requests** with the node's **allocatable** minus the requests of pods already there.

![How the scheduler sees a node, from top to bottom. Capacity, 8 CPU and about 30.8 GiB, shown in black. Minus system reserved, 500m CPU and 1 GiB memory. Minus the eviction buffer, 100 MiB memory. That gives allocatable, 7500m CPU and about 29.7 GiB, shown in yellow. Minus pod requests, which are not actual usage, also in yellow. What is left is the room for new pods, which is what the scheduler checks, shown in black.](../images/openshift-nodes-2/1796031261756-538282497.png)

*A pod fits only if its requests fit in allocatable minus the requests already placed. Real usage is not part of the sum.*

```bash
oc describe node ip-10-0-61-27.ap-south-1.compute.internal | grep -E -A 6 '^(Capacity|Allocatable):'
oc describe node ip-10-0-61-27.ap-south-1.compute.internal | grep -A 5 'Allocated resources'
```

```plaintext
Capacity:
  cpu:                8
  ephemeral-storage:  125238252Ki
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  memory:             32329340Ki
  pods:               250
Allocatable:
  cpu:                7500m
  ephemeral-storage:  114345831710
  hugepages-1Gi:      0
  hugepages-2Mi:      0
  memory:             31178364Ki
  pods:               250
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests       Limits
  --------           --------       ------
  cpu                6870m (91%)    12 (160%)
  memory             28320Mi (93%)  31Gi (104%)
```

On this node the kubelet keeps 500m CPU and 1 GiB memory for the OS and node services, plus a 100 MiB eviction buffer. Pods have already *requested* 93% of the remaining memory. Now compare real usage:

```bash
oc adm top node ip-10-0-61-27.ap-south-1.compute.internal
```

```plaintext
NAME                                        CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
ip-10-0-61-27.ap-south-1.compute.internal   2140m        28%    13874Mi         45%
```

Both numbers are true. Pods use 45% but have reserved 93%. A new results pod requesting 2 GiB does not fit, so it stays Pending with `0/9 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 6 Insufficient memory`. The fix is either more nodes or honest requests, never staring at the usage graph.

```bash
#!/usr/bin/env bash
set -euo pipefail

for node in $(oc get nodes -l node-role.kubernetes.io/worker= -o jsonpath='{.items[*].metadata.name}'); do
  echo "== ${node}"
  oc describe node "${node}" | grep -A 5 'Allocated resources' | tail -2
done
```

*room.sh: prints the requested CPU and memory for every worker in one go.*

---

## 5. Labels and Taints: Who Runs Where

**Labels** attract pods that ask for them with a `nodeSelector` or affinity. **Taints** repel every pod that does not carry a matching toleration. Together they decide placement.

```bash
oc get nodes -L node-role.kubernetes.io/infra -L topology.kubernetes.io/zone -L node.kubernetes.io/instance-type
oc describe node ip-10-0-14-201.ap-south-1.compute.internal | grep Taints
```

*-L adds a column per label. Zone and instance type labels are set automatically on cloud nodes.*

```plaintext
NAME                                         STATUS   ROLES                  AGE    VERSION   INFRA   ZONE            INSTANCE-TYPE
ip-10-0-14-201.ap-south-1.compute.internal   Ready    control-plane,master   188d   v1.31.6           ap-south-1a     m6i.xlarge
ip-10-0-61-27.ap-south-1.compute.internal    Ready    worker                 188d   v1.31.6           ap-south-1b     m6i.2xlarge
ip-10-0-77-90.ap-south-1.compute.internal    Ready    infra,worker           2d     v1.31.6           ap-south-1c     m6i.2xlarge
Taints:             node-role.kubernetes.io/master:NoSchedule
```

A label or taint added with `oc label` or `oc adm taint` works at once, but on cloud clusters it is lost when the Machine is replaced. Put lasting labels and taints in the MachineSet template under `spec.template.spec.metadata.labels` and `spec.template.spec.taints`, so every new node gets them.

Once infra nodes exist with the label `node-role.kubernetes.io/infra` and the taint `node-role.kubernetes.io/infra=reserved:NoSchedule`, you move platform components there. Monitoring reads this ConfigMap:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: cluster-monitoring-config
  namespace: openshift-monitoring
data:
  config.yaml: |
    prometheusK8s:
      nodeSelector:
        node-role.kubernetes.io/infra: ""
      tolerations:
        - key: node-role.kubernetes.io/infra
          value: reserved
          effect: NoSchedule
    alertmanagerMain:
      nodeSelector:
        node-role.kubernetes.io/infra: ""
      tolerations:
        - key: node-role.kubernetes.io/infra
          value: reserved
          effect: NoSchedule
```

*Prometheus and Alertmanager select infra nodes and tolerate their taint. The monitoring operator moves the pods for you.*

```bash
oc patch ingresscontroller/default -n openshift-ingress-operator --type=merge \
  -p '{"spec":{"nodePlacement":{"nodeSelector":{"matchLabels":{"node-role.kubernetes.io/infra":""}},"tolerations":[{"effect":"NoSchedule","key":"node-role.kubernetes.io/infra","value":"reserved"}]}}}'
```

*The default router moves to infra nodes the same way, through its IngressController.*

---

## 6. How a New Node Joins the Cluster

On an installer provisioned cloud cluster, you never create a Node by hand. You scale a MachineSet, and a chain of controllers does the rest.

![Node join flow in two rows. Top row: the MachineSet is scaled from 2 to 4 replicas, shown in black. A Machine is created and a VM is launched. RHCOS boots and Ignition is applied. Bottom row: the kubelet sends CSRs, first the client one, then the serving one, shown in yellow. The CSRs are approved by the machine approver. The node becomes Ready with the MachineSet labels, shown in black.](../images/openshift-nodes-2/1796031262553-266563983.png)

*Every new node proves who it is through certificate signing requests before it can run pods.*

```bash
oc scale machineset ocp-prod-7xk2p-worker-ap-south-1b -n openshift-machine-api --replicas=4
oc get machines -n openshift-machine-api
oc get csr | grep Pending
```

*On cloud clusters the machine approver approves node CSRs on its own. On bare metal or user provisioned clusters you approve them.*

```bash
oc adm certificate approve csr-8vq2k csr-m4xtd
```

```plaintext
certificatesigningrequest.certificates.k8s.io/csr-8vq2k approved
certificatesigningrequest.certificates.k8s.io/csr-m4xtd approved
```

> **Note**
> 
> Approve CSRs only for machines you expect. A pending CSR from an unknown host is a security question, not a chore.

---

## 7. Kartik's Result Day, Replayed Properly

Here is what the six minute fix looked like, and the changes the team made that week.

1. **Read the event, not the graph:** `oc describe pod` showed `Insufficient memory` on all six workers.
2. **Check requests:** `room.sh` showed every worker above 90% requested memory.
3. **Add capacity:** scaling the worker MachineSet in one zone from 2 to 4 gave two new nodes in about 6 minutes, and the Pending pods started.
4. **Right size requests:** the results service asked for 2 GiB per pod but used about 700 MiB; the request was set to 1 GiB.
5. **Move platform pods:** three infra nodes took the router and monitoring, freeing about 18 GiB of requested memory on workers.
6. **Watch the right number:** a dashboard panel now shows requested memory as a share of allocatable for each worker.

On the next result day traffic jumped six times. Every pod scheduled within seconds, and nobody opened a war room.

> 💡 **What changed**
> 
> The hardware was the same size. What changed was the number Kartik watched: not memory used, but memory requested compared with allocatable. That is the only number the scheduler cares about.

---

## 8. Common Myths

**✅ Pros**

- Reality: the scheduler uses requests and allocatable, not live usage.
- Reality: a node role is just a label; infra and worker can appear together.
- Reality: on RHCOS you change nodes through MachineConfigs, not by hand.
- Reality: allocatable is always less than capacity because of reserved resources.

**❌ Cons**

- Myth: if usage is low, new pods will always fit.
- Myth: roles are fixed types baked into each node.
- Myth: you SSH in and tune each node yourself.
- Myth: a 32 GiB node gives pods the full 32 GiB.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Watching only memory usage | Pods go Pending on nodes that look half empty | Track requests as a share of allocatable |
| Labelling cloud nodes by hand | Labels vanish when a Machine is replaced | Set labels and taints in the MachineSet |
| Removing the control plane taint | App pods compete with etcd and the API server | Keep apps on workers |
| Requests copied from limits | Huge reservations, very low real use | Base requests on measured usage |
| Approving every pending CSR | An unknown machine can join the cluster | Match each CSR to a node you expect |

---

## 10. Interview Questions on This Topic

Node questions are a favourite way to test whether someone has actually run a cluster.

| Question | What a strong answer includes |
|---|---|
| What runs on an OpenShift node? | RHCOS, kubelet, CRI-O, plus DaemonSets for network, DNS and monitoring |
| Capacity versus allocatable? | Allocatable is capacity minus system reserved and eviction thresholds |
| Pods Pending but nodes look idle. Why? | Scheduler uses requests, not usage; check Allocated resources |
| What is an infra node? | A worker labelled and tainted for router, registry and monitoring |
| How does a new node join? | MachineSet, Machine, Ignition, kubelet CSRs approved, Node Ready |

#### A weak answer and a strong one

> A node is a server in the cluster. If pods are Pending we add more nodes.

> A node is an RHCOS machine running the kubelet and CRI-O, and the Node object shows its labels, taints, conditions and allocatable. The scheduler places a pod only if its requests fit in allocatable minus existing requests, so idle looking nodes can still be full. I check Allocated resources in oc describe node, then either scale the MachineSet or fix inflated requests, and I keep platform pods on tainted infra nodes.

The strong answer explains how scheduling decisions are made and gives a debugging path, not just a fix.

---

## 11. Try This Today

Explore nodes for free in about 30 minutes.

- **Get a cluster:** run OpenShift Local with `crc start`, or a free kind cluster with `kind create cluster`.
- **Read a node:** run `oc describe node` and find Capacity, Allocatable, Conditions, Taints and Allocated resources.
- **Fill it up:** deploy an app requesting 1 GiB per pod and scale it until a pod goes Pending, then read the event.
- **Compare:** run `oc adm top node` and see how low real usage is next to the requested total.

---

## 12. Key Takeaways

- A node is an RHCOS machine with a kubelet and CRI-O, described by a Node object in the API.
- Roles are labels; control plane nodes are tainted, and infra nodes keep platform pods off app workers.
- The scheduler compares requests with allocatable, never with real usage.
- Put lasting labels and taints in MachineSets; new nodes join through Machines, Ignition and approved CSRs.
- oc describe node, oc adm top node and oc adm node-logs answer most node questions.
- Next up is **Node maintenance**, which shows how to take a node out of service safely for repairs, reboots and firmware work.
