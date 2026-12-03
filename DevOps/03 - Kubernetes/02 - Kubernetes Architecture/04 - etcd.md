# etcd

*Kubernetes › Kubernetes Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-etcd

Esha ran the platform team at a quick commerce startup in Pune. The company ran its own Kubernetes cluster built with kubeadm on AWS: three control plane nodes, 28 workers and about 1,900 pods. On a Saturday morning a developer shipped a small in house controller that cached delivery routes. Nobody noticed that it created a brand new 700 KB ConfigMap every minute and never deleted the old ones.

On Monday at 11:40 AM, right as the lunch rush began, every deploy started failing with `etcdserver: mvcc: database space exceeded`. The autoscaler could not add pods to the order service, response times climbed to 4 seconds and about 1,200 orders were delayed. Existing pods kept running, but the cluster could not change anything at all. Esha's team spent 90 minutes searching forums. Worse, they found the last etcd backup was 41 days old and had never been restored even once.

That afternoon Esha decided the team would learn etcd properly.

![Map of this topic. At the top is a black header node, etcd. Below it, a dashed box holds six parts in two rows. The cluster's memory, every object stored as a key. Raft and quorum, why clusters use 3 or 5 members. etcdctl hands on, checking health, members and keys. Space and defrag, covering revisions, the quota and alarms. Backup and restore, with snapshot save and etcdutl. Interview questions, what they really ask.](../images/kubernetes-etcd/1796028183716-632483580.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What etcd Actually Is

> 💡 **In one line**
> 
> etcd is a strongly consistent, distributed key value store that holds the entire state of a Kubernetes cluster, and the API server is the only component that reads from it and writes to it.

Every Deployment, Pod, Secret, ConfigMap, Node and Lease you see with `kubectl get` lives in etcd. The scheduler, the controller manager and the kubelets never talk to etcd directly. They all go through the API server, which validates requests and then reads or writes etcd on their behalf.

etcd is an open source CNCF project written in Go. It started at CoreOS and is used outside Kubernetes too. Its name comes from the Linux `/etc` folder, where configuration lives, plus *d* for distributed. Lose it without a backup and your cluster forgets everything it was running.

---

## 2. How Kubernetes Stores Objects in etcd

Kubernetes saves each object under a key that starts with `/registry`, followed by the resource type, the namespace and the name. A Deployment called `orders` in the `shop` namespace sits at `/registry/deployments/shop/orders`. The value is the object itself, encoded as protobuf to keep it compact.

![How a write reaches etcd, in two rows. First row: kubectl apply sends a new Deployment, the API server validates it and writes the key, and the etcd leader writes the entry to its log, highlighted in yellow. Second row: the followers fsync the entry to disk and acknowledge, then the majority is reached and 2 of 3 members commit, highlighted in yellow, and finally a watch event goes out so controllers react, shown in black.](../images/kubernetes-etcd/1796028184698-234022243.png)

*A write is confirmed only after most etcd members have saved it to disk.*

That last step is the heart of Kubernetes. Controllers do not poll every few seconds. They open a **watch** through the API server, which is built on etcd's own watch feature, and get told the moment a key changes. A new Deployment in etcd leads to a new ReplicaSet, then new Pods, then the scheduler picking nodes, all driven by watch events.

> **Note**
> 
> etcd rejects requests larger than about 1.5 MiB by default. That is the reason a single ConfigMap or Secret is limited to 1 MiB. Large files belong in object storage or a volume, never in etcd.

---

## 3. Raft, Leaders and Quorum

A production etcd runs as a cluster of members, usually one on each control plane node. The members agree on every change using the **Raft** consensus algorithm. One member is the leader and handles all writes. The leader sends a heartbeat every 100 ms by default, and if followers hear nothing for the election timeout (1000 ms by default), they elect a new leader.

A write is committed only when a **quorum**, meaning a majority of members, has it on disk. That is why member counts are odd.

| Members | Quorum needed | Failures tolerated | Typical use |
|---|---|---|---|
| 1 | 1 | 0 | Labs, kind, single node test clusters |
| 3 | 2 | 1 | Most production clusters |
| 4 | 3 | 1 | Never worth it, same safety as 3 |
| 5 | 3 | 2 | Large or critical clusters |
| 7 | 4 | 3 | Rare, writes get slower |

If quorum is lost, for example two of three members are down, etcd stops accepting writes and the API server cannot serve normal reads either. Pods already running on worker nodes keep serving traffic, but nothing new can be scheduled, scaled or updated until quorum returns.

---

## 4. etcd on a kubeadm Control Plane

On a kubeadm cluster, etcd runs as a **static pod**. The kubelet on each control plane node reads `/etc/kubernetes/manifests/etcd.yaml` and runs it directly. Here is a trimmed version of that file on Esha's first control plane node, with the larger quota the team added after the incident.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: etcd
  namespace: kube-system
  labels:
    component: etcd
    tier: control-plane
spec:
  hostNetwork: true
  priorityClassName: system-node-critical
  containers:
    - name: etcd
      image: registry.k8s.io/etcd:3.5.21-0
      command:
        - etcd
        - --name=cp1
        - --data-dir=/var/lib/etcd
        - --listen-client-urls=https://127.0.0.1:2379,https://10.0.1.11:2379
        - --advertise-client-urls=https://10.0.1.11:2379
        - --listen-peer-urls=https://10.0.1.11:2380
        - --initial-advertise-peer-urls=https://10.0.1.11:2380
        - --initial-cluster=cp1=https://10.0.1.11:2380,cp2=https://10.0.1.12:2380,cp3=https://10.0.1.13:2380
        - --listen-metrics-urls=http://127.0.0.1:2381
        - --client-cert-auth=true
        - --cert-file=/etc/kubernetes/pki/etcd/server.crt
        - --key-file=/etc/kubernetes/pki/etcd/server.key
        - --trusted-ca-file=/etc/kubernetes/pki/etcd/ca.crt
        - --peer-client-cert-auth=true
        - --peer-cert-file=/etc/kubernetes/pki/etcd/peer.crt
        - --peer-key-file=/etc/kubernetes/pki/etcd/peer.key
        - --peer-trusted-ca-file=/etc/kubernetes/pki/etcd/ca.crt
        - --quota-backend-bytes=8589934592
      volumeMounts:
        - name: etcd-data
          mountPath: /var/lib/etcd
        - name: etcd-certs
          mountPath: /etc/kubernetes/pki/etcd
  volumes:
    - name: etcd-data
      hostPath:
        path: /var/lib/etcd
        type: DirectoryOrCreate
    - name: etcd-certs
      hostPath:
        path: /etc/kubernetes/pki/etcd
        type: DirectoryOrCreate
```

*Port 2379 is for clients like the API server, 2380 is for member to member Raft traffic and 2381 serves metrics. `--quota-backend-bytes` raises the default 2 GiB limit to 8 GiB, the largest size the etcd docs suggest.*

#### Talking to etcd with etcdctl

`etcdctl` is the client and `etcdutl` works on snapshot and data files offline. Every etcdctl call needs the endpoint and TLS certificates, so set them once as environment variables on a control plane node.

```bash
export ETCDCTL_ENDPOINTS=https://127.0.0.1:2379
export ETCDCTL_CACERT=/etc/kubernetes/pki/etcd/ca.crt
export ETCDCTL_CERT=/etc/kubernetes/pki/etcd/server.crt
export ETCDCTL_KEY=/etc/kubernetes/pki/etcd/server.key

etcdctl member list -w table
etcdctl endpoint health --cluster -w table
```

*`member list` shows who is in the cluster. `endpoint health --cluster` checks every member, not only the local one.*

On Esha's three node control plane the output looks like this; your IDs and timings will differ.

```plaintext
+------------------+---------+------+------------------------+------------------------+------------+
|        ID        | STATUS  | NAME |       PEER ADDRS       |      CLIENT ADDRS      | IS LEARNER |
+------------------+---------+------+------------------------+------------------------+------------+
| 2a1f6c9e0b7d4e31 | started |  cp1 | https://10.0.1.11:2380 | https://10.0.1.11:2379 |      false |
| 6d84b3e2f15a9c07 | started |  cp2 | https://10.0.1.12:2380 | https://10.0.1.12:2379 |      false |
| c93e07a4d2b8f615 | started |  cp3 | https://10.0.1.13:2380 | https://10.0.1.13:2379 |      false |
+------------------+---------+------+------------------------+------------------------+------------+
+------------------------+--------+-------------+-------+
|        ENDPOINT        | HEALTH |    TOOK     | ERROR |
+------------------------+--------+-------------+-------+
| https://10.0.1.11:2379 |   true |  9.814312ms |       |
| https://10.0.1.12:2379 |   true | 11.20733ms  |       |
| https://10.0.1.13:2379 |   true | 10.46218ms  |       |
+------------------------+--------+-------------+-------+
```

To see what Kubernetes has stored, list keys only. Values are binary protobuf, so printing them is rarely useful.

```bash
etcdctl get /registry/namespaces --prefix --keys-only
```

```plaintext
/registry/namespaces/default

/registry/namespaces/kube-node-lease

/registry/namespaces/kube-public

/registry/namespaces/kube-system

/registry/namespaces/shop
```

---

## 5. Revisions, Compaction and Defragmentation

etcd never overwrites a key in place. Each change creates a new **revision** and old revisions stay until they are compacted. This history is what lets a watcher resume from the revision it last saw.

![How etcd space is used and returned, in two rows. First row: every update creates a new revision, old revisions are kept until compaction, and compaction, done by the API server every 5 minutes, is highlighted in yellow. Second row: compaction leaves free pages but the file size stays the same, defragmentation gives that space back to the disk, highlighted in yellow, and the result, staying below the quota so writes keep working, is shown in black.](../images/kubernetes-etcd/1796028185501-379518506.png)

*Compaction frees space inside the file. Only defragmentation makes the file smaller.*

- **Compaction:** drops revisions older than a chosen point. The API server already does this every 5 minutes through its `--etcd-compaction-interval` flag.
- **Defragmentation:** rewrites the database file so freed pages go back to the disk. It blocks the member while it runs, so do one member at a time.
- **Quota:** the maximum database size, 2 GiB by default. When it is reached etcd raises a `NOSPACE` alarm and allows only reads and deletes. That is exactly the error Esha saw.

This is the recovery script Esha's team now keeps in their runbook. It uses the same exported variables as above, compacts to the current revision, defragments the two followers first and the leader (cp1 here) last, then clears the alarm.

```bash
#!/usr/bin/env bash
set -euo pipefail

rev=$(etcdctl endpoint status -w json | grep -o '"revision":[0-9]*' | grep -o '[0-9]*$')
etcdctl compact "$rev"

for ep in https://10.0.1.12:2379 https://10.0.1.13:2379 https://10.0.1.11:2379; do
  etcdctl --endpoints="$ep" defrag
done

etcdctl alarm disarm
etcdctl alarm list
```

```plaintext
compacted revision 4821337
Finished defragmenting etcd member[https://10.0.1.12:2379]
Finished defragmenting etcd member[https://10.0.1.13:2379]
Finished defragmenting etcd member[https://10.0.1.11:2379]
memberID:3035264099924397617 alarm:NOSPACE
```

`alarm disarm` prints the alarm it cleared, and the empty `alarm list` afterwards confirms writes are allowed again.

---

## 6. Backup and Restore

A snapshot is a single file holding the whole keyspace at one revision. Take it from one healthy member; it does not matter which.

```bash
#!/usr/bin/env bash
set -euo pipefail

export ETCDCTL_ENDPOINTS=https://127.0.0.1:2379
export ETCDCTL_CACERT=/etc/kubernetes/pki/etcd/ca.crt
export ETCDCTL_CERT=/etc/kubernetes/pki/etcd/server.crt
export ETCDCTL_KEY=/etc/kubernetes/pki/etcd/server.key

stamp=$(date +%Y%m%d-%H%M)
file="/var/backups/etcd/snapshot-${stamp}.db"

etcdctl snapshot save "$file"
etcdutl snapshot status "$file" -w table
aws s3 cp "$file" "s3://example-etcd-backups/$(hostname)/" --only-show-errors
find /var/backups/etcd -name 'snapshot-*.db' -mtime +7 -delete
```

*Saves a snapshot, prints its revision and key count, copies it off the node to S3 and keeps 7 days locally. Esha's team runs it from cron every 6 hours.*

Restoring uses `etcdutl`, which builds a fresh data directory from the snapshot. On a single control plane node the steps from the Kubernetes docs look like this.

```bash
sudo mv /etc/kubernetes/manifests/kube-apiserver.yaml /etc/kubernetes/
sudo etcdutl snapshot restore /var/backups/etcd/snapshot-20261128-0200.db --data-dir /var/lib/etcd-restore
sudo sed -i 's#path: /var/lib/etcd$#path: /var/lib/etcd-restore#' /etc/kubernetes/manifests/etcd.yaml
sudo mv /etc/kubernetes/kube-apiserver.yaml /etc/kubernetes/manifests/
```

*Stop the API server, restore into a new folder, point the etcd hostPath at it, then start the API server again.*

For a three member cluster, you restore the same snapshot on every member with its own `--name`, `--initial-cluster` and `--initial-advertise-peer-urls`, so they form a brand new cluster together.

| Where you run Kubernetes | Who runs etcd | Your job |
|---|---|---|
| kubeadm or kOps on VMs | You | Backups, defrag, monitoring, upgrades |
| Amazon EKS, AKS, GKE | The cloud provider, hidden from you | Back up your objects with a tool like Velero |
| Red Hat OpenShift | The cluster etcd operator | Run cluster-backup.sh on a control plane node |
| k3s | Embedded SQLite for one server, embedded etcd for HA | Use k3s etcd-snapshot when on etcd |

---

## 7. Esha's Incident, Replayed Properly

Here is how the same Monday goes with the runbook in place. The fix takes about 15 minutes.

1. **Confirm the alarm:** `etcdctl alarm list` shows `alarm:NOSPACE` and `endpoint status` shows each member at 2.1 GB.
2. **Take a snapshot first:** reads still work, so save one before touching anything.
3. **Remove the cause:** `kubectl -n shop delete configmap -l app=route-cache` deletes about 2,900 ConfigMaps, since deletes are still allowed.
4. **Compact, defrag and disarm:** run the recovery script; the database drops to 180 MB.
5. **Stop it returning:** scale the controller to zero and fix it to update one ConfigMap instead of creating new ones.
6. **Add guard rails:** raise the quota to 8 GiB, add a ResourceQuota of 200 ConfigMaps per namespace and alert on database size.

| Metric | What it tells you | Healthy sign |
|---|---|---|
| etcd_server_has_leader | Whether this member sees a leader | Always 1 |
| etcd_server_leader_changes_seen_total | How often leaders change | Rarely increases |
| etcd_disk_wal_fsync_duration_seconds | Disk write latency for the log | p99 under 10 ms |
| etcd_disk_backend_commit_duration_seconds | Database commit latency | p99 under 25 ms |
| etcd_mvcc_db_total_size_in_bytes | Database file size | Well below the quota |

> 💡 **What changed**
> 
> The cluster was the same. What changed was that Esha's team knew etcd keeps history, needs defragmenting, has a size quota and must be backed up and test restored. Every one of those had been invisible until it hurt.

---

## 8. Common Myths

**✅ Pros**

- Reality: running pods keep serving when etcd is down, but nothing in the cluster can change.
- Reality: three members tolerate one failure, and four still tolerate only one.
- Reality: compaction frees space inside the file, but only defrag shrinks it.
- Reality: a snapshot you have never restored is a hope, not a backup.

**❌ Cons**

- Myth: if etcd goes down, every app in the cluster goes down with it.
- Myth: adding a fourth member makes etcd safer.
- Myth: compaction alone brings the database size down.
- Myth: having a snapshot file means you are covered.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting etcd on slow or shared disks | fsync delays cause leader elections and timeouts | Use dedicated SSDs with low write latency |
| Running an even number of members | Extra cost with no extra failure tolerance | Use 3 or 5 members |
| Keeping backups only on the same node | Lose the node, lose the backups too | Copy snapshots off the node, for example to S3 |
| Defragmenting all members at once | Every member blocks together, the API stalls | Defrag one member at a time, leader last |
| Storing large files in ConfigMaps | Database grows fast and hits the quota | Keep big data in object storage or volumes |

---

## 10. Interview Questions on This Topic

etcd questions are a favourite in CKA style interviews and in any role that runs self managed clusters.

| Question | What a strong answer includes |
|---|---|
| What is etcd and who talks to it? | Consistent key value store for all cluster state, only the API server talks to it |
| Why an odd number of members? | Raft needs a majority; 3 tolerates 1 failure, 5 tolerates 2, even counts add nothing |
| What happens when etcd loses quorum? | No writes, API unusable, running pods continue, nothing new scheduled |
| How do you back up and restore etcd? | etcdctl snapshot save, copy off node, etcdutl snapshot restore to a new data dir |
| How do you fix database space exceeded? | Find the cause, compact, defrag one member at a time, alarm disarm, raise quota if needed |

#### A weak answer and a strong one

> etcd is the database of Kubernetes. We take backups of it with etcdctl.

> etcd is a Raft based key value store that holds every Kubernetes object under /registry, and only the API server talks to it. We ran three members so we could lose one. When a buggy controller filled the 2 GiB quota, we deleted the bad objects, compacted, defragmented one member at a time, disarmed the NOSPACE alarm and then raised the quota and added alerts. We take snapshots every 6 hours to S3 and test a restore every month.

The second answer explains the mechanism, shows quorum maths and backs it with a real incident and a habit that proves the backups work.

---

## 11. Try This Today

Use kind on your laptop. It is free and runs a real etcd inside its control plane container.

- **Create a cluster:** `kind create cluster`, then `kubectl -n kube-system get pod etcd-kind-control-plane`.
- **Check health:** `kubectl -n kube-system exec etcd-kind-control-plane -- etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key member list -w table`.
- **Find your objects:** create a namespace, then run the same exec with `get /registry/namespaces --prefix --keys-only` and spot it.
- **Take a snapshot:** run the same exec with `snapshot save /var/lib/etcd/snap.db`, then run `etcdutl snapshot status /var/lib/etcd/snap.db -w table` through the same `kubectl exec`.

---

## 12. Key Takeaways

- etcd stores every Kubernetes object under /registry, and only the API server reads and writes it.
- Raft commits a write once a majority has it on disk, so use 3 or 5 members.
- Compaction removes old revisions, defrag shrinks the file and the quota triggers a NOSPACE alarm when hit.
- Snapshot often, copy backups off the node and practise restores before you need one.
- Fast disks matter more for etcd than CPU, so watch fsync latency and leader changes.
- Next up is **Scheduler**, which explains how Kubernetes picks the right node for every new pod it finds in etcd.
