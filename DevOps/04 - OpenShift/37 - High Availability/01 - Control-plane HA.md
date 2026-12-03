# Control-plane HA

*OpenShift › High Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-control-plane-ha

Yuvan was a platform engineer at a logistics company in Chennai. The company's delivery app, used by about 2,400 riders across Tamil Nadu, ran on an OpenShift cluster on VMware vSphere in the company's own data centre. The cluster had three control plane VMs and twelve workers, exactly as the install guide recommended, so everyone assumed the control plane was highly available.

One Tuesday at 11:20 AM an ESXi host lost power after a faulty PDU tripped. All three control plane VMs had been placed on that same host. The riders' app kept running on the workers, but nothing could change: no deployments, no scaling, and when two worker nodes rebooted, 38 pods were never rescheduled. The `oc` command just timed out. It took 50 minutes to bring the host back. Three control plane nodes had given the team three copies, but not three failure domains, and Yuvan wanted to understand exactly what real control plane HA needed.

![Map of this topic. A black header node, Control-plane HA, points to six parts: what HA means, three separate nodes. What runs where, the API, controllers and etcd. Checking a cluster, oc commands that prove it. Surviving a failure, quorum and leases. Spread and replace, zones and machine sets. Interview questions, what they ask.](../images/openshift-control-plane-ha/1796029613846-358619556.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Control-plane HA Means

> 💡 **In one line**
> 
> Control-plane HA means running the OpenShift API servers, controllers, scheduler and etcd on three control plane nodes in separate failure domains, behind a load balancer, so the cluster can still be managed and can still heal itself when any one of those nodes fails.

Worker nodes run your applications, but the control plane decides where pods go, restarts failed ones, stores every object in etcd and answers every `oc` command. If the control plane is down, running pods usually keep serving traffic for a while, as Yuvan saw. What stops is everything that needs a decision.

A standard OpenShift cluster has three control plane nodes. You can check which shape your cluster has from the `Infrastructure` object: `HighlyAvailable` for three nodes, `SingleReplica` for single node OpenShift, and `External` for hosted control planes, where the control plane runs as pods on another cluster.

> Three control plane nodes on one host is one control plane node with extra steps.

---

## 2. What Runs on Each Control Plane Node

Not every component achieves HA the same way. This is the part interviewers love, because it shows whether you understand the mechanism or only the node count.

| Component | How it runs | How it stays available |
|---|---|---|
| kube-apiserver | Static pod on every control plane node | Active on all three, behind the API load balancer |
| openshift-apiserver and oauth-apiserver | Pods spread across the control plane nodes | Active on all three, reached through services |
| etcd | Static pod on every control plane node | Raft quorum: needs a majority, 2 of 3, to accept writes |
| kube-controller-manager | Static pod on every control plane node | One leader at a time, chosen by a Lease object |
| kube-scheduler | Static pod on every control plane node | One leader at a time, chosen by a Lease object |
| Cluster operators | Deployments in openshift-* namespaces | Leader election, and they repair the components above |

So there are three patterns at once: **active-active** for the API servers, **quorum** for etcd, and **active-passive with leader election** for controllers. Each one tolerates the loss of one node out of three, and none tolerates the loss of two.

---

## 3. How a Request Survives a Node Failure

![Control plane request flow in two rows. Top row: oc, kubelets and operators call the API. The API load balancer, highlighted in yellow, serves the api and api-int names on port 6443. It sends traffic to three API servers that are all active. Bottom row: etcd on three nodes, highlighted in yellow, where writes need 2 of 3 members. Controllers and the scheduler each have one leader. The black final node says the cluster keeps working with one node lost.](../images/openshift-control-plane-ha/1796029615088-270419965.png)

*Every client reaches the API through the load balancer. etcd and leader election keep state and decisions consistent.*

- **API load balancer:** serves `api.<cluster>.<domain>` for users and `api-int` for nodes, both on port 6443. It health checks each API server on `/readyz` and stops sending traffic to a failed one.
- **etcd:** every write goes to the Raft leader and is committed only when a majority of members have it. With three members, two are enough.
- **Leases:** the active controller manager renews its Lease every few seconds. If it stops renewing, another instance takes over.

---

## 4. Checking HA on a Live Cluster

Yuvan wrote a short script to check the control plane shape after the incident. Run it with a cluster admin login.

```bash
#!/usr/bin/env bash
set -euo pipefail
echo "Topology: $(oc get infrastructure cluster -o jsonpath='{.status.controlPlaneTopology}')"
oc get nodes -l node-role.kubernetes.io/control-plane
oc get co etcd kube-apiserver kube-controller-manager kube-scheduler
oc get pods -n openshift-kube-apiserver -l app=openshift-kube-apiserver \
  -o custom-columns=POD:.metadata.name,NODE:.spec.nodeName,PHASE:.status.phase
oc get lease kube-controller-manager -n kube-system
```

*check-control-plane.sh: topology, control plane nodes, the four core operators, API server pods per node, and the current controller manager leader.*

On an OpenShift 4.20 cluster the output looks like this; names, versions and ages will differ.

```plaintext
Topology: HighlyAvailable
NAME       STATUS   ROLES                  AGE    VERSION
chn-cp-0   Ready    control-plane,master   212d   v1.33.5
chn-cp-1   Ready    control-plane,master   212d   v1.33.5
chn-cp-2   Ready    control-plane,master   212d   v1.33.5
NAME                      VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
etcd                      4.20.8    True        False         False      9d
kube-apiserver            4.20.8    True        False         False      9d
kube-controller-manager   4.20.8    True        False         False      9d
kube-scheduler            4.20.8    True        False         False      9d
POD                       NODE       PHASE
kube-apiserver-chn-cp-0   chn-cp-0   Running
kube-apiserver-chn-cp-1   chn-cp-1   Running
kube-apiserver-chn-cp-2   chn-cp-2   Running
NAME                      HOLDER                                          AGE
kube-controller-manager   chn-cp-1_6b0e2f9a-41c7-4d2e-9a58-0c3e7d1f2b84   212d
```

Three Ready control plane nodes, four Available operators, one API server pod per node, and a controller manager leader on `chn-cp-1`. The holder is the node name plus a random ID, so after a failover you can see the leader move.

#### Checking etcd health

```bash
oc rsh -n openshift-etcd -c etcdctl etcd-chn-cp-0
etcdctl endpoint health --cluster
```

*Opens a shell in the etcdctl container of one etcd pod, then checks every member.*

```plaintext
https://10.20.4.11:2379 is healthy: successfully committed proposal: took = 8.912ms
https://10.20.4.12:2379 is healthy: successfully committed proposal: took = 9.407ms
https://10.20.4.13:2379 is healthy: successfully committed proposal: took = 11.236ms
```

---

## 5. What One Failure Looks Like

Here is what happens inside the cluster when one control plane node fails, assuming the three nodes are in separate failure domains.

![Sequence when one control plane node fails, in two rows. Top row: cp-1 fails because its host or VM goes down. The load balancer health check drops cp-1. etcd keeps quorum with 2 of 3 members, highlighted in yellow. Bottom row: leases move and a new controller leader takes over, highlighted in yellow. The API keeps serving and deploys still work. Finally, in black, cp-1 is replaced and the cluster is back to 3 nodes.](../images/openshift-control-plane-ha/1796029616471-810154058.png)

*Losing one node is a degraded state, not an outage. The goal is to get back to three before a second failure.*

| Control plane nodes healthy | etcd | API and controllers | What you should do |
|---|---|---|---|
| 3 of 3 | Quorum, tolerates 1 failure | Fully working | Normal operations |
| 2 of 3 | Quorum, tolerates 0 more failures | Working, alerts firing | Replace the node now, freeze risky changes |
| 1 of 3 | Quorum lost, no writes | API cannot change anything | Restore nodes or follow the quorum recovery procedure |

Alerts such as `etcdMembersDown`, `etcdInsufficientMembers` and `KubeAPIDown` tell you which row you are in. The dangerous row is the middle one, because everything looks fine to users while you have no safety margin left.

---

## 6. Spreading Across Failure Domains

Three nodes only help if one event cannot take out two of them. The failure domain depends on where the cluster runs.

| Platform | Failure domain | How to spread the control plane |
|---|---|---|
| AWS, Azure, GCP | Availability zone | List three zones for the controlPlane pool in install-config.yaml |
| VMware vSphere | ESXi host, cluster or datastore | DRS anti-affinity rules, or vSphere failure domains at install |
| Bare metal | Rack, power feed, top of rack switch | Put each node in a different rack with separate power |
| Hosted control planes | Nodes and zones of the hosting cluster | Set controllerAvailabilityPolicy to HighlyAvailable |

For the company's second cluster, planned on AWS in Mumbai, the spread is declared up front in `install-config.yaml`.

```yaml
controlPlane:
  name: master
  replicas: 3
  platform:
    aws:
      type: m6i.xlarge
      zones:
        - ap-south-1a
        - ap-south-1b
        - ap-south-1c
compute:
  - name: worker
    replicas: 3
    platform:
      aws:
        type: m6i.2xlarge
        zones:
          - ap-south-1a
          - ap-south-1b
          - ap-south-1c
```

*Part of install-config.yaml: one control plane node in each of the three Mumbai availability zones, and workers spread the same way.*

Spreading across zones adds a little network latency between etcd members. Within one cloud region that is fine. Stretching control plane nodes across distant data centres is not, because etcd is sensitive to latency and a slow link can cause leader elections.

---

## 7. Replacing Nodes and Doing Maintenance Safely

On AWS, Azure, GCP, vSphere, Nutanix and OpenStack, a **ControlPlaneMachineSet** manages the control plane machines. If a control plane machine is deleted or fails its health checks and is removed, the machine set creates a replacement and the etcd operator adds the new member.

```bash
oc get controlplanemachineset cluster -n openshift-machine-api
```

*Shows whether the control plane machine set is Active and how many machines are ready.*

```plaintext
NAME      DESIRED   CURRENT   READY   UPDATED   UNAVAILABLE   STATE    AGE
cluster   3         3         3       3                       Active   212d
```

On platforms without it, such as bare metal, replacing a control plane node is a documented manual procedure. Practise it on a test cluster before you need it.

Maintenance is where many teams lose quorum by accident. OpenShift protects you in two ways. The Machine Config Operator updates control plane nodes one at a time. And small guard pods for etcd and the API server have PodDisruptionBudgets, so a drain that would take a second member down is blocked. The weak spot is outside OpenShift: a VMware admin rebooting two VMs, or a power maintenance on two racks the same night.

---

## 8. Yuvan's Fix, Done Properly

1. **Map the real placement:** vCenter showed all three control plane VMs on host esx-07 and two of them on the same datastore.
2. **Separate the hosts:** a DRS VM to VM anti-affinity rule now keeps the three control plane VMs on different ESXi hosts.
3. **Separate the storage:** each control plane VM moved to its own datastore with fast disks for etcd.
4. **Agree on maintenance:** the VMware team now changes only one control plane VM at a time, with a check that etcd is healthy before the next one.
5. **Alert on the middle row:** etcdMembersDown pages the on call engineer even when users see nothing.
6. **Test it:** in a planned window Yuvan powered off chn-cp-1. `oc` kept working, the controller manager lease moved to chn-cp-2 in seconds, and a test deployment rolled out normally.

Two months later another ESXi host failed during a busy evening. It took one control plane VM and two workers with it. The riders noticed nothing, pods were rescheduled within a few minutes, and the VM was back on another host before the on call engineer had finished reading the alert.

> 💡 **What changed**
> 
> The cluster had three control plane nodes both times. What changed was that no single host, datastore or maintenance task could take out two of them at once. HA is a property of where the nodes live, not just how many there are.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: three nodes need three separate failure domains to be highly available.
- Reality: running pods usually keep serving when the control plane is down; only changes and healing stop.
- Reality: an odd number of etcd members is what keeps quorum math useful.
- Reality: the API load balancer is part of the control plane and needs its own redundancy.

**❌ Cons**

- Myth: three control plane nodes are highly available wherever they are placed.
- Myth: if the control plane fails, every application goes down at once.
- Myth: adding a fourth control plane node always gives more safety.
- Myth: the load balancer in front of the API is just a networking detail.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| All control plane VMs on one host | One host failure takes the whole control plane | Use anti-affinity rules or separate zones |
| Rebooting two control plane nodes together | etcd loses quorum and the API stops accepting changes | One node at a time, check etcd health in between |
| A single load balancer VM for the API | The load balancer becomes the single point of failure | Use a redundant pair or a cloud load balancer |
| Slow shared disks for etcd | Slow commits cause leader elections and API errors | Fast dedicated disks, check etcd latency |
| Ignoring a 2 of 3 state | A second failure turns a warning into an outage | Treat one lost node as urgent work |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why three control plane nodes? | etcd quorum needs a majority; three tolerates one failure with the fewest nodes |
| How does each component stay available? | API servers active-active behind a load balancer, etcd quorum, controllers and scheduler by leader election |
| What happens to apps if the control plane is down? | Running pods usually keep serving; no scheduling, scaling, deploys or self healing |
| Two of three control plane nodes are down. What now? | etcd has lost quorum; restore nodes or follow the documented quorum restore procedure |
| How do you spread the control plane? | Zones in install-config on cloud, anti-affinity on vSphere, racks and power on bare metal |

#### A weak answer and a strong one

> OpenShift is highly available because it has three master nodes.

> The API servers run active on all three nodes behind the api and api-int load balancer, etcd needs 2 of 3 members for quorum, and the controller manager and scheduler use leader election through Lease objects. Three nodes only help in three failure domains. We once lost all three to a single ESXi host, so we added anti-affinity rules and alerts on etcdMembersDown, and proved it by powering off one node.

The strong answer explains each mechanism, admits the placement lesson, and ends with a test that proves the design works.

---

## 11. Try This Today

You can see control plane HA for free on a laptop with Docker, using kind with three control plane nodes. kind puts a small load balancer container in front of the API servers, just like a real HA cluster.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: control-plane
  - role: control-plane
  - role: worker
```

*ha.yaml: three control plane nodes and one worker.*

- **Create it:** `kind create cluster --name ha --config ha.yaml`, then `kubectl get nodes`.
- **Find the leader:** `kubectl get lease kube-controller-manager -n kube-system` and note the holder.
- **Break one node:** `docker stop ha-control-plane2`. Run `kubectl get nodes` again; the API still answers.
- **Break a second:** stop another control plane container and watch the API stop accepting changes because etcd lost quorum. Start both again; if kind does not recover cleanly, delete the cluster with `kind delete cluster --name ha` and create it again.

---

## 12. Key Takeaways

- Control plane HA means three control plane nodes in three separate failure domains behind a redundant API load balancer.
- API servers are active-active, etcd uses a 2 of 3 quorum, and controllers and the scheduler use leader election.
- Losing one node is degraded but working; losing two stops all changes to the cluster.
- ControlPlaneMachineSet replaces failed control plane machines on supported platforms.
- Most real control plane outages come from placement and maintenance, not from OpenShift itself.
- Next up is **Worker HA**, which looks at how worker nodes, machine health checks and pod rescheduling keep your applications running when a worker fails.
