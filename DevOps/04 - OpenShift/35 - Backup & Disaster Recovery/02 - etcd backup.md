# etcd backup

*OpenShift › Backup & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-etcd-backup

Esha ran the OpenShift platform team at an insurance company in Pune. The production cluster had 3 control plane nodes and 9 workers on VMware, running 180 deployments across 46 namespaces, including the claims portal that 40,000 agents used every day. Somebody had taken an etcd backup once, 41 days earlier, by following a blog post. The files were sitting in `/home/core/assets/backup` on master-1.

On a Tuesday afternoon a storage array failed and took down the datastore under master-1 and master-2. With two of three members gone, etcd lost quorum and the API server stopped answering. The only backup was on one of the dead disks. Esha's team rebuilt the cluster from scratch, re-synced apps from Git and recreated about 60 secrets by hand from old tickets. The claims portal was down for 16 hours.

The painful part was that a proper etcd backup takes about two minutes. What Esha's team lacked was not a tool but a habit: back up daily, copy the files off the node, and prove you can restore them. This lesson builds that habit.

![Map of this topic. At the top is etcd backup. Below it are six parts: what the backup holds, the snapshot plus static resources. Checks before backup, health, certificates and proxy. Manual backup with cluster-backup.sh. Off the node, copy, checksum and encrypt. Daily automation, a CronJob to NFS. And interview questions, what they really ask.](../images/openshift-etcd-backup/1796029479035-163983162.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an etcd Backup Actually Is

> 💡 **In one line**
> 
> An etcd backup in OpenShift is a point in time snapshot of the etcd key value store, plus the static pod resources of the control plane, taken with cluster-backup.sh on one control plane node so you can bring the cluster's state back after losing quorum or a bad change.

etcd is the database behind the Kubernetes API. Every Deployment, Secret, ConfigMap, Route, RoleBinding, operator setting and even the cluster version lives there. In OpenShift, etcd runs as static pods on the control plane nodes and is managed by the **etcd cluster operator**.

An etcd backup is not an application backup. It saves the *objects* that describe your apps, not the data inside their persistent volumes. If a database pod writes 200 GB to a PVC, the etcd snapshot remembers that the PVC exists, not what is in it. That is why etcd backups sit next to application backups in a real plan, and the next topic covers the second half.

> Lose etcd and you lose the cluster's memory. The worker nodes may still be running, but nothing can be changed or scheduled.

---

## 2. What Goes Into the Backup

OpenShift ships a script on every control plane node, `/usr/local/bin/cluster-backup.sh`. One run produces exactly two files, and you need both to restore.

![Flow from top to bottom: oc debug node starts a privileged pod on a control plane node. chroot /host lets you use the node's own tools. cluster-backup.sh, highlighted in yellow, snapshots etcd over port 2379. It writes two files: snapshot_TIME.db, which holds every object in the cluster, and static_kuberesources_TIME.tar.gz, which holds the static pod manifests and keys. Both land in /home/core/assets/backup, which is still on the same node.](../images/openshift-etcd-backup/1796029479865-986884120.png)

*One script, two files, and both are still on the node until you move them.*

| File | What it contains | Why you need it |
|---|---|---|
| snapshot_TIMESTAMP.db | A full etcd snapshot: all API objects, secrets, config | This is the cluster state you restore |
| static_kuberesources_TIMESTAMP.tar.gz | Static pod manifests for etcd, kube-apiserver, controller manager and scheduler, plus their secrets | Restore needs the matching control plane revision |
| Encryption keys inside the tar.gz | Present when etcd encryption is turned on | Without them the encrypted secrets in the snapshot are unreadable |

> **Note**
> 
> If etcd encryption is enabled, Red Hat recommends storing the tar.gz separately from the snapshot, because together they give anyone full access to every secret. You still need both files at restore time, so separate storage does not mean separate retention.

---

## 3. Checks Before You Take a Backup

A backup of a broken cluster is a broken backup. Spend one minute on these checks first.

- **Wait 24 hours after install:** the first certificate rotation happens about a day after installation. A backup taken before it contains certificates that will soon expire.
- **Check etcd health:** the etcd operator should be Available and not Degraded, and all members should be up.
- **Mind the proxy:** if the cluster uses a cluster wide proxy, export `HTTP_PROXY`, `HTTPS_PROXY` and `NO_PROXY` in the debug shell before running the script. `oc get proxy cluster -o yaml` shows the values.
- **Pick a quiet hour:** a snapshot is heavy on disk I/O, so schedule it outside peak traffic.

```bash
oc get clusteroperator etcd
oc get etcd cluster -o jsonpath='{.status.conditions[?(@.type=="EtcdMembersAvailable")].message}{"\n"}'
```

*Operator status first, then the member count reported by the etcd operator.*

On a three node control plane running OpenShift 4.18 the output looks like this; your version and age will differ.

```plaintext
NAME   VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
etcd   4.18.24   True        False         False      52d
3 members are available
```

---

## 4. Taking a Manual Backup Step by Step

You only need to run the backup on **one** control plane node. Every member holds the same data, so one snapshot represents the whole cluster.

1. **List control plane nodes:** `oc get nodes -l node-role.kubernetes.io/master`.
2. **Open a root debug shell:** `oc debug --as-root node/master-0.ocp.insure.internal`.
3. **Switch to the host:** `chroot /host`, so you use the node's own binaries and paths.
4. **Export proxy variables** if the cluster uses a proxy.
5. **Run the script** with a target directory.
6. **Check that both files exist** and note the size.

```bash
oc debug --as-root node/master-0.ocp.insure.internal
chroot /host
/usr/local/bin/cluster-backup.sh /home/core/assets/backup
ls -lh /home/core/assets/backup
```

*Run these one at a time. The second and third lines run inside the debug pod.*

On OpenShift 4.18 the script prints something like this. The long JSON log lines from etcdctl are trimmed here.

```plaintext
found latest kube-apiserver: /etc/kubernetes/static-pod-resources/kube-apiserver-pod-14
found latest kube-controller-manager: /etc/kubernetes/static-pod-resources/kube-controller-manager-pod-9
found latest kube-scheduler: /etc/kubernetes/static-pod-resources/kube-scheduler-pod-8
found latest etcd: /etc/kubernetes/static-pod-resources/etcd-pod-5
Snapshot saved at /home/core/assets/backup/snapshot_2026-11-28_020002.db
{"hash":2841756093,"revision":48211907,"totalKey":21458,"totalSize":187105280}
snapshot db and kube resources are successfully saved to /home/core/assets/backup

total 179M
-rw-------. 1 root root 179M Nov 28 02:00 snapshot_2026-11-28_020002.db
-rw-------. 1 root root  86K Nov 28 02:00 static_kuberesources_2026-11-28_020002.tar.gz
```

The JSON line is worth reading. `totalKey` is the number of keys and `totalSize` is the database size in bytes, about 179 MB here. If tomorrow's backup is 4 MB, something is wrong.

---

## 5. Getting the Backup Off the Node

This is the step Esha's team skipped. A backup that lives on a control plane node dies with that node. Copy it somewhere that does not share the same disk, datastore or even data centre.

```bash
chown -R core:core /home/core/assets/backup
exit
exit
scp -r core@10.20.0.11:/home/core/assets/backup ./etcd-2026-11-28
sha256sum ./etcd-2026-11-28/* > ./etcd-2026-11-28/SHA256SUMS
```

*Inside the debug shell, hand the files to the core user. Back on the bastion host, copy them with the SSH key used at install, then record checksums.*

```plaintext
snapshot_2026-11-28_020002.db                 100%  179MB 112.4MB/s   00:01
static_kuberesources_2026-11-28_020002.tar.gz 100%   86KB  41.2MB/s   00:00
```

From the bastion, push the folder to object storage or a backup server, encrypted. Many teams use an S3 bucket with versioning and object lock, or an on premises NFS or MinIO box in a different rack.

---

## 6. Automating Daily Backups

Manual backups get forgotten, exactly like the 41 day old one. A common pattern is a Kubernetes CronJob that does what `oc debug node` does: a privileged pod on a control plane node, with the host file system mounted, running the same script.

```bash
oc new-project etcd-backup
oc create serviceaccount etcd-backup -n etcd-backup
oc adm policy add-scc-to-user privileged -z etcd-backup -n etcd-backup
```

*The pod needs the privileged SCC to mount the host and use chroot. Keep this project locked down to cluster admins.*

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: etcd-backup
  namespace: etcd-backup
spec:
  schedule: "0 2 * * *"
  timeZone: "Asia/Kolkata"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 3
  jobTemplate:
    spec:
      backoffLimit: 0
      template:
        spec:
          serviceAccountName: etcd-backup
          restartPolicy: Never
          hostNetwork: true
          hostPID: true
          nodeSelector:
            node-role.kubernetes.io/master: ""
          tolerations:
            - key: node-role.kubernetes.io/master
              operator: Exists
              effect: NoSchedule
          containers:
            - name: backup
              image: registry.access.redhat.com/ubi9/ubi:latest
              command: ["/bin/bash", "-c"]
              args:
                - |
                  set -euo pipefail
                  STAMP="$(date +%F_%H%M)"
                  chroot /host /usr/local/bin/cluster-backup.sh "/home/core/assets/backup/$STAMP"
                  cp -r "/host/home/core/assets/backup/$STAMP" /backup/
                  chroot /host rm -rf "/home/core/assets/backup/$STAMP"
                  find /backup -mindepth 1 -maxdepth 1 -type d -mtime +7 -exec rm -rf {} +
              securityContext:
                privileged: true
                runAsUser: 0
              volumeMounts:
                - name: host
                  mountPath: /host
                - name: backup
                  mountPath: /backup
          volumes:
            - name: host
              hostPath:
                path: /
                type: Directory
            - name: backup
              nfs:
                server: 10.20.0.50
                path: /exports/etcd-backups

```

*Runs at 2 AM India time, writes the backup on the node, copies it to an NFS share outside the cluster, cleans the node and keeps 7 days on NFS.*

Key fields explained:

- **timeZone:** lets the schedule read in IST instead of UTC.
- **concurrencyPolicy: Forbid:** stops two backups running at once if one is slow.
- **nodeSelector and tolerations:** place the pod on a control plane node despite its NoSchedule taint.
- **hostNetwork and hostPID:** match what the debug pod gets, so the script can reach etcd on the node's own address.
- **nfs volume:** points at storage outside the cluster, so the backup survives the cluster.

![Daily backup flow. First row: a CronJob fires at 2 AM IST daily, starts a privileged pod on a control plane node, and the pod runs cluster-backup.sh, highlighted in yellow, which writes two files. Second row: the files are copied to NFS outside the cluster, highlighted in yellow, then old copies are pruned so 7 days are kept, and finally a quarterly restore drill proves the backups work.](../images/openshift-etcd-backup/1796029480737-944436567.png)

*The backup is only finished when it is off the cluster and has been restored at least once.*

> **Note**
> 
> OpenShift also has a built in automated etcd backup feature using an EtcdBackup or Backup custom resource. In many 4.x releases it has been a Technology Preview behind the TechPreviewNoUpgrade feature set, which blocks minor upgrades and cannot be turned off. Check its status for your exact version before relying on it in production.

---

## 7. Keeping Backups Useful: Retention, Security and Restore Drills

| Practice | Suggested setting | Reason |
|---|---|---|
| Frequency | Daily, plus one right before every upgrade | Upgrades are the most common reason to roll back |
| Retention | 7 daily and 4 weekly copies | Lets you go back past a change noticed late |
| Location | Outside the cluster and its storage | A dead datastore must not take the backup with it |
| Access | Cluster admins only, encrypted at rest | The snapshot contains every secret in the cluster |
| Testing | Restore drill on a lab cluster every quarter | An untested backup is only a hope |
| Alerting | Alert if the CronJob fails or the file is far smaller than usual | Silent failures are the real danger |

Restoring uses a companion script, `cluster-restore.sh`, run on one recovery control plane host with the backup directory. The exact restore procedure has changed across 4.x releases, so always follow the documentation for your version. Restore puts the cluster back to the moment of the snapshot, so anything created after it is gone from the API.

> 💡 **What changed for Esha**
> 
> Six months later, Esha's team ran a quarterly drill. They took last night's 2 AM backup from NFS, restored it onto a lab cluster with the same version and had the API answering in 47 minutes. When a failed upgrade later corrupted one etcd member in production, nobody panicked. The fix was a known runbook, not a 16 hour rebuild.

---

## 8. Common Myths

**✅ Pros**

- Reality: an etcd snapshot saves API objects only; PVC data needs an application backup tool.
- Reality: one snapshot from any healthy member covers the whole cluster.
- Reality: three etcd members protect against one node failing, not against bad changes or losing two nodes.
- Reality: a restore takes the whole cluster back in time, so it is a last resort.

**❌ Cons**

- Myth: an etcd backup also saves the data in my databases.
- Myth: you must back up every control plane node separately.
- Myth: three control plane nodes mean you never need a backup.
- Myth: restoring etcd is a safe way to undo one deleted Deployment.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving backups in /home/core/assets/backup | The backup dies with the node | Copy off the cluster every time |
| Keeping only the .db file | Restore fails without the matching static resources | Store and retain both files together |
| Backing up right after install | Certificates in the backup expire soon | Wait for the first rotation, about 24 hours |
| Ignoring the proxy | The script cannot pull what it needs and fails | Export proxy variables in the debug shell |
| Never testing a restore | You discover a bad backup during the outage | Run a restore drill on a lab cluster |
| Using etcd restore for a single deleted object | Every change since the backup is lost | Recreate it from Git or an app backup |

---

## 10. Interview Questions on This Topic

Platform and SRE roles on OpenShift almost always ask about etcd, usually right after questions on upgrades.

| Question | What a strong answer includes |
|---|---|
| How do you back up etcd in OpenShift? | oc debug node, chroot /host, cluster-backup.sh, two files, copy off the node |
| What does the backup not cover? | Persistent volume data and anything outside the API |
| How many nodes do you back up? | One healthy control plane node is enough |
| When must you take one? | Daily, and always right before an upgrade |
| Why protect the files so carefully? | The snapshot holds every secret; the tar.gz may hold encryption keys |
| When would you restore etcd? | Lost quorum or a broken control plane, not a single deleted object |

#### A weak answer and a strong one

> We take etcd snapshots with etcdctl so we can recover the cluster if something goes wrong.

> On OpenShift we run cluster-backup.sh on one control plane node through oc debug. It writes the etcd snapshot and the static kube resources tar, and we need both. A CronJob runs it at 2 AM, copies the files to NFS outside the cluster and keeps 7 days. We also take one before every upgrade, and every quarter we restore a backup on a lab cluster to prove it works.

The strong answer names the real OpenShift script, knows there are two files, moves them off the cluster and mentions testing. Interviewers listen for that last part because most teams skip it.

---

## 11. Try This Today

You can practise the core idea for free on your laptop with plain etcd in a container, in about 15 minutes. If you have OpenShift Local (CRC) running, also try the real script with `oc debug node/crc`.

```bash
podman run -d --name etcd -p 2379:2379 quay.io/coreos/etcd:v3.5.17 etcd --advertise-client-urls http://0.0.0.0:2379 --listen-client-urls http://0.0.0.0:2379
podman exec etcd etcdctl put /demo/claims-portal replicas=3
podman exec etcd etcdctl get /demo/claims-portal
podman exec etcd etcdctl snapshot save /tmp/snap.db
```

*Docker works the same way: replace podman with docker.*

The put command prints OK, get prints the key and value, and snapshot save prints a few JSON log lines ending with the saved path. Without the log lines it looks like this:

```plaintext
OK
/demo/claims-portal
replicas=3
Snapshot saved at /tmp/snap.db
```

Next run `podman exec etcd etcdutl snapshot status /tmp/snap.db -w table`. It shows the hash, revision, total keys and total size of the snapshot, the same fields the OpenShift script printed in its JSON line.

- **Then:** delete the key with `etcdctl del /demo/claims-portal` and confirm it is gone.
- **Restore:** run `etcdutl snapshot restore /tmp/snap.db --data-dir /tmp/restored` inside the container and look at the new data directory.
- **Write it down:** a five line runbook: where backups go, how often, who can read them and how you test them.

---

## 12. Key Takeaways

- etcd holds the entire state of the cluster API, and losing quorum stops all changes.
- On OpenShift, run cluster-backup.sh on one control plane node; it writes a snapshot and a static resources tar.gz, and restore needs both.
- Check etcd health, wait for the first certificate rotation and handle the proxy before backing up.
- A backup is finished only when it is off the cluster, encrypted, retained and tested with a restore drill.
- Back up daily and right before every upgrade, and never use an etcd restore to undo one small mistake.
- Next up is **Application backup**, which covers saving namespaces and persistent volume data with OADP so individual apps can be restored without touching etcd.
