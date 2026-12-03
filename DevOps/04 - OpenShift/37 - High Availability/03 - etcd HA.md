# etcd HA

*OpenShift › High Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-etcd-ha

Harsh ran the OpenShift platform for a logistics company in Gurugram. The cluster lived on bare metal in the company's own data centre: three control plane nodes and twelve workers. To keep things tidy, all three control plane servers sat in the same rack, and their disks came from the same shared SAN that the backup team also used. For a year nothing went wrong, so nobody looked closely.

Then one Tuesday the SSD in the first control plane server died. The cluster carried on with two etcd members, and Harsh raised a hardware ticket for the next morning. That night a scheduled firmware update rebooted the second control plane server. With only one of three etcd members left, quorum was gone. For 47 minutes every `oc` command timed out, a hotfix for the driver app could not be deployed, and the nightly route planning CronJob never started a pod. Around 2,300 shipments went out late the next morning. The running apps had kept serving, but the cluster itself was frozen. Harsh had to learn very quickly how etcd high availability really works.

![Map of this topic. A black header node reads etcd HA and points to six parts. What etcd holds, every cluster object. Quorum maths, why three and not two. How writes commit, Raft leader and majority. Checking health, etcdctl and alerts. Backups and repair, with cluster-backup.sh. Interview questions, what they really ask.](../images/openshift-etcd-ha/1796029346712-824703237.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What etcd Holds and Why HA Matters

> 💡 **In one line**
> 
> etcd HA means running etcd as a group of members, three in a standard OpenShift cluster, so that the cluster's database keeps accepting reads and writes as long as a majority of members, called the quorum, is healthy.

**etcd** is a distributed key value store. In OpenShift it stores every object the API server knows about: Deployments, Secrets, ConfigMaps, Routes, nodes, users and operator state. The API server is the only component that talks to it directly.

In OpenShift 4, etcd runs as a static pod on each control plane node, in the `openshift-etcd` namespace. The **cluster etcd operator** manages it: it adds members, rotates certificates, keeps the member list in step with control plane nodes and reports health through the `etcd` cluster operator. You do not install or configure etcd yourself.

- **If etcd is healthy:** the API works, controllers react, new pods get scheduled.
- **If etcd loses quorum:** the API cannot write, and most reads fail too. Running pods and Routes keep working, but nothing can change.

---

## 2. Quorum Maths: Why Three, Not Two

etcd only accepts a write when a majority of members agree. For *n* members the quorum is *n*/2 + 1, rounded down. That one formula explains the member counts you see in real clusters.

| Members | Quorum needed | Failures tolerated | Comment |
|---|---|---|---|
| 1 | 1 | 0 | Single node OpenShift; no etcd HA at all |
| 2 | 2 | 0 | Worse than one: two machines that can fail and no tolerance |
| 3 | 2 | 1 | The standard OpenShift control plane |
| 4 | 3 | 1 | Same tolerance as three, with more replication work |
| 5 | 3 | 2 | Tolerates two failures; check platform support for your version |

Even numbers add cost without adding safety, which is why you will almost never see them. For most teams three is right, and the real work is making sure those three members do not share a failure. Harsh's three servers shared one rack and one SAN, so in practice the design behaved like far fewer independent members.

---

## 3. How a Write Commits: Raft in Plain Words

etcd uses the **Raft** consensus algorithm. At any moment one member is the **leader** and the others are **followers**. Every write goes through the leader.

![Write path in two rows. First row: the API server saves a new object. The etcd leader appends it to its log, highlighted in yellow. The two followers copy the entry. Second row: the majority agrees, 2 of 3 confirm, highlighted in yellow. The entry is committed and written for good. The API replies 201 Created, shown in black.](../images/openshift-etcd-ha/1796029347339-949977650.png)

*A write counts only when a majority has it on disk.*

- **Heartbeats:** the leader sends regular heartbeats. If followers stop hearing them for the election timeout, one of them starts an election and a new leader is chosen.
- **Disk sync:** each member must write the entry to its write ahead log and sync it to disk before confirming. Slow disks slow down every write in the cluster.
- **Leader changes:** a few are normal during updates. Many per hour usually point to slow disks or a noisy network between control plane nodes.

etcd uses port `2379` for clients like the API server and `2380` for peer traffic between members. Both must be open between all control plane nodes.

---

## 4. Checking etcd Health

Start from the operator, then look inside etcd. The outputs below are from a three node control plane on OpenShift 4.20; your names, IDs and sizes will differ.

```bash
oc get co etcd
oc get pods -n openshift-etcd -l app=etcd -o wide
```

*Is the operator happy, and is there one etcd pod per control plane node?*

```plaintext
NAME   VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
etcd   4.20.4    True        False         False      12d

NAME                 READY   STATUS    RESTARTS   AGE   IP           NODE
etcd-master-0        4/4     Running   0          12d   10.20.1.11   master-0
etcd-master-1        4/4     Running   0          12d   10.20.2.11   master-1
etcd-master-2        4/4     Running   0          12d   10.20.3.11   master-2
```

The operator also writes a plain English summary of member health into the `etcd` resource:

```bash
oc get etcd -o=jsonpath='{range .items[0].status.conditions[?(@.type=="EtcdMembersAvailable")]}{.message}{"\n"}{end}'
```

```plaintext
3 members are available
```

#### Looking inside with etcdctl

Every etcd pod has an `etcdctl` container with certificates and endpoints already set, so commands work without extra flags.

```bash
oc rsh -n openshift-etcd -c etcdctl etcd-master-0
etcdctl member list -w table
etcdctl endpoint health --cluster
etcdctl endpoint status --cluster -w table
```

*Run the last three commands inside the pod shell that oc rsh opens.*

```plaintext
+------------------+---------+----------+-------------------------+-------------------------+------------+
|        ID        | STATUS  |   NAME   |       PEER ADDRS        |      CLIENT ADDRS       | IS LEARNER |
+------------------+---------+----------+-------------------------+-------------------------+------------+
| 3a7c5e2f91b04d18 | started | master-1 | https://10.20.2.11:2380 | https://10.20.2.11:2379 |      false |
| 8d21f6a0c4e7b953 | started | master-0 | https://10.20.1.11:2380 | https://10.20.1.11:2379 |      false |
| c94b07e3a1d2f685 | started | master-2 | https://10.20.3.11:2380 | https://10.20.3.11:2379 |      false |
+------------------+---------+----------+-------------------------+-------------------------+------------+
https://10.20.1.11:2379 is healthy: successfully committed proposal: took = 7.912ms
https://10.20.2.11:2379 is healthy: successfully committed proposal: took = 8.305ms
https://10.20.3.11:2379 is healthy: successfully committed proposal: took = 9.127ms
+-------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
|        ENDPOINT         |        ID        | VERSION | DB SIZE | IS LEADER | IS LEARNER | RAFT TERM | RAFT INDEX | RAFT APPLIED INDEX | ERRORS |
+-------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
| https://10.20.1.11:2379 | 8d21f6a0c4e7b953 |  3.5.21 |  412 MB |     false |      false |        14 |   98231174 |           98231174 |        |
| https://10.20.2.11:2379 | 3a7c5e2f91b04d18 |  3.5.21 |  409 MB |      true |      false |        14 |   98231174 |           98231174 |        |
| https://10.20.3.11:2379 | c94b07e3a1d2f685 |  3.5.21 |  411 MB |     false |      false |        14 |   98231174 |           98231174 |        |
+-------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
```

What to read here: three members all `started`, exactly one leader, the same raft term and index on all three, and similar DB sizes. A member far behind on raft index or a rising raft term means trouble.

#### Watching disks and leaders

OpenShift ships alerts such as `etcdMembersDown`, `etcdNoLeader`, `etcdHighFsyncDurations` and `etcdHighNumberOfLeaderChanges`. To see disk latency yourself, run this in Observe, Metrics in the web console:

```plaintext
histogram_quantile(0.99, sum by (instance, le) (rate(etcd_disk_wal_fsync_duration_seconds_bucket{job="etcd"}[5m])))
```

*99th percentile write ahead log fsync time per member. etcd guidance is to keep it under about 10 ms.*

---

## 5. What Happens When Members Fail

![Decision after an etcd failure. A black node reads a member goes down, count healthy members. It leads to two cases side by side. 2 of 3 healthy, quorum kept and the API works, which leads to a yellow step: replace the member, the operator adds a new one. 1 of 3 healthy, shown in grey, quorum lost and the API stuck, which leads to a yellow step: restore from backup using the documented disaster recovery steps.](../images/openshift-etcd-ha/1796029347993-593005862.png)

*Losing one member is a repair job. Losing two is a disaster recovery job.*

- **One member down:** the cluster works normally but has zero tolerance left. Treat it as urgent. On clouds with a Control Plane Machine Set, replacing the failed control plane Machine brings a new node, and the etcd operator adds a member on it. On bare metal and user provisioned clusters, follow the documented procedure for replacing an unhealthy etcd member, which removes the old member before the new one joins.
- **Two members down:** no quorum. If the members come back with their data intact, quorum returns on its own. If they cannot come back, you need the documented disaster recovery procedure, which rebuilds etcd from a backup on one control plane host.

OpenShift also protects quorum during planned work. Small **etcd guard** pods run on each control plane node and are covered by a Pod Disruption Budget, so a drain or update cannot take down more than one etcd member at a time.

```bash
oc get pdb -n openshift-etcd
```

```plaintext
NAME             MIN AVAILABLE   MAX UNAVAILABLE   ALLOWED DISRUPTIONS   AGE
etcd-guard-pdb   2               N/A               1                     12d
```

> **Note**
> 
> `ALLOWED DISRUPTIONS 1` means it is safe to drain one control plane node now. If it shows 0, a member is already down, so stop all planned maintenance on the control plane until it is healthy again.

---

## 6. Backups: The Safety Net for Quorum Loss

HA protects against one failure. A backup protects against the bad day when HA is not enough. OpenShift includes a backup script on every control plane node.

```bash
oc debug --as-root node/master-0
chroot /host
/usr/local/bin/cluster-backup.sh /home/core/assets/backup
ls /home/core/assets/backup
```

*Start a debug shell on a control plane node, switch to the host file system, run the backup script and list what it saved.*

```plaintext
snapshot db and kube resources are successfully saved to /home/core/assets/backup
snapshot_2026-11-28_020001.db  static_kuberesources_2026-11-28_020001.tar.gz
```

The snapshot holds the etcd data, and the tar file holds the static pod resources from the same moment. Both are needed for a restore. Copy them off the cluster to object storage, because a backup sitting on the failed node is no backup.

> 💡 **Backups are part of HA**
> 
> Three members survive one failure, not every failure. A recent, tested backup stored outside the cluster is what turns a lost quorum from a rebuild of the whole cluster into a known recovery procedure.

---

## 7. Common Myths

**✅ Pros**

- Reality: three members spread across racks or zones are what make etcd HA real.
- Reality: four members tolerate one failure, the same as three, with more write work.
- Reality: running pods keep serving without quorum, but nothing in the cluster can change.
- Reality: slow disks cause leader changes and API timeouts even when every member is up.

**❌ Cons**

- Myth: any three control plane nodes give full HA, wherever they sit.
- Myth: adding a fourth member makes etcd safer.
- Myth: losing etcd quorum instantly takes every app offline.
- Myth: etcd health is only about members being up or down.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| All control plane nodes in one rack or zone | One power or network fault removes quorum | Spread members across racks, PDUs or zones |
| etcd on slow shared storage | High fsync times, leader churn, API timeouts | Use fast local SSD or NVMe for control plane nodes |
| Maintenance while a member is down | A second reboot loses quorum | Check etcd-guard-pdb allows 1 before any work |
| Backups kept only on the node | The backup dies with the node | Copy snapshots to object storage daily |
| Editing etcd static pod files by hand | The operator fights you or the member breaks | Use the documented member replacement steps |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why does OpenShift use three etcd members? | Quorum of 2, tolerates 1 failure, even numbers add no tolerance |
| What happens when etcd loses quorum? | API cannot write, running pods keep serving, no new changes |
| How do you check etcd health? | oc get co etcd, etcdctl member list, endpoint health and status |
| What causes frequent leader elections? | Slow disk fsync or network latency between members |
| How do you back up etcd in OpenShift? | cluster-backup.sh on a control plane node, copy snapshot and resources off cluster |

#### A weak answer and a strong one

> etcd is the database of Kubernetes and we run three of them for high availability.

> etcd stores all cluster state and commits writes through a Raft leader once a majority agrees. With three members the quorum is two, so we survive one failure; a fourth member would not add tolerance. I keep members in separate racks on local NVMe, watch fsync p99 under 10 ms, check etcd-guard-pdb before control plane maintenance and run cluster-backup.sh daily to object storage. When we once lost quorum, running apps kept serving while we restored.

The strong answer shows the maths, the failure behaviour and real operating habits, not just a definition.

---

## 10. Harsh's Control Plane, Rebuilt Properly

1. Moved the three control plane servers into three racks on separate power feeds and top of rack switches.
2. Replaced SAN volumes with local NVMe disks for the control plane, and fsync p99 dropped from about 80 ms at peak to under 5 ms.
3. Added a rule to the change process: no control plane work unless `etcd-guard-pdb` shows one allowed disruption.
4. Scheduled `cluster-backup.sh` every night at 2 AM with an upload to object storage, and practised a restore on a lab cluster.
5. Routed `etcdMembersDown` and `etcdHighFsyncDurations` alerts to the on call phone, not just email.

Three months later a control plane SSD failed again. This time the alert came within minutes, maintenance was frozen, and the member was replaced the same afternoon. Nobody outside the platform team noticed.

---

## 11. Try This Today

- **Install a lab:** OpenShift Local is free and runs a single node cluster on your laptop. It has one etcd member, which is perfect for seeing quorum maths in practice.
- **Inspect etcd:** run `oc get pods -n openshift-etcd`, then `oc rsh -n openshift-etcd -c etcdctl` into the etcd pod and try `etcdctl member list -w table` and `etcdctl endpoint status -w table`.
- **Take a backup:** use `oc debug` on the node and run `cluster-backup.sh`, then list the two files it creates.
- **Do the maths:** write the quorum and failure tolerance for 1, 3, 5 and 7 members from memory.

---

## 12. Key Takeaways

- etcd holds every object in the cluster; the API is only as available as etcd.
- Quorum is a majority; three members tolerate one failure and even numbers add nothing.
- Writes go through a Raft leader and need a majority on disk, so slow disks slow the whole cluster.
- Check health with oc get co etcd, etcdctl and the built in alerts; check etcd-guard-pdb before maintenance.
- Spread members across failure domains and keep tested backups outside the cluster.
- Next up is **Pod replicas**, which moves from the control plane to your apps and shows how running several copies of a pod keeps them available.
