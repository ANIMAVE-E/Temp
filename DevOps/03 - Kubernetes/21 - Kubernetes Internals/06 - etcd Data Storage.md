# etcd Data Storage

*Kubernetes › Kubernetes Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-etcd-data-storage

Harsh ran the platform team at a logistics company in Gurugram. The company's self managed Kubernetes cluster ran on AWS EC2, with three control plane nodes built with kubeadm, and served 35 microservices that printed shipping labels for 2 lakh parcels a day. At 7:40 PM on a Friday, every deploy started failing with one short line: `etcdserver: mvcc: database space exceeded`.

Reads still worked, so dashboards looked normal. But nothing could change. New Pods could not be created, a crashed label printer service could not be replaced, and by 8:35 PM about 8,000 shipments had missed the evening pickup. The cause turned out to be four months of old ConfigMaps. Every deploy created a new hash suffixed ConfigMap and nothing ever deleted the old ones. There were 62,000 of them, and etcd's database had crossed its 2 GiB limit. Harsh had never logged into etcd before that night.

![Map of this topic. A black header node reads etcd Data Storage and points to six parts. What etcd stores: keys under /registry. The write path: Raft, WAL and quorum. Revisions and MVCC: where resourceVersion comes from. Quota and cleanup: compact, defrag and alarms. Encryption and backup: Secrets and snapshots. Interview questions, and Harsh's full database.](../images/kubernetes-etcd-data-storage/1796029837032-114359363.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What etcd Is and What It Stores

> 💡 **In one line**
> 
> etcd is a distributed, strongly consistent key value store that holds the entire state of a Kubernetes cluster, every object you create, and uses the Raft protocol so that a majority of its members always agree on the latest data.

Every Deployment, Pod, Secret, ConfigMap, Lease and Event lives in etcd as one key and one value. Only the kube-apiserver talks to etcd. Clients use port `2379`, and members replicate to each other on port `2380`. On a kubeadm cluster etcd runs as a static Pod and keeps its data in `/var/lib/etcd`, where `member/wal` holds the write ahead log and `member/snap/db` is the bbolt database file.

Keys follow a simple pattern: `/registry/<resource>/<namespace>/<name>`. Values are the objects serialised as protobuf for built in types, so they are not human readable. On managed services such as Amazon EKS, Azure Kubernetes Service and Google Kubernetes Engine, the provider runs etcd and you never see it, but the same limits still apply to your objects.

> If etcd loses its data, the cluster forgets everything it was told to run. Containers may keep running for a while, but nothing manages them.

---

## 2. How a Write Reaches Disk

etcd members elect one **leader**. All writes go through it, and a write counts only when a majority, called the **quorum**, has saved it.

![etcd write path in two rows. First row, left to right: the kube-apiserver sends a put for a /registry key. The etcd leader, highlighted yellow, appends the entry to its write ahead log. Followers write it to their own WAL and send an acknowledgement. Second row: quorum is reached with 2 of 3 members, highlighted yellow. The entry is applied to bbolt as a new revision in the db file. Finally, in black, the reply goes back with the new resourceVersion and watchers are notified.](../images/kubernetes-etcd-data-storage/1796029838538-551751687.png)

*A write is safe once a majority of members have it on disk, not when the leader alone does.*

Each member calls `fsync` on the WAL before acknowledging, so slow disks slow down every write in the cluster. That is why etcd wants SSDs and why the metric `etcd_disk_wal_fsync_duration_seconds` is the first one to check when the API server feels sluggish.

| Members | Quorum | Failures tolerated | When to use |
|---|---|---|---|
| 1 | 1 | 0 | Labs and kind clusters only |
| 3 | 2 | 1 | Most production clusters |
| 4 | 3 | 1 | Avoid: costs more, tolerates no more than 3 |
| 5 | 3 | 2 | Large or critical clusters |
| 7 | 4 | 3 | Rare; writes slow down as members grow |

---

## 3. Looking Inside etcd

On a kubeadm control plane node, etcdctl needs the etcd certificates. Setting them once as environment variables keeps every command short. The outputs below are from Kubernetes 1.31 with etcd 3.5.15, taken on Harsh's cluster that Friday; your values will differ.

```bash
export ETCDCTL_ENDPOINTS=https://10.30.1.11:2379,https://10.30.1.12:2379,https://10.30.1.13:2379
export ETCDCTL_CACERT=/etc/kubernetes/pki/etcd/ca.crt
export ETCDCTL_CERT=/etc/kubernetes/pki/etcd/server.crt
export ETCDCTL_KEY=/etc/kubernetes/pki/etcd/server.key
sudo -E etcdctl endpoint status --write-out=table
```

*etcdctl reads ETCDCTL_ variables as flags. `sudo -E` keeps them, since the keys are readable only by root.*

```plaintext
+-------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
|        ENDPOINT         |        ID        | VERSION | DB SIZE | IS LEADER | IS LEARNER | RAFT TERM | RAFT INDEX | RAFT APPLIED INDEX | ERRORS |
+-------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
| https://10.30.1.11:2379 | 8e9e05c52164694d |  3.5.15 |  2.1 GB |      true |      false |        14 |   51288412 |           51288412 |        |
| https://10.30.1.12:2379 | 91bc3c398fb3c146 |  3.5.15 |  2.1 GB |     false |      false |        14 |   51288412 |           51288412 |        |
| https://10.30.1.13:2379 | fd422379fda50e48 |  3.5.15 |  2.1 GB |     false |      false |        14 |   51288412 |           51288412 |        |
+-------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
```

#### Which objects are taking the space?

```bash
sudo -E etcdctl get /registry/configmaps/billing/ --prefix --keys-only | head -3
sudo -E etcdctl get /registry/configmaps --prefix --keys-only | grep -c registry
```

*`--keys-only` lists keys without the large values. Blank lines separate keys, so grep counts only real ones.*

```plaintext
/registry/configmaps/billing/app-config-2b7f9k4m6t

62417
```

---

## 4. Revisions, MVCC and resourceVersion

etcd never overwrites a value in place. It uses **MVCC**, multi version concurrency control. Every write anywhere in the store increments one global **revision** number, and the old version of the key is kept. This is what lets the API server serve watches from a past point and detect conflicting updates.

![Revisions and cleanup in two rows. First row, left to right: revision 100 with replicas 2, revision 205 with replicas 4, and revision 311 with replicas 6, the latest, highlighted yellow. Second row: compaction, highlighted yellow, keeps only revision 311 and drops older ones. Defrag frees the empty disk pages. Finally, in black, a smaller file sits under the quota.](../images/kubernetes-etcd-data-storage/1796029839687-110485142.png)

*Compaction forgets old versions. Defragmentation gives their space back to the file system.*

```bash
kubectl get deployment invoice-api -n billing -o jsonpath='{.metadata.resourceVersion}{"\n"}'
sudo -E etcdctl get /registry/deployments/billing/invoice-api --write-out=json | jq '.kvs[0] | {create_revision, mod_revision, version}'
```

*The object's resourceVersion is the etcd mod_revision of its key.*

```plaintext
51288390
{
  "create_revision": 18273641,
  "mod_revision": 51288390,
  "version": 214
}
```

- **create_revision:** the store revision when the key was first written.
- **mod_revision:** the revision of the latest change. Kubernetes exposes this as resourceVersion.
- **version:** how many times this one key has changed since creation.

---

## 5. Quota, Compaction and Defragmentation

Because old versions pile up, etcd needs two kinds of cleanup. **Compaction** deletes versions older than a given revision. The kube-apiserver does this for you every 5 minutes by default (`--etcd-compaction-interval`). **Defragmentation** rewrites the bbolt file so freed pages go back to the disk. Compaction alone does not shrink the file.

etcd also enforces a **space quota**, 2 GiB by default (`--quota-backend-bytes`). When the file crosses it, etcd raises a NOSPACE alarm and rejects all writes until the alarm is cleared. That is the exact error Harsh saw.

```bash
sudo -E etcdctl alarm list
rev=$(sudo -E etcdctl endpoint status --write-out=json | jq '.[0].Status.header.revision')
sudo -E etcdctl compact "$rev"
for ep in https://10.30.1.11:2379 https://10.30.1.12:2379 https://10.30.1.13:2379; do
  sudo -E etcdctl --endpoints="$ep" defrag
done
sudo -E etcdctl alarm disarm
```

*Check the alarm, compact to the current revision, defrag one member at a time, then clear the alarm. Defrag blocks that member while it runs, so never do all at once on a busy cluster.*

```plaintext
memberID:10276657743932975437 alarm:NOSPACE
compacted revision 51288412
Finished defragmenting etcd member[https://10.30.1.11:2379]
Finished defragmenting etcd member[https://10.30.1.12:2379]
Finished defragmenting etcd member[https://10.30.1.13:2379]
memberID:10276657743932975437 alarm:NOSPACE
```

`alarm disarm` prints the alarms it cleared. Disarming before freeing space is pointless, because etcd raises the alarm again on the next write.

| Setting or limit | Default | What to know |
|---|---|---|
| Space quota (--quota-backend-bytes) | 2 GiB | Can be raised; 8 GiB is the suggested ceiling |
| Max request size (--max-request-bytes) | 1.5 MiB | Why a ConfigMap or Secret is capped at 1 MiB |
| API server compaction interval | 5 minutes | Old revisions are dropped, the file does not shrink |
| Event TTL (--event-ttl on the API server) | 1 hour | Events expire through etcd leases |
| Heartbeat and election timeout | 100 ms and 1000 ms | Raise both together on slow cross zone links |

---

## 6. Encrypting Secrets at Rest

By default, Secrets are only base64 encoded before they reach etcd. Anyone with the etcd files or a snapshot can read them. Encryption at rest makes the API server encrypt chosen resources before writing them.

```yaml
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
  - resources:
      - secrets
    providers:
      - aescbc:
          keys:
            - name: key1
              secret: REPLACE_WITH_BASE64_32_BYTE_KEY
      - identity: {}
```

*Saved as /etc/kubernetes/enc/enc.yaml and passed with `--encryption-provider-config`. The first provider encrypts new writes; identity lets old plain values still be read. Generate the key with `head -c 32 /dev/urandom | base64`.*

Existing Secrets stay unencrypted until they are written again, so rewrite them all once, then check the raw value in etcd.

```bash
kubectl get secrets --all-namespaces -o json | kubectl replace -f -
sudo -E etcdctl get /registry/secrets/billing/db-password --print-value-only | head -c 23; echo
```

*Prints only the first 23 bytes, the prefix. The rest of the value is ciphertext.*

```plaintext
k8s:enc:aescbc:v1:key1:
```

> **Note**
> 
> For production, a KMS v2 provider backed by AWS KMS, Azure Key Vault or Google Cloud KMS is better than a static aescbc key, because the key never sits on the control plane disk. Managed services offer this as a setting.

---

## 7. Backup and Restore

A snapshot is a consistent copy of the whole etcd database. Take it from one healthy member, on a schedule, and store it off the cluster.

```bash
sudo -E etcdctl --endpoints=https://10.30.1.11:2379 snapshot save /var/backups/etcd-2026-11-30.db
sudo etcdutl snapshot status /var/backups/etcd-2026-11-30.db --write-out=table
```

*In etcd 3.5, snapshot status and restore moved to etcdutl, which works on files without a running server.*

```plaintext
Snapshot saved at /var/backups/etcd-2026-11-30.db
+----------+----------+------------+------------+
|   HASH   | REVISION | TOTAL KEYS | TOTAL SIZE |
+----------+----------+------------+------------+
| 7c1d39e2 | 51297734 |       9812 |     290 MB |
+----------+----------+------------+------------+
```

Restoring creates a brand new data directory and a new cluster identity. On kubeadm you stop the API server and etcd static Pods by moving their manifests out of `/etc/kubernetes/manifests`, run `etcdutl snapshot restore` with `--data-dir` pointing to a new folder on each member, point the etcd manifest at that folder, and move the manifests back. Practise this before you ever need it.

---

## 8. Harsh's Friday Night, Replayed Properly

Here is how Harsh got the cluster writable again, and what stopped it from happening twice. The recovery took 22 minutes once the cause was clear.

1. **Confirm the stage:** the error said *mvcc: database space exceeded*, so the problem was etcd's quota, not RBAC or admission.
2. **Take a snapshot first:** `etcdctl snapshot save` to a backup folder, so any mistake could be undone.
3. **Find the bulk:** counting keys by prefix showed 62,417 ConfigMaps, almost all old hash suffixed copies.
4. **Delete the unused ones:** keep each Deployment's current ConfigMap and delete the rest with the script below.
5. **Compact, defrag, disarm:** the database fell from 2.1 GB to 290 MB and writes resumed.
6. **Fix the source:** the team turned on automatic pruning in their GitOps tool and added an alert when etcd DB size crosses 1.2 GB.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="billing"
prefix="app-config"
in_use=$(kubectl get deployment invoice-api -n "$ns" -o jsonpath='{.spec.template.spec.volumes[*].configMap.name}')
kubectl get configmaps -n "$ns" -o name \
  | grep "^configmap/${prefix}-" \
  | grep -v "^configmap/${in_use}$" \
  | xargs -r -n 100 kubectl delete -n "$ns"
```

*Run on the Linux bastion host. Deletes old copies of one generated ConfigMap while keeping the one the Deployment uses. Checked with shellcheck.*

> 💡 **What changed**
> 
> etcd itself was healthy the whole time. It was doing its job by refusing writes before the disk filled. What changed was that Harsh now watched the database size, knew the difference between compaction and defragmentation, and stopped the pipeline from leaving garbage behind.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Secrets are only base64 encoded until you enable encryption at rest.
- Reality: compaction drops old versions, but only defrag shrinks the file.
- Reality: an even member count adds cost without adding fault tolerance.
- Reality: a restored snapshot loses every change made after it was taken.

**❌ Cons**

- Myth: Kubernetes Secrets are encrypted in etcd by default.
- Myth: once the API server compacts, the database file gets smaller.
- Myth: four etcd members are safer than three.
- Myth: a snapshot restore brings the cluster back exactly as it was a minute ago.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No alert on DB size | The NOSPACE alarm is the first warning | Alert at 60% of the quota |
| Defragmenting all members at once | The whole cluster pauses for writes | Defrag one member at a time, leader last |
| etcd on slow network disks | High fsync latency and leader elections | Use SSDs and watch WAL fsync latency |
| Backups stored on the control plane node | Lose the node and you lose the backup | Copy snapshots to object storage |
| Huge objects or endless generated ConfigMaps | Database grows until writes stop | Prune old objects and keep values small |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does etcd store in Kubernetes? | All cluster state under /registry keys, protobuf values, only the API server talks to it |
| Why 3 or 5 members? | Raft quorum is a majority; odd counts maximise failures tolerated |
| Where does resourceVersion come from? | etcd mod_revision; used for watches and optimistic concurrency |
| Compaction versus defragmentation? | Compaction drops old revisions; defrag rewrites the file to free disk |
| How do you back up a cluster? | etcdctl snapshot save, verify with etcdutl, store off cluster, practise restore |

#### A weak answer and a strong one

> etcd is the database of Kubernetes and we take backups of it.

> etcd is a Raft based key value store holding every object under /registry, written only by the API server. A write is committed when a quorum has fsynced it to the WAL, so I run three members on SSDs. Every write bumps a global revision, which Kubernetes exposes as resourceVersion. The API server compacts every five minutes, but only defrag shrinks the file, and crossing the 2 GiB quota stops all writes. I once cleared a NOSPACE alarm caused by 62,000 leftover ConfigMaps by deleting them, compacting, defragmenting each member and disarming the alarm.

The strong answer explains the write path, revisions and cleanup, and closes with a concrete recovery the candidate actually performed.

---

## 11. Try This Today

A free kind cluster is enough to explore etcd safely in about 30 minutes.

- **Create a cluster:** `kind create cluster --name etcdlab`.
- **List keys:** `kubectl -n kube-system exec etcd-etcdlab-control-plane -- etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key get /registry/namespaces --prefix --keys-only`.
- **Watch revisions:** edit a ConfigMap three times and compare its resourceVersion with mod_revision from etcdctl.
- **Snapshot:** run `snapshot save /var/lib/etcd/lab.db` through the same exec, then check its size and key count.

---

## 12. Key Takeaways

- etcd holds the whole cluster state as keys under /registry, and only the API server talks to it.
- A write is committed when a Raft quorum has it on disk, so run 3 or 5 members on fast SSDs.
- Every write bumps a global revision; resourceVersion is the key's mod_revision.
- Compaction drops old versions, defragmentation shrinks the file, and the 2 GiB default quota stops writes when crossed.
- Encrypt Secrets at rest and keep tested snapshots off the cluster.
- Next up is **kubelet Workflow**, which follows a scheduled Pod onto its node and shows how the kubelet turns it into running containers.
