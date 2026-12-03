# Control-plane nodes

*OpenShift › Machine Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-control-plane-nodes

Saanvi was a platform engineer at a payments company in Chennai. Their OpenShift cluster on AWS had started with 12 workers and three m5.xlarge control plane nodes, each with 4 vCPU, 16 GiB of memory and a 120 GiB gp2 disk. Two years later it had 90 workers and about 3,500 pods, and nobody had touched the control plane since installation day.

On the last working day of the month, when salary credits pushed traffic to its peak, simple `oc get pods` commands started taking 20 seconds. Deployments hung halfway. Alerts fired for *etcdHighFsyncDurations* and *etcdHighNumberOfLeaderChanges*, with nine leader elections in one hour. Saanvi also found that a developer had set the control plane nodes as schedulable months earlier "to use spare capacity", and 40 application pods were running next to etcd.

Nothing was broken in the apps. The brain of the cluster was overloaded. This lesson is what Saanvi learned while fixing it.

![Map of this topic. A black header node reads Control-plane nodes and points to six parts in a dashed box. Top row: what they are, the brain of the cluster, and etcd health, quorum, fsync and backups, both in yellow. Middle row: what runs there, API server, etcd and scheduler, and resizing safely with the ControlPlaneMachineSet. Bottom row: labels and taints, master pool and scheduling, and interview questions in grey, what they really ask.](../images/openshift-control-plane-nodes/1796030321392-192631246.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Control-plane Nodes Are

> 💡 **In one line**
> 
> Control-plane nodes are the machines that run the Kubernetes and OpenShift API servers, etcd, the scheduler and the controllers, so every change to the cluster passes through them and every object is stored on them.

A standard highly available OpenShift cluster has **three** control plane nodes. You will still see them called *masters* in labels, MachineConfigPool names and older docs. They run RHCOS, like workers, but the cluster treats them very differently: they are tainted so ordinary pods stay away, they have their own MachineConfigPool, and on supported platforms they are managed by a **ControlPlaneMachineSet** instead of a normal MachineSet.

Two other layouts exist. A **compact cluster** has three nodes that act as both control plane and workers. **Single Node OpenShift** puts everything on one machine for edge sites. With **hosted control planes**, the control plane runs as pods on a separate management cluster and the hosted cluster has no control plane nodes of its own.

---

## 2. What Runs on Them

![Request path from top to bottom: oc, controllers and kubelets send every request in the cluster to the API load balancer on the api cluster domain, port 6443. The load balancer forwards to kube-apiserver, one static pod per node, in yellow. The API server serves the scheduler and controllers, which watch the API and act on changes, and it stores everything in etcd with 3 members on port 2379, shown in black.](../images/openshift-control-plane-nodes/1796030322842-12801034.png)

*Every oc command, every controller loop and every kubelet heartbeat ends up as reads and writes on etcd.*

| Component | Namespace | What it does |
|---|---|---|
| etcd | openshift-etcd | Key value store holding every cluster object |
| kube-apiserver | openshift-kube-apiserver | Front door for all Kubernetes API calls |
| kube-controller-manager | openshift-kube-controller-manager | Runs controllers for Deployments, nodes and more |
| kube-scheduler | openshift-kube-scheduler | Chooses a node for each new pod |
| openshift-apiserver | openshift-apiserver | Serves OpenShift APIs such as Routes and BuildConfigs |
| oauth-openshift | openshift-authentication | Handles logins and issues OAuth tokens |

The first four run as **static pods**. Their manifests live under `/etc/kubernetes/manifests` on each control plane node, and the kubelet starts them directly. Operators such as the cluster-etcd-operator and kube-apiserver-operator write those manifests and roll new revisions one node at a time. You never edit them by hand.

---

## 3. Labels, Taints and the Master Pool

The outputs below are from an OpenShift 4.20 cluster on AWS in ap-south-1; your names and versions will differ.

```bash
oc get nodes -l node-role.kubernetes.io/master
oc describe node ip-10-0-11-58.ap-south-1.compute.internal | grep Taints
```

```plaintext
NAME                                         STATUS   ROLES                  AGE    VERSION
ip-10-0-11-58.ap-south-1.compute.internal    Ready    control-plane,master   712d   v1.33.5
ip-10-0-46-203.ap-south-1.compute.internal   Ready    control-plane,master   712d   v1.33.5
ip-10-0-90-17.ap-south-1.compute.internal    Ready    control-plane,master   712d   v1.33.5
Taints:             node-role.kubernetes.io/master:NoSchedule
```

The `node-role.kubernetes.io/master:NoSchedule` taint keeps application pods off. Platform pods that must run there, like etcd and the API server, tolerate it. OS changes for these nodes come through the **master** MachineConfigPool, which updates one node at a time so etcd never loses more than one member.

#### The setting Saanvi found

```bash
oc get schedulers.config.openshift.io cluster -o jsonpath='{.spec.mastersSchedulable}{"\n"}'
```

*This cluster wide flag removes the master taint and adds the worker role to control plane nodes.*

```plaintext
true
```

`mastersSchedulable: true` is correct for compact three node clusters, where there are no other workers. On a cluster with 90 workers it only lets apps compete with etcd for CPU, memory and disk.

---

## 4. etcd: Quorum, Health and Backups

etcd uses the Raft protocol. A write succeeds only when a majority of members, called the **quorum**, has saved it to disk. That is why the count is three and why disk speed matters so much.

| etcd members | Quorum needed | Failures tolerated |
|---|---|---|
| 1 | 1 | 0 |
| 3 | 2 | 1 |
| 4 | 3 | 1 |
| 5 | 3 | 2 |

Four members tolerate no more failures than three and add one more disk to every write, which is why even numbers are a poor choice.

#### Checking health

```bash
oc get etcd -o=jsonpath='{range .items[0].status.conditions[?(@.type=="EtcdMembersAvailable")]}{.message}{"\n"}{end}'
oc exec -n openshift-etcd etcd-ip-10-0-11-58.ap-south-1.compute.internal -c etcdctl -- etcdctl endpoint status --cluster -w table
```

*The first command asks the etcd operator. The second asks etcd itself, using the etcdctl container in the etcd pod.*

```plaintext
3 members are available
+--------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
|         ENDPOINT         |        ID        | VERSION | DB SIZE | IS LEADER | IS LEARNER | RAFT TERM | RAFT INDEX | RAFT APPLIED INDEX | ERRORS |
+--------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
|  https://10.0.11.58:2379 | 4a1c7e2b9d03f6a8 |  3.5.21 |  2.1 GB |     false |      false |       118 |  918273645 |          918273645 |        |
| https://10.0.46.203:2379 | 8e5f0b3c1a7d2946 |  3.5.21 |  2.1 GB |      true |      false |       118 |  918273645 |          918273645 |        |
|  https://10.0.90.17:2379 | c27d9a4e6b18f053 |  3.5.21 |  2.1 GB |     false |      false |       118 |  918273646 |          918273646 |        |
+--------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
```

A rising RAFT TERM means leader elections. In Saanvi's cluster the term jumped every few minutes during the peak. The root cause showed up in this Prometheus query in the console under Observe, Metrics:

```plaintext
histogram_quantile(0.99, rate(etcd_disk_wal_fsync_duration_seconds_bucket[5m]))
```

*p99 time for etcd to flush its write ahead log to disk. Keep it under about 10 ms.*

It read 48 ms. The gp2 disks had used up their burst credits, and with 40 app pods writing logs on the same disks, etcd waited on every write.

#### Backing up etcd

```bash
oc debug --as-root node/ip-10-0-11-58.ap-south-1.compute.internal
chroot /host
/usr/local/bin/cluster-backup.sh /home/core/assets/backup
```

*The script ships on every control plane node. It saves an etcd snapshot plus the static pod resources needed for a restore.*

```plaintext
found latest kube-apiserver: /etc/kubernetes/static-pod-resources/kube-apiserver-pod-31
found latest kube-controller-manager: /etc/kubernetes/static-pod-resources/kube-controller-manager-pod-14
found latest kube-scheduler: /etc/kubernetes/static-pod-resources/kube-scheduler-pod-12
found latest etcd: /etc/kubernetes/static-pod-resources/etcd-pod-9
Snapshot saved at /home/core/assets/backup/snapshot_2026-11-27_183015.db
snapshot db and kube resources are successfully saved to /home/core/assets/backup
```

> **Note**
> 
> Copy the backup off the node right away. A backup that lives only on the control plane node you might lose is not much of a backup.

---

## 5. Sizing and Resizing With the ControlPlaneMachineSet

Control plane size should follow cluster size. Red Hat's documentation has a sizing table for each release; as a rough guide it looks like this.

| Worker nodes | vCPU per control plane node | Memory per control plane node |
|---|---|---|
| Up to about 24 | 4 | 16 GiB |
| Up to about 120 | 8 | 32 GiB |
| Up to about 250 | 16 | 64 GiB |

At 90 workers, Saanvi's 4 vCPU nodes were well below the guide. On AWS, Azure, GCP, vSphere and some other platforms, OpenShift manages control plane machines with a **ControlPlaneMachineSet** (CPMS) named `cluster`. With the RollingUpdate strategy, changing its template replaces the machines one at a time.

![Rolling replacement in two rows. Top row from left: edit the CPMS with a new instance type and disk, then a new machine boots for index 0, then the etcd member is added by the etcd operator, in yellow. Bottom row: the old member is removed while quorum is kept throughout, in yellow, then the old machine is deleted and index 0 is done, then in black, the next index, repeat for 1 and 2.](../images/openshift-control-plane-nodes/1796030324040-30568386.png)

*Only one control plane machine is replaced at a time, so etcd always keeps its quorum.*

```bash
oc edit controlplanemachineset.machine.openshift.io cluster -n openshift-machine-api
```

*Change only the fields you need inside the providerSpec.*

```yaml
apiVersion: machine.openshift.io/v1
kind: ControlPlaneMachineSet
metadata:
  name: cluster
  namespace: openshift-machine-api
spec:
  replicas: 3
  state: Active
  strategy:
    type: RollingUpdate
  selector:
    matchLabels:
      machine.openshift.io/cluster-api-cluster: pay-prod-8m2qk
      machine.openshift.io/cluster-api-machine-role: master
      machine.openshift.io/cluster-api-machine-type: master
  template:
    machineType: machines_v1beta1_machine_openshift_io
    machines_v1beta1_machine_openshift_io:
      metadata:
        labels:
          machine.openshift.io/cluster-api-cluster: pay-prod-8m2qk
          machine.openshift.io/cluster-api-machine-role: master
          machine.openshift.io/cluster-api-machine-type: master
      spec:
        providerSpec:
          value:
            apiVersion: machine.openshift.io/v1beta1
            kind: AWSMachineProviderConfig
            instanceType: m6i.2xlarge
            blockDevices:
              - ebs:
                  volumeSize: 120
                  volumeType: gp3
                  iops: 6000
                  encrypted: true
```

*An excerpt. The live object also holds failure domains, the AMI, subnets and security groups, which you leave as they are.*

```bash
oc get controlplanemachineset cluster -n openshift-machine-api
```

*Watch the rollout. CURRENT is briefly 4 while a new machine joins and an old one leaves.*

```plaintext
NAME      DESIRED   CURRENT   READY   UPDATED   UNAVAILABLE   STATE    AGE
cluster   3         4         3       1         1             Active   712d
```

---

## 6. Saanvi's Fix, Done Properly

Saanvi planned the work for a Sunday morning, when payment volume was lowest, and wrote the steps into the change ticket.

1. **Back up etcd** with cluster-backup.sh and copy the files to an encrypted S3 bucket.
2. **Stop app scheduling** on the control plane by setting mastersSchedulable to false, then move the 40 app pods to workers.
3. **Resize through the CPMS:** m6i.2xlarge with 8 vCPU and 32 GiB, and gp3 disks with 6,000 provisioned IOPS.
4. **Watch each step:** EtcdMembersAvailable, the cluster operators and the fsync graph after each machine.
5. **Add alerts to the runbook:** fsync p99, leader changes and DB size now page the platform team.

```bash
oc patch schedulers.config.openshift.io cluster --type=merge -p '{"spec":{"mastersSchedulable":false}}'
oc get nodes -l node-role.kubernetes.io/master
```

*Once the flag is false, the master taint returns and the worker role disappears from control plane nodes. Existing app pods stay until you move them, for example with a rollout restart of their Deployments.*

```plaintext
scheduler.config.openshift.io/cluster patched
NAME                                         STATUS   ROLES                  AGE    VERSION
ip-10-0-11-58.ap-south-1.compute.internal    Ready    control-plane,master   712d   v1.33.5
ip-10-0-46-203.ap-south-1.compute.internal   Ready    control-plane,master   712d   v1.33.5
ip-10-0-90-17.ap-south-1.compute.internal    Ready    control-plane,master   712d   v1.33.5
```

The rollout took about 75 minutes for all three machines. Fsync p99 dropped from 48 ms to about 4 ms. On the next salary day, `oc get pods` answered in under a second and the RAFT TERM did not move once during the peak.

> 💡 **Treat the control plane as shared infrastructure**
> 
> Every team's deploys, every HPA decision and every node heartbeat go through the same three machines. Saving a little money by running apps on them, or by keeping them small as the cluster grows, puts the whole cluster at risk at once.

---

## 7. Common Myths

**✅ Pros**

- Reality: three members tolerate one failure; four still tolerate only one.
- Reality: etcd is very sensitive to disk latency, so fast disks matter more than raw CPU.
- Reality: control plane size should grow with the number of workers and objects.
- Reality: CPMS replaces control plane machines one at a time and keeps quorum.

**❌ Cons**

- Myth: more control plane nodes, even four, always means more safety.
- Myth: any disk is fine because etcd data is small.
- Myth: the control plane size chosen at install lasts forever.
- Myth: resizing control plane nodes means rebuilding the cluster.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting mastersSchedulable on a large cluster | Apps steal CPU and disk from etcd | Keep it false unless the cluster is compact |
| Using slow or burst based disks | Fsync latency spikes, leader elections | Use SSD with steady IOPS, such as gp3 with provisioned IOPS |
| Editing static pod manifests by hand | Operators overwrite them or the node breaks | Change operator config, never the manifests |
| Never testing etcd backups | No working restore point in a disaster | Run cluster-backup.sh regularly and copy it off the node |
| Stopping two control plane nodes together | etcd loses quorum and the API stops | Work on one control plane node at a time |
| Keeping install day sizing | API slows as workers and objects grow | Resize with the CPMS using the sizing guide |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What runs on control plane nodes? | etcd, kube-apiserver, controller manager, scheduler as static pods, plus OpenShift API and OAuth |
| Why three control plane nodes? | Raft quorum: 3 tolerate one failure; even numbers add cost without extra tolerance |
| oc commands are slow. What do you check? | etcd fsync p99, leader changes, DB size, control plane CPU and memory |
| How do you back up the cluster state? | cluster-backup.sh on a control plane node, copied off the node |
| How do you resize control plane nodes? | Edit the ControlPlaneMachineSet; RollingUpdate replaces one machine at a time |

#### A weak answer and a strong one

> Control plane nodes are the master nodes that manage the cluster. We have three for high availability.

> Control plane nodes run etcd, the API servers, the scheduler and controllers, mostly as static pods managed by operators. We run three because etcd needs a majority to write, so three survive one failure. The biggest risk is disk latency: I watch the p99 of etcd_disk_wal_fsync_duration_seconds and keep it under about 10 ms. When our cluster grew to 90 workers I resized the masters through the ControlPlaneMachineSet one at a time, after taking a cluster-backup.sh snapshot.

The strong answer explains why three, names the metric that really matters, and shows a safe change the candidate has done.

---

## 10. Try This Today

Look inside a real control plane for free with **Red Hat OpenShift Local**, in about 45 minutes.

- **Start it:** run `crc setup` and `crc start`, then log in as kubeadmin.
- **Find the roles:** run `oc get nodes`. The single node has control plane, master and worker roles, like a tiny compact cluster.
- **Check etcd:** run the EtcdMembersAvailable jsonpath command from section 4. It reports one member, which means zero failures tolerated.
- **See static pods:** run `oc debug node/<name>`, then `chroot /host` and `ls /etc/kubernetes/manifests`.
- **Read the scheduler flag:** run `oc get schedulers.config.openshift.io cluster -o yaml` and explain why mastersSchedulable is true here.

---

## 11. Key Takeaways

- Control plane nodes run etcd, the API servers, the scheduler and the controllers, mostly as operator managed static pods.
- Three members give etcd a quorum that survives one failure; even counts add cost without extra tolerance.
- etcd lives and dies by disk latency, so watch fsync p99 and leader changes.
- Keep apps off the control plane with the master taint and mastersSchedulable set to false.
- Back up with cluster-backup.sh and resize through the ControlPlaneMachineSet, one machine at a time.
- Next up is **Machine autoscaling**, which lets the cluster add and remove worker machines on its own as demand changes.
