# Disaster recovery

*OpenShift › High Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-disaster-recovery-2

Advik was a platform engineer at a lending company in Mumbai that runs its loan and EMI apps on OpenShift 4.17 on AWS. The cluster was built for high availability: three control plane nodes in three zones, workers spread evenly, every app zone aware. One Thursday afternoon, a cleanup script meant to terminate old test instances by tag matched two of the three control plane EC2 instances and terminated both.

With only one etcd member left out of three, etcd lost quorum and the API server stopped answering. The apps on the workers kept serving, so for a while nothing looked wrong. Then at 6:10 PM a worker failed during the evening EMI payment rush, and nothing could replace its pods, because the control plane was gone. About 31,000 customers saw timeouts. The last etcd backup was 19 days old and sat on the local disk of one of the terminated machines. It took nine hours, a Red Hat support case and a careful recovery from the surviving member's data to get the API back.

![Map of this topic. At the top is a black header node, Disaster recovery, pointing to six parts in a dashed box. HA versus DR, RPO and RTO. Restore cluster state, cluster-restore.sh. The disaster scenarios and the tool for each. Apps with OADP, to another region. etcd backups and quorum checks. And interview questions, Advik's 9 hour night.](../images/openshift-disaster-recovery-2/1796029417463-680318594.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. HA Versus Disaster Recovery

> 💡 **In one line**
> 
> Disaster recovery is the planned, tested way to bring a cluster and its applications back after a failure that high availability cannot absorb, such as lost etcd quorum, a destructive change or a whole region going down, within an agreed data loss limit (RPO) and downtime limit (RTO).

Everything earlier in this module was high availability: replicas, failure domains, zone spreading. HA handles failures you expect, automatically, in seconds or minutes. DR handles the failures HA cannot, and it usually involves a human following a runbook. Advik's cluster had excellent HA and no DR.

|  | High availability | Disaster recovery |
|---|---|---|
| Handles | A node, a pod or one zone failing | Lost quorum, deleted data, a bad change, a lost region |
| How | Redundancy that is already running | Backups, restore procedures, a second cluster |
| Who acts | Kubernetes controllers, automatically | An engineer following a tested runbook |
| Measured by | Uptime percentage | RPO: how much data you can lose. RTO: how long you can be down |
| Example | A zone outage costs one third of capacity | Restore etcd from a 6 hour old backup in 60 minutes |

---

## 2. The Disaster Scenarios and the Tool for Each

Different disasters need different tools. Picking the wrong one, such as restoring all of etcd to bring back one deleted namespace, turns a small problem into a big one.

| What broke | Does HA cover it? | Recovery path |
|---|---|---|
| One control plane node or etcd member | Yes, quorum of 2 holds | Replace the member and machine; no restore |
| Two of three control plane nodes | No, quorum lost and API down | Restore etcd from a backup on one surviving host |
| Destructive cluster wide change | No, the bad change is replicated | Restore to a previous cluster state, as a last resort |
| An app namespace deleted or data corrupted | No | OADP restore of only those namespaces |
| Cluster shut down past certificate expiry | No | Approve pending node CSRs per the docs procedure |
| Whole region lost | No | A second cluster in another region plus OADP or ODF Regional DR |

![Decision tree. A black node at the top asks what broke, check etcd and the API. It splits into three white nodes side by side. One member down, quorum still holds, leads to the yellow node: replace the member, no restore needed. Quorum lost or a bad cluster change leads to the yellow node: restore etcd from a backup. Apps or data deleted or corrupted leads to the yellow node: OADP Restore, only those namespaces.](../images/openshift-disaster-recovery-2/1796029418223-10185019.png)

*Start every DR call by asking what actually broke, then pick the smallest tool that fixes it.*

---

## 3. etcd Backups and Quorum Checks

etcd holds every object in the cluster: Deployments, Secrets, routes, operators, RBAC. OpenShift ships a script on every control plane node that saves an etcd snapshot plus the static pod resources needed to restore it. Run it from one control plane node only.

```bash
oc debug --as-root node/ip-10-0-12-41.ap-south-1.compute.internal
chroot /host
/usr/local/bin/cluster-backup.sh /home/core/assets/backup
```

*Open a root debug shell on a control plane node, switch to the host file system and run the backup script.*

On an OpenShift 4.17 control plane node the end of the output looks like this; the numbers will differ.

```plaintext
found latest kube-apiserver: /etc/kubernetes/static-pod-resources/kube-apiserver-pod-12
found latest kube-controller-manager: /etc/kubernetes/static-pod-resources/kube-controller-manager-pod-8
found latest kube-scheduler: /etc/kubernetes/static-pod-resources/kube-scheduler-pod-7
found latest etcd: /etc/kubernetes/static-pod-resources/etcd-pod-9
Snapshot saved at /home/core/assets/backup/snapshot_2026-11-30_020004.db
snapshot db and kube resources are successfully saved to /home/core/assets/backup
```

The folder now holds two files: `snapshot_<timestamp>.db` and `static_kuberesources_<timestamp>.tar.gz`. You need both. A backup that stays on the node dies with the node, which is exactly what happened to Advik. This script, run from a bastion every six hours by a cron job, takes the backup, copies it off the node and stores it in another region.

```bash
#!/usr/bin/env bash
set -euo pipefail
node="${1:?usage: etcd-backup.sh <control plane node name>}"
stamp="$(date +%Y%m%d-%H%M)"
dir="/home/core/assets/backup/${stamp}"
ip="$(oc get node "$node" -o jsonpath='{.status.addresses[?(@.type=="InternalIP")].address}')"
oc debug --as-root "node/${node}" -- chroot /host sh -c "/usr/local/bin/cluster-backup.sh ${dir} && chown -R core:core ${dir}"
scp -r "core@${ip}:${dir}" "./${stamp}"
aws s3 cp --recursive "./${stamp}" "s3://lendx-ocp-etcd-backups-hyd/mum-prod/${stamp}/" --sse aws:kms --region ap-south-2
rm -rf "./${stamp}"
```

*etcd-backup.sh: back up, copy to the bastion over SSH, upload to an encrypted bucket in Hyderabad, then clean up locally. The bastion needs SSH access to the control plane nodes.*

> **Note**
> 
> Treat etcd backups like the crown jewels. The snapshot contains every Secret in the cluster, so the bucket needs encryption, tight IAM and no public access. Also keep the OpenShift version with each backup, because a restore must use a backup from the same z-stream release.

#### Is quorum healthy right now?

The etcd operator reports member health as a condition. This is the first command in any control plane incident.

```bash
oc get etcd -o=jsonpath='{range .items[0].status.conditions[?(@.type=="EtcdMembersAvailable")]}{.message}{"\n"}{end}'
```

```plaintext
2 of 3 members are available, ip-10-0-44-130.ap-south-1.compute.internal is unhealthy
```

Two of three is degraded but still has quorum: replace the member, do not restore. For more detail, open a shell in a healthy etcd pod and ask etcd directly.

```bash
oc rsh -n openshift-etcd etcd-ip-10-0-12-41.ap-south-1.compute.internal
etcdctl member list -w table
etcdctl endpoint health --cluster
```

```plaintext
+------------------+---------+--------------------------------------------+--------------------------+--------------------------+------------+
|        ID        | STATUS  |                    NAME                    |        PEER ADDRS        |       CLIENT ADDRS       | IS LEARNER |
+------------------+---------+--------------------------------------------+--------------------------+--------------------------+------------+
| 2b8c1e6f4d7a9035 | started | ip-10-0-12-41.ap-south-1.compute.internal  | https://10.0.12.41:2380  | https://10.0.12.41:2379  |      false |
| 7e04d9a1c3b65f28 | started | ip-10-0-44-130.ap-south-1.compute.internal | https://10.0.44.130:2380 | https://10.0.44.130:2379 |      false |
| c91f5a2e8b0d4763 | started | ip-10-0-71-58.ap-south-1.compute.internal  | https://10.0.71.58:2380  | https://10.0.71.58:2379  |      false |
+------------------+---------+--------------------------------------------+--------------------------+--------------------------+------------+
https://10.0.12.41:2379 is healthy: successfully committed proposal: took = 8.912ms
https://10.0.71.58:2379 is healthy: successfully committed proposal: took = 10.274ms
https://10.0.44.130:2379 is unhealthy: failed to commit proposal: context deadline exceeded
Error: unhealthy cluster
```

---

## 4. Restoring to a Previous Cluster State

When quorum is gone, or a destructive change has been replicated to every member, you restore etcd from a backup. Red Hat's documentation calls this a destructive, last resort action, because everything created after the backup is lost from the cluster's view. The exact steps change between releases, so always follow the page for your version. The shape is the same:

1. **Confirm it is needed:** if two members are healthy, replace the third instead.
2. **Pick a recovery host:** one healthy control plane node with SSH access. Copy the backup folder to `/home/core/assets/backup` on it.
3. **Stop the other control plane hosts:** on each, move the etcd, kube-apiserver, kube-controller-manager and kube-scheduler static pod manifests out of `/etc/kubernetes/manifests` and move `/var/lib/etcd` aside.
4. **Run the restore** on the recovery host with `cluster-restore.sh`, then restart the kubelet on every control plane host.
5. **Approve pending CSRs** so nodes can rejoin, after checking they come from your own nodes.
6. **Force a fresh etcd rollout** so all members rebuild from the restored one, and wait for the control plane operators to settle.

```bash
sudo -E /usr/local/bin/cluster-restore.sh /home/core/assets/backup
sudo systemctl restart kubelet.service
```

*On the recovery host. Restart the kubelet on the other control plane hosts as well.*

```bash
oc get csr
oc adm certificate approve csr-8vnps
oc patch etcd cluster -p='{"spec": {"forceRedeploymentReason": "recovery-'"$(date --rfc-3339=ns)"'"}}' --type=merge
oc get clusteroperators etcd kube-apiserver kube-controller-manager kube-scheduler
```

*Approve each pending CSR by name, force the etcd redeployment, then watch the operators.*

```plaintext
NAME                      VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
etcd                      4.17.12   True        False         False      7m
kube-apiserver            4.17.12   True        True          False      52s     NodeInstallerProgressing: 2 nodes are at revision 14; 1 node is at revision 15
kube-controller-manager   4.17.12   True        False         False      4m
kube-scheduler            4.17.12   True        False         False      4m
```

When every operator shows AVAILABLE True and PROGRESSING False, replace the lost control plane machines. On clusters with an active ControlPlaneMachineSet, the replacement machines are created in the right failure domains for you.

---

## 5. Bringing Apps Back With OADP

An etcd backup restores the whole cluster to one moment. It does not include persistent volume data, and it cannot bring back one namespace on its own. For applications, OpenShift API for Data Protection (OADP), Red Hat's operator built on Velero, backs up chosen namespaces with their volumes to object storage. Advik's team keeps that bucket in the Hyderabad region, so a Mumbai disaster cannot take the backups with it.

```yaml
apiVersion: velero.io/v1
kind: Schedule
metadata:
  name: lending-daily
  namespace: openshift-adp
spec:
  schedule: "30 20 * * *"
  template:
    includedNamespaces:
    - lending
    - kyc
    defaultVolumesToFsBackup: true
    storageLocation: dpa-dr-1
    ttl: 720h0m0s
```

*Runs at 20:30 UTC, which is 2 AM IST. defaultVolumesToFsBackup copies volume data with the node agent into the bucket. dpa-dr-1 is the backup location the DataProtectionApplication named dpa-dr creates.*

```bash
oc get backups.velero.io -n openshift-adp
```

```plaintext
NAME                           AGE
lending-daily-20261129203004   13h
lending-daily-20261128203002   37h
lending-daily-20261127203011   2d13h
```

To restore, create a Restore object that names a backup. On a recovery cluster in Hyderabad, OADP is installed with the same bucket as its backup location, so it sees the same backups.

```yaml
apiVersion: velero.io/v1
kind: Restore
metadata:
  name: lending-restore-1130
  namespace: openshift-adp
spec:
  backupName: lending-daily-20261129203004
  includedNamespaces:
  - lending
  restorePVs: true
```

![Two rows of steps. Top row: a Schedule at 2 AM backs up the lending and kyc namespaces. Velero with Kopia copies the objects and volume data. They land in an S3 bucket in Hyderabad, ap-south-2, shown in yellow. The bucket leads to the bottom row: a recovery cluster whose OADP reads the same bucket. A Restore CR brings back the namespaces and volumes. The final black node: the lending app is serving again.](../images/openshift-disaster-recovery-2/1796029418966-148435895.png)

*Backups leave the region every night, so a recovery cluster elsewhere can restore from them.*

---

## 6. Advik's Runbook, Replayed

After the incident, Advik wrote targets first and tooling second: control plane RPO 6 hours and RTO 2 hours, lending data RPO 24 hours from OADP, plus database replication for anything tighter. Three months later the team ran a drill on a staging cluster built the same way.

1. **Break it on purpose:** terminated two of the three staging control plane instances.
2. **Diagnose in two minutes:** the API timed out; on the surviving node, etcd logs showed it could not reach its peers.
3. **Fetch the backup:** the latest etcd backup from the Hyderabad bucket was 4 hours old.
4. **Restore:** followed the version specific runbook with cluster-restore.sh on the surviving host; the API answered after 26 minutes.
5. **Rebuild:** the ControlPlaneMachineSet created two new control plane machines in their zones; etcd showed 3 of 3 members after 38 minutes.
6. **Check apps:** objects created in the last 4 hours were redeployed from GitOps; volume data was never touched by the etcd restore.

> 💡 **What changed**
> 
> The cluster design was identical to the night of the incident. What changed was a backup that lived somewhere else, a runbook written before it was needed, and a team that had already done it once. Nine hours became 38 minutes.

---

## 7. Common Myths

**✅ Pros**

- Reality: HA covers expected failures; quorum loss and deleted data need DR.
- Reality: an etcd backup has no volume data and rolls back the whole cluster.
- Reality: a backup on the node it protects is lost with that node.
- Reality: an untested restore is a guess; only a drill gives you a real RTO.

**❌ Cons**

- Myth: three control plane nodes mean we do not need DR.
- Myth: etcd backups are the way to recover a deleted app.
- Myth: running cluster-backup.sh once a week on the node is enough.
- Myth: we have backups, so we can recover.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping etcd backups on control plane disks | The backup dies with the node | Copy every backup to object storage in another region |
| Restoring etcd for one deleted namespace | The whole cluster rolls back to the backup time | Use an OADP restore for namespaces |
| Restoring when two members are healthy | A destructive action where a member replacement was enough | Check EtcdMembersAvailable first |
| Restoring a backup from another version | The restore fails or the cluster breaks | Store the OpenShift version with each backup |
| Never running a drill | The runbook fails on the worst night | Drill on staging every quarter and time it |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between HA and DR? | Automatic redundancy versus a tested recovery process, measured by RPO and RTO |
| How do you back up an OpenShift control plane? | cluster-backup.sh on one control plane node, snapshot plus static resources, copied off cluster |
| Two of three masters are gone. What now? | Quorum lost, so restore from the latest backup on the surviving host, then rebuild members |
| Someone deleted a namespace. Restore etcd? | No; restore that namespace with OADP |
| How do you prove your DR works? | Scheduled drills with measured RTO and RPO against targets |

#### A weak answer and a strong one

> We have three masters and take etcd backups, so if anything happens we just restore the backup.

> I separate the cases. One lost member keeps quorum, so I replace it. Lost quorum or a destructive cluster change means restoring etcd from a cluster-backup.sh snapshot that I copy every six hours to another region, with the version recorded. Apps and volumes come back through OADP restores of single namespaces. Our last drill restored the control plane in 38 minutes against a 2 hour RTO.

The strong answer picks the right tool per scenario, knows where backups live and quotes a measured number from a drill.

---

## 10. Try This Today

OpenShift Local runs a single node OpenShift cluster on a laptop with a free Red Hat developer account. It is enough to practise the backup half in about an hour.

- **Start it:** install OpenShift Local, run `crc setup` then `crc start`, and log in as kubeadmin.
- **Check etcd:** run the EtcdMembersAvailable command from section 3. A single node cluster shows one member.
- **Take a backup:** `oc debug --as-root node/crc`, then `chroot /host` and `/usr/local/bin/cluster-backup.sh /home/core/assets/backup`, and list the two files it creates.
- **Write the runbook:** a one page table of the scenarios from section 2 with your own RPO and RTO for each, and where the backups will live.

---

## 11. Key Takeaways

- HA absorbs expected failures automatically; DR is a tested process for the failures HA cannot absorb.
- Pick the smallest tool: replace a member, restore etcd, or restore namespaces with OADP.
- cluster-backup.sh saves a snapshot and static resources; copy both off the cluster and record the version.
- Check EtcdMembersAvailable before any restore, because restoring etcd is destructive.
- Only a timed drill tells you your real RTO.
- Next up is **CPU optimization**, which moves from surviving failures to running workloads efficiently, starting with how OpenShift requests, limits and node CPU really work.
