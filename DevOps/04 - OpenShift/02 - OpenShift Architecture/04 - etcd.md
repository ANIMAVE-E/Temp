# etcd

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-etcd

Aarav was an SRE at a stock broking app in Mumbai. Their OpenShift cluster ran in the company's own data centre on VMware, with three control plane VMs and 30 workers. To save money, the control plane VMs had been moved to a shared storage array that also held backup jobs and a large reporting database.

Every weekday at 9:15 AM, when the market opened and the trading pods scaled up, the cluster started to stutter. `oc` commands timed out, the console showed errors, and autoscaling lagged by two to three minutes. Monitoring fired *etcdHighFsyncDurations* and *etcdHighNumberOfLeaderChanges*, with 11 leader elections in one hour. The trading pods that were already running kept serving users, but for 25 minutes nobody could deploy, scale or fix anything. The cause was not CPU or memory. It was a few milliseconds of disk latency in the one database every OpenShift cluster depends on: **etcd**.

![Map of this topic. A black header node reads etcd and points to a dashed box with six parts. The cluster's memory, every object lives here. Disk speed matters, fsync, size and defrag. Raft and quorum, why three members. Aarav's market open, slow disk and lost leader. Health checks, etcdctl, oc and backups. Interview questions, what they really ask.](../images/openshift-etcd/1796032995222-610958456.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What etcd Actually Is

> 💡 **In one line**
> 
> etcd is a small, strongly consistent key value database that stores the entire state of an OpenShift cluster, and it keeps several copies in agreement using the Raft consensus algorithm.

Every object you create, every deployment, secret, route, config map, node and namespace, ends up as a key in etcd. The API server is the only component that talks to it. When etcd is healthy, nobody thinks about it. When etcd is slow, the API server is slow, and the whole cluster feels broken.

The name comes from the Unix `/etc` folder, where configuration lives, plus a *d* for distributed. It was started at CoreOS, a company Red Hat later bought, and it is now a CNCF graduated project.

> If etcd is lost and you have no backup, the cluster is gone. The apps may still be running, but OpenShift no longer knows they exist.

---

## 2. Where etcd Lives in OpenShift

In OpenShift Container Platform, etcd runs as a static pod on each control plane node. You do not install or upgrade it yourself. The **cluster etcd operator** manages members, certificates, scaling and defragmentation.

| Item | Value in OpenShift | Why it matters |
|---|---|---|
| Namespace | openshift-etcd | Where the etcd pods and tools live |
| Members | One per control plane node, usually three | Three members survive one failure |
| Client port | 2379 | The API server connects here |
| Peer port | 2380 | Members replicate data to each other here |
| Data directory | /var/lib/etcd on each control plane node | Needs fast, low latency disk |
| Operator | cluster operator named etcd | Check it first when something is wrong |
| Default space quota | 8 GiB | Above it, etcd raises a NOSPACE alarm and refuses writes |

Keys follow the API path. A pod called `web` in the `shop` namespace is stored under a key like `/kubernetes.io/pods/shop/web`. OpenShift specific objects use the `/openshift.io/` prefix. The values are stored in a compact binary format, so reading them directly is rarely useful; you read objects through the API instead.

---

## 3. How a Write Reaches Every Member

etcd uses **Raft**, a consensus algorithm. One member is elected *leader* and the others are *followers*. Only the leader accepts writes. Here is what happens when the API server saves a new deployment.

![Raft write flow in two rows. First row: the API server sends a write to the etcd leader, highlighted in yellow, which is one of three members. The leader appends the entry to its write ahead log and calls fsync on the local disk. Second row: the two followers copy the entry and fsync it to their own disks. When a majority agrees, 2 of 3 confirmed, shown in yellow, the entry is committed and the API server gets OK, shown in black.](../images/openshift-etcd/1796032996375-11255976.png)

*A write is committed only after a majority of members have saved it safely to disk.*

- **Write ahead log (WAL):** every change is first appended to a log file and flushed to disk with fsync. Only then is it safe.
- **Replication:** the leader sends the entry to followers over port 2380. Each follower also writes and fsyncs it.
- **Commit:** once a majority has it on disk, the entry is committed and applied. The API server then replies to the client.
- **Heartbeats and elections:** the leader sends heartbeats. If followers miss them for too long, they hold an election and pick a new leader.

This explains Aarav's problem. Each write waits for at least two disk flushes. When the shared array took 150 milliseconds per fsync instead of 2, every write slowed down, heartbeats arrived late, followers thought the leader was dead, and the cluster kept electing new leaders instead of doing work.

---

## 4. Quorum: Why Three Members

A Raft cluster needs a majority, called **quorum**, to accept writes. Quorum is (N / 2) + 1, with the division rounded down. That is why etcd clusters have an odd number of members.

| Members | Quorum | Failures it survives | Comment |
|---|---|---|---|
| 1 | 1 | 0 | Fine for OpenShift Local or labs only |
| 3 | 2 | 1 | Standard for OpenShift control planes |
| 4 | 3 | 1 | No better than 3, and more disks to wait on |
| 5 | 3 | 2 | Survives two failures, writes slightly slower |

![Quorum decision for a three member etcd cluster, which needs 2 votes, highlighted in yellow. If one member is down, 2 of 3 still vote, so the cluster keeps working and you replace the member, shown in black. If two members are down, only 1 of 3 remains, there is no quorum, writes stop and you must restore from a backup, shown in grey.](../images/openshift-etcd/1796032997431-644974378.png)

*Losing one of three members is routine. Losing two is a disaster recovery event.*

> **Note**
> 
> Without quorum, running pods keep running because kubelets and containers do not need etcd minute to minute. But nothing can be created, updated, scheduled or healed until quorum returns.

---

## 5. Hands On: Checking etcd Health

These commands need cluster admin rights. The outputs are from an OpenShift 4.18 cluster; your names, IDs and sizes will differ.

#### Is the operator happy and are all members available?

```bash
oc get clusteroperator etcd
oc get etcd -o=jsonpath='{range .items[0].status.conditions[?(@.type=="EtcdMembersAvailable")]}{.message}{"\n"}{end}'
```

```plaintext
NAME   VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
etcd   4.18.21   True        False         False      63d
3 members are available
```

#### Which pods, on which nodes?

```bash
oc get pods -n openshift-etcd -l app=etcd -o custom-columns=NAME:.metadata.name,STATUS:.status.phase,NODE:.spec.nodeName
```

```plaintext
NAME            STATUS    NODE
etcd-master-0   Running   master-0
etcd-master-1   Running   master-1
etcd-master-2   Running   master-2
```

#### Members, leader and database size from inside the pod

Each etcd pod has an `etcdctl` container with certificates and endpoints already set, so `oc rsh` drops you straight into a working shell.

```bash
oc rsh -n openshift-etcd etcd-master-0
etcdctl member list -w table
etcdctl endpoint status -w table
```

*Run the last two lines inside the pod shell. `-w table` prints a readable table.*

```plaintext
+------------------+---------+----------+--------------------------+--------------------------+------------+
|        ID        | STATUS  |   NAME   |        PEER ADDRS        |       CLIENT ADDRS       | IS LEARNER |
+------------------+---------+----------+--------------------------+--------------------------+------------+
| 2c3a8f0d1e4b5a61 | started | master-1 | https://10.20.4.12:2380  | https://10.20.4.12:2379  |      false |
| 7d91be2f40c3a218 | started | master-0 | https://10.20.4.11:2380  | https://10.20.4.11:2379  |      false |
| c4e07a5b9f12d836 | started | master-2 | https://10.20.4.13:2380  | https://10.20.4.13:2379  |      false |
+------------------+---------+----------+--------------------------+--------------------------+------------+
+-------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
|        ENDPOINT         |        ID        | VERSION | DB SIZE | IS LEADER | IS LEARNER | RAFT TERM | RAFT INDEX | RAFT APPLIED INDEX | ERRORS |
+-------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
| https://10.20.4.11:2379 | 7d91be2f40c3a218 |  3.5.18 |  412 MB |      true |      false |        19 |   84211937 |           84211937 |        |
| https://10.20.4.12:2379 | 2c3a8f0d1e4b5a61 |  3.5.18 |  409 MB |     false |      false |        19 |   84211937 |           84211937 |        |
| https://10.20.4.13:2379 | c4e07a5b9f12d836 |  3.5.18 |  411 MB |     false |      false |        19 |   84211937 |           84211937 |        |
+-------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
```

Read it like this: all three members are started, one is leader, the RAFT TERM is the same everywhere, and the RAFT INDEX values match, so followers are not lagging. A RAFT TERM that keeps climbing means repeated elections, which is exactly what Aarav saw.

#### Take a backup before any risky change

```bash
oc debug node/master-0
chroot /host
/usr/local/bin/cluster-backup.sh /home/core/assets/backup
```

*The script ships on every control plane node. It saves an etcd snapshot plus the static pod resources needed to restore.*

```plaintext
snapshot db and kube resources are successfully saved to /home/core/assets/backup

ls /home/core/assets/backup
snapshot_2026-11-30_041502.db  static_kuberesources_2026-11-30_041502.tar.gz
```

Copy both files off the node. A backup that only lives on the control plane node it protects is not much of a backup.

---

## 6. Disk Speed, Database Size and Defragmentation

Most etcd trouble in real clusters comes from three things: slow disks, a database that grows too big, and too many objects being written by one tool. These PromQL queries, run in the console under *Observe* then *Metrics*, tell you which one you have.

```plaintext
histogram_quantile(0.99, rate(etcd_disk_wal_fsync_duration_seconds_bucket[5m]))
histogram_quantile(0.99, rate(etcd_network_peer_round_trip_time_seconds_bucket[5m]))
max(etcd_mvcc_db_total_size_in_bytes) / 1024 / 1024
increase(etcd_server_leader_changes_seen_total[1h])
```

*WAL fsync latency, peer network latency, database size in MiB, and leader changes in the last hour.*

| Metric | Healthy | Trouble |
|---|---|---|
| p99 WAL fsync | Under 10 ms | Tens or hundreds of ms; alerts fire |
| p99 peer round trip | Under 50 ms | Members far apart or a busy network |
| Database size | Well below the 8 GiB quota | Close to quota; NOSPACE alarm, writes refused |
| Leader changes per hour | 0 | Several per hour means slow disk or network |

To test a disk before trusting it with etcd, the common tool is `fio` with small synchronous writes, which copies the pattern etcd uses. Run it on a new node or a test VM, not on a busy production etcd disk.

```bash
mkdir -p /var/lib/etcd-test
fio --rw=write --ioengine=sync --fdatasync=1 --directory=/var/lib/etcd-test --size=22m --bs=2300 --name=etcd-perf
```

*Look at the 99th percentile of the fdatasync latency in the output.*

```plaintext
  fsync/fdatasync/sync_file_range:
    sync (usec): min=1452, max=212880, avg=38110.12, stdev=29044.70
    sync percentiles (usec):
     |  1.00th=[ 1975],  5.00th=[ 4113], 10.00th=[ 6915], 20.00th=[13042],
     | 99.00th=[149947], 99.50th=[164627], 99.90th=[196084], 99.95th=[204473],
```

*Sample output from Aarav's shared array. A p99 of about 150 ms is around 15 times too slow for etcd.*

When many objects are deleted, etcd keeps the freed space inside its file until it is **defragmented**. The cluster etcd operator defragments automatically when it sees a lot of free space. If you ever do it by hand, follow the Red Hat steps: one member at a time, followers first, leader last.

```bash
oc rsh -n openshift-etcd etcd-master-1
unset ETCDCTL_ENDPOINTS
etcdctl --command-timeout=30s --endpoints=https://localhost:2379 defrag
etcdctl alarm list
```

*Unsetting ETCDCTL_ENDPOINTS makes sure only this one member is defragmented.*

> 💡 **Why disk beats CPU for etcd**
> 
> etcd does little computing. It spends its life waiting for fsync to confirm data is on disk. Adding CPU to a control plane on slow storage changes nothing. Moving etcd to low latency SSD or NVMe changes everything.

---

## 7. Aarav's Market Open, Fixed Properly

Here is how Aarav and the storage team fixed the 9:15 AM stutter over one weekend.

1. **Prove it is etcd:** the fsync p99 query showed 150 to 180 ms at market open, and leader changes jumped from 0 to 11 per hour.
2. **Rule out the network:** peer round trip p99 stayed under 5 ms, so the network was fine.
3. **Test the disk:** `fio` on a test VM on the same array gave a p99 of 150 ms. A test VM on the local NVMe datastore gave 3 ms.
4. **Back up first:** run `cluster-backup.sh` and copy the files to object storage.
5. **Move one member at a time:** migrate each control plane VM to the NVMe datastore, waiting for `3 members are available` before the next one, so quorum was never at risk.
6. **Watch the next market open:** fsync p99 stayed at 4 ms, leader changes stayed at 0, and scaling at 9:15 AM took 20 seconds instead of three minutes.

Aarav also added an alert for leader changes above two per hour, and the team now refuses to put control plane VMs on any storage that fails the fio test.

---

## 8. Common Myths

**✅ Pros**

- Reality: etcd is limited mostly by disk latency, so fast SSD or NVMe matters more than CPU.
- Reality: three members survive one failure; a fourth member adds no extra tolerance.
- Reality: running pods keep serving when etcd loses quorum; only changes and healing stop.
- Reality: the cluster etcd operator manages members and defrag; you mostly observe and back up.

**❌ Cons**

- Myth: a bigger CPU on the control plane will fix a slow etcd.
- Myth: more etcd members always means more safety.
- Myth: if etcd goes down, every application instantly goes offline.
- Myth: you should tune and restart etcd pods by hand regularly.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting control plane disks on shared or slow storage | High fsync latency and repeated leader elections | Use dedicated low latency SSD or NVMe and test with fio |
| Never copying backups off the node | Losing the node also loses the backup | Store snapshots in object storage or another site |
| Defragmenting all members at once | Several members pause together and quorum suffers | One member at a time, leader last |
| Letting a tool create millions of objects | Database grows towards the 8 GiB quota | Clean up old objects and set quotas per project |
| Spreading members across distant regions | Peer latency slows every write | Keep members in nearby zones with low latency |

---

## 10. Interview Questions on This Topic

etcd questions are a favourite for platform and SRE roles because they show whether you understand what really holds the cluster together.

| Question | What a strong answer includes |
|---|---|
| What is etcd? | Consistent key value store, whole cluster state, only the API server talks to it |
| What is quorum? | Majority of members, (N / 2) + 1, three members survive one failure |
| Why an odd number of members? | An even number adds a member without adding failure tolerance |
| What happens when etcd loses quorum? | No writes, no scheduling or healing; running pods continue |
| Why is disk speed critical? | Every write waits for fsync on a majority; slow disks cause elections |
| How do you back up etcd in OpenShift? | cluster-backup.sh on a control plane node, copy files off the node |

#### A weak answer and a strong one

> etcd is the database of Kubernetes. It stores data and we should take backups.

> etcd is a strongly consistent key value store that holds every object in the cluster, and only the API server talks to it. It uses Raft, so a write is committed once a majority has fsynced it, which makes disk latency critical. In OpenShift it runs as three static pods managed by the etcd operator. On one cluster we had 11 leader elections an hour; fsync p99 was 150 ms on shared storage, and moving to NVMe brought it to 4 ms.

The strong answer explains the mechanism, connects it to real metrics and ends with a measured fix, which is what interviewers remember.

---

## 11. Try This Today

You can practise etcd basics for free in about 30 minutes.

- **Run etcd on your laptop:** download the etcd release binary from GitHub, start it with `./etcd`, and in another terminal run `./etcdctl put greeting hello` and `./etcdctl get greeting`.
- **Look at its status:** run `./etcdctl endpoint status -w table` and find the leader, the raft term and the database size.
- **Check OpenShift's etcd:** on OpenShift Local, log in as kubeadmin and run `oc get co etcd` and the member list command above. It has a single member, so notice that quorum is 1 and it survives no failures.
- **Write it down:** note what quorum would be for 3 and 5 members, and how many failures each survives.

---

## 12. Key Takeaways

- etcd stores the full state of the cluster, and only the API server reads and writes it.
- Raft commits a write once a majority of members have saved it to disk.
- Three members give a quorum of two and survive one failure; losing two stops all writes.
- Disk latency is the number one cause of etcd trouble; watch fsync p99, database size and leader changes.
- Back up with cluster-backup.sh and always copy the files off the node.
- Next up is **Scheduler**, which explains how OpenShift decides which node each new pod should run on.
