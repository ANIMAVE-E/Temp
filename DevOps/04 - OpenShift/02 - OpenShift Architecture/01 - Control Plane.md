# Control Plane

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-control-plane

Vanya ran the OpenShift platform for a general insurance company in Pune. The cluster lived in the company's own data centre on VMware vSphere: three control plane VMs, 14 workers and about 600 pods. The quote engine, the claims portal and a nightly renewal batch all ran on it. For two years nobody thought much about the three control plane machines. They were simply "the masters".

On a Tuesday at 11:05 AM, the storage team started a firmware upgrade on one datastore. Two of the three control plane VMs lived on it, and both froze. Every `oc` command started hanging and then failing. The quote engine kept answering customers, but when lunch time traffic tripled, the autoscaler could not add a single pod. Response times went from 300 ms to 4 seconds, about 1,900 quotes were abandoned, and a hotfix deploy sat stuck for 52 minutes.

The apps were fine and the workers were fine. What failed was the part of the cluster that makes decisions, the **control plane**. Vanya had to learn quickly what lives there, why three is the magic number and why two VMs on one datastore was a hidden single point of failure.

![Map of this topic. A black header node called Control Plane points to six parts. What it is, the brain of the cluster. The components: API, etcd and scheduler. Seeing it with oc: nodes and static pods. When it breaks: quorum and what still runs. Cluster layouts: standard, compact and hosted. And interview questions, what they really ask, shown in grey.](../images/openshift-control-plane/1796033350238-880945969.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Control Plane Actually Is

> 💡 **In one line**
> 
> The control plane is the set of components that store the cluster's desired state, decide where every pod runs and keep pushing the real cluster towards that desired state, while the worker nodes do the actual work of running your containers.

Think of an OpenShift cluster as a delivery company. The workers are the riders on the road. The control plane is the dispatch office: it takes every order, writes it in the register, decides which rider gets it and keeps checking that each order is actually delivered. If the office goes quiet, riders finish their current trips, but nobody gets a new order.

In a standard OpenShift 4 cluster, the control plane runs on three dedicated machines. Node labels and the `master` MachineConfigPool still call them *masters*. Each machine runs Red Hat Enterprise Linux CoreOS, and Red Hat lists a minimum of 4 vCPU, 16 GB RAM and 100 GB of disk for each.

---

## 2. The Components and Their Jobs

OpenShift keeps the four core Kubernetes components and adds a few of its own.

| Component | Namespace | Runs as | Job |
|---|---|---|---|
| kube-apiserver | openshift-kube-apiserver | Static pod | Front door for every request, port 6443 |
| etcd | openshift-etcd | Static pod | Key value store holding all cluster state, ports 2379 and 2380 |
| kube-scheduler | openshift-kube-scheduler | Static pod | Chooses a node for each new pod |
| kube-controller-manager | openshift-kube-controller-manager | Static pod | Runs loops for Deployments, ReplicaSets, nodes, Jobs |
| openshift-apiserver | openshift-apiserver | Pods on control plane nodes | Serves Routes, BuildConfigs, ImageStreams, Projects |
| oauth-apiserver | openshift-oauth-apiserver | Pods on control plane nodes | Serves users, groups and OAuth tokens |
| openshift-controller-manager | openshift-controller-manager | Pods on control plane nodes | Builds, image triggers, service account tokens |

A **static pod** is started straight from a manifest file on the node by the kubelet, not by the scheduler. That is how the API server can start before there is an API server to ask. Cluster operators such as `kube-apiserver` and `etcd` write those manifests and roll out new revisions one node at a time, so you never edit them by hand.

---

## 3. How the Pieces Work Together

Every component talks only to the API server, and only the API server talks to etcd. That single rule explains most of the control plane.

![How control plane components connect. On top, clients such as oc, the web console and kubelets send every request to the API servers, shown in black: kube, openshift and oauth. Cluster operators, shown in grey, also talk to the API servers to keep components configured. The API servers then connect to three parts: etcd in yellow, three members that store all state; the scheduler, which picks a node per pod; and the controller managers, kube and openshift, which fix drift.](../images/openshift-control-plane/1796033351924-772136544.png)

*Nothing reaches etcd except through the API server.*

Here is what happens when Vanya runs `oc scale deployment/quote-engine --replicas=12`:

1. The API server checks Vanya's login and RBAC rights, then saves the new replica count in etcd.
2. The Deployment controller in kube-controller-manager sees the change through a watch and updates the ReplicaSet.
3. The ReplicaSet controller notices it wants 12 pods but has 8, so it creates 4 pod objects with no node yet.
4. The scheduler sees 4 unscheduled pods, scores the workers and writes a node name into each pod.
5. The kubelet on each chosen worker sees a pod assigned to it and asks CRI-O to start the containers.
6. The kubelet reports the pod status back to the API server, which saves it in etcd.

No component calls another directly. Each one watches the API server and acts on the difference between wanted and actual state. This **reconcile loop** is why the cluster heals itself.

---

## 4. Seeing the Control Plane With oc

These commands need cluster admin rights. The outputs below are from an OpenShift 4.18 cluster on vSphere; your names, ages and versions will differ.

#### Which nodes are control plane nodes?

```bash
oc get nodes -l node-role.kubernetes.io/master
```

```plaintext
NAME                  STATUS   ROLES                  AGE    VERSION
prod-7xk2p-master-0   Ready    control-plane,master   211d   v1.31.6
prod-7xk2p-master-1   Ready    control-plane,master   211d   v1.31.6
prod-7xk2p-master-2   Ready    control-plane,master   211d   v1.31.6
```

They also carry the taint `node-role.kubernetes.io/master:NoSchedule`, which keeps ordinary application pods away from etcd and the API server.

#### Where do the static pods come from?

```bash
oc debug node/prod-7xk2p-master-0 -- chroot /host ls /etc/kubernetes/manifests
```

*`oc debug node` starts a privileged pod on that node, and `chroot /host` lets you use the node's own files.*

```plaintext
Starting pod/prod-7xk2p-master-0-debug-4kz9q ...
To use host binaries, run `chroot /host`
etcd-pod.yaml
kube-apiserver-pod.yaml
kube-controller-manager-pod.yaml
kube-scheduler-pod.yaml

Removing debug pod ...
```

#### Are the control plane operators healthy?

Vanya now keeps a small script for the first minute of any incident:

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "== control plane nodes"
oc get nodes -l node-role.kubernetes.io/master

echo "== API to etcd"
oc get --raw '/readyz/etcd'
echo

echo "== control plane operators"
oc get clusteroperators authentication etcd kube-apiserver \
  kube-controller-manager kube-scheduler openshift-apiserver
```

*`/readyz/etcd` asks the API server whether it can reach etcd. Cluster operators report the health of each component.*

```plaintext
== control plane nodes
NAME                  STATUS   ROLES                  AGE    VERSION
prod-7xk2p-master-0   Ready    control-plane,master   211d   v1.31.6
prod-7xk2p-master-1   Ready    control-plane,master   211d   v1.31.6
prod-7xk2p-master-2   Ready    control-plane,master   211d   v1.31.6
== API to etcd
ok
== control plane operators
NAME                      VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
authentication            4.18.21   True        False         False      3h12m
etcd                      4.18.21   True        False         False      211d
kube-apiserver            4.18.21   True        False         False      211d
kube-controller-manager   4.18.21   True        False         False      211d
kube-scheduler            4.18.21   True        False         False      211d
openshift-apiserver       4.18.21   True        False         False      3h12m
```

---

## 5. When the Control Plane Breaks

etcd uses the Raft protocol. A write counts only when a majority of members, the **quorum**, has saved it. The API server also reads through etcd's consensus, so without quorum it can neither read nor write.

| etcd members | Quorum needed | Failures it survives |
|---|---|---|
| 1 | 1 | 0 |
| 3 | 2 | 1 |
| 4 | 3 | 1 |
| 5 | 3 | 2 |

Three members survive one failure. Vanya lost two at once, so etcd had one member left and no quorum. During the outage, the one API server still running answered like this:

```bash
oc get pods -n quotes
```

```plaintext
Error from server: etcdserver: request timed out
```

![Failure flow in two rows. Top row: the datastore pauses and two control plane VMs freeze; etcd loses quorum with one of three members left, in yellow; API calls time out, no reads and no writes, in yellow. Bottom row: no new pods, so no scaling and no deploys; running pods keep serving traffic; and finally the nodes return and quorum and the API recover, shown in black.](../images/openshift-control-plane/1796033352843-656284874.png)

*Losing quorum freezes decisions, not the pods that are already running.*

| Keeps working without the control plane | Stops working |
|---|---|
| Running pods and their containers | New deployments, scaling, autoscaling |
| Service traffic already programmed on nodes | Rescheduling pods from a failed worker |
| Kubelet restarting a crashed container locally | oc, the web console and new logins |
| Routes already loaded in the router | New Routes, certificate rotation, builds |

> **Note**
> 
> The control plane is not in your request path. A customer's HTTP call goes through the router to a pod and never touches etcd. That is why the quote engine stayed up until traffic grew and the cluster needed to make a decision.

---

## 6. Control Plane Layouts

| Layout | Control plane | Good for |
|---|---|---|
| Standard | 3 dedicated nodes, workers separate | Most production clusters |
| Compact | 3 nodes that are both control plane and workers | Small sites, labs, low budgets |
| Single Node OpenShift | Everything on 1 node, no high availability | Edge sites, shops, factory floors |
| Hosted control planes | Control plane runs as pods in a management cluster | Many clusters, ROSA with HCP |

With hosted control planes, the API server and etcd of your cluster run as pods inside another OpenShift cluster, and your own cluster has only workers. On ROSA with HCP, Red Hat runs that control plane in its own AWS account, so you never see those machines at all.

---

## 7. Vanya's Outage, Replayed Properly

After the incident, Vanya worked through this list with the storage and VMware teams.

1. **Spread the machines:** move the three control plane VMs to three different datastores and hosts, and add a vSphere anti affinity rule so they never share a host again.
2. **Ask before storage work:** every datastore change now needs a check of which control plane VMs live on it.
3. **Back up etcd daily:** run the documented `cluster-backup.sh` script on a control plane node and copy the result off the cluster.
4. **Alert early:** watch the `etcd` cluster operator and the etcd alerts in the console, so one lost member pages someone before a second one goes.
5. **Check in the first minute:** run the control plane script above before touching anything else.
6. **Design it in:** build the next cluster with three vSphere failure domains from day one.

This `install-config.yaml` excerpt puts each control plane machine of the next cluster in its own failure domain, with its own compute cluster and datastore.

```yaml
controlPlane:
  name: master
  replicas: 3
  platform:
    vsphere:
      zones:
        - pune-a
        - pune-b
        - pune-c
      cpus: 8
      coresPerSocket: 4
      memoryMB: 32768
      osDisk:
        diskSizeGB: 120
platform:
  vsphere:
    failureDomains:
      - name: pune-a
        region: pune
        zone: hall-a
        server: vcenter.example.in
        topology:
          datacenter: PuneDC
          computeCluster: /PuneDC/host/cluster-a
          datastore: /PuneDC/datastore/ds-a
          networks:
            - ocp-prod
      - name: pune-b
        region: pune
        zone: hall-b
        server: vcenter.example.in
        topology:
          datacenter: PuneDC
          computeCluster: /PuneDC/host/cluster-b
          datastore: /PuneDC/datastore/ds-b
          networks:
            - ocp-prod
      - name: pune-c
        region: pune
        zone: hall-c
        server: vcenter.example.in
        topology:
          datacenter: PuneDC
          computeCluster: /PuneDC/host/cluster-c
          datastore: /PuneDC/datastore/ds-c
          networks:
            - ocp-prod
```

*An excerpt only. A full install config also needs the base domain, networking, the vCenter credentials and a pull secret.*

Three months later the storage team patched a datastore again. One control plane VM paused for eight minutes. The `etcd` operator showed *Degraded*, an alert fired, and nothing else happened. The autoscaler kept adding quote engine pods through the lunch peak.

> 💡 **What changed**
> 
> Not the software and not the size of the machines. Vanya stopped treating the three control plane nodes as three copies of one thing and started treating them as a quorum that must never share a failure. Two out of three is the whole game.

---

## 8. Common Myths

**✅ Pros**

- Reality: running apps keep serving when the control plane is down; only changes stop.
- Reality: three healthy members survive one failure, and four survive no more than three do.
- Reality: cluster operators manage the control plane pods, so hand edits get reverted or break things.
- Reality: three VMs on one host or datastore fail together, so placement matters as much as count.

**❌ Cons**

- Myth: if the control plane goes down, every application goes down with it.
- Myth: more etcd members always means more safety, so four is better than three.
- Myth: you tune the control plane by editing its static pod manifests directly.
- Myth: three control plane VMs are automatically highly available.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Placing control plane VMs on one host or datastore | One hardware fault removes quorum | Spread them across hosts, datastores or zones |
| Running apps on control plane nodes in a big cluster | Apps compete with etcd for CPU and disk | Keep the NoSchedule taint and use workers |
| Editing static pod manifests by hand | Operators overwrite them or the pod fails | Change config through the operator's custom resources |
| Skipping etcd backups | No way to rebuild the cluster after etcd data loss | Run cluster-backup.sh daily and store it off cluster |
| Rebooting two control plane nodes together | Quorum is lost and the API freezes | Restart them one at a time and check etcd in between |

---

## 10. Interview Questions on This Topic

Control plane questions show whether you understand how the cluster thinks, so they come up often.

| Question | What a strong answer includes |
|---|---|
| What runs on the control plane? | API server, etcd, scheduler, controller manager, plus OpenShift API, OAuth API and controller manager |
| Why three control plane nodes? | etcd quorum: three tolerate one failure, even numbers add no tolerance |
| What happens if the control plane is down? | Running pods continue, no scheduling, scaling or deploys, oc fails |
| What is a static pod? | Started by the kubelet from /etc/kubernetes/manifests, managed by operators |
| What are hosted control planes? | Control plane as pods in a management cluster, used by ROSA with HCP |

#### A weak answer and a strong one

> The control plane is the master node. It manages the worker nodes and runs the API.

> The control plane is three nodes running the API server, etcd, the scheduler and the controller managers, plus OpenShift's own API servers. Only the API server talks to etcd, and every other component watches it and reconciles. We had two control plane VMs on one datastore, lost etcd quorum for 52 minutes and could not scale, even though running apps stayed up. We now spread them across failure domains and back up etcd daily.

The strong answer names the real components, explains why three matters and ends with a real failure and its fix.

---

## 11. Try This Today

You can explore a real control plane for free on your laptop. Plan for about 45 minutes.

- **OpenShift Local:** install it with a free Red Hat developer account, then run `crc setup` and `crc start`. It needs about 4 vCPU and 11 GB of RAM.
- **Log in as admin:** run `crc console --credentials` to see the kubeadmin login, then use that `oc login` command.
- **Explore:** run `oc get nodes`, `oc get clusteroperators` and `oc get pods -n openshift-etcd`, and list the static pod manifests with `oc debug node`.
- **Smaller option:** with kind, run `kind create cluster` and then `kubectl get pods -n kube-system` to see etcd, the API server, the scheduler and the controller manager as plain Kubernetes pods.

---

## 12. Key Takeaways

- The control plane stores desired state and makes every decision; workers run the containers.
- OpenShift runs kube-apiserver, etcd, the scheduler and kube-controller-manager as static pods, plus its own API servers and controller manager.
- Only the API server talks to etcd, and every other component watches it and reconciles.
- Three etcd members survive one failure; losing two freezes the API, but running pods keep serving.
- Spread control plane machines across hosts, datastores or zones, and back up etcd regularly.
- Next up is **Worker Nodes**, which looks at the machines that run your pods and how they join and report to this control plane.
