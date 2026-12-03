# Disaster recovery architecture

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-disaster-recovery-architecture

Esha was an SRE at a lending company in Chennai. Its loan origination platform ran on an OpenShift cluster in the company's own data centre, with about 40 namespaces and OpenShift Data Foundation (ODF) for storage. There was a disaster recovery plan. It was a wiki page last edited two years earlier, and it said "restore from nightly backup".

One Tuesday a firmware update on the storage hardware went wrong and corrupted the disks under the cluster. Esha's team found that the nightly backups had been failing quietly on two namespaces for weeks, and nobody had ever practised a restore. Getting the loan service back took 11 hours. Six hours of work was lost, and branch staff had to re-enter 4,200 loan applications by hand. The auditors then set a clear target for the loan service: back within 1 hour, and never lose more than 15 minutes of data. This lesson follows how Esha built a disaster recovery architecture that actually met it.

![Map of this topic. A black header node reads Disaster recovery architecture and points to six parts. RTO and RPO, time and data loss. OADP backups, namespaces and volumes. What can go wrong, five kinds of disaster. ODF Regional DR, mirroring with RHACM. etcd backups, cluster state snapshots. And interview questions, what they really ask.](../images/openshift-disaster-recovery-architecture/1796022840981-389612630.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Disaster Recovery Architecture Means

> 💡 **In one line**
> 
> Disaster recovery architecture is the set of backups, replicas, standby clusters and tested runbooks that bring your OpenShift workloads and data back after a major failure, within a recovery time (RTO) and a data loss limit (RPO) the business has agreed to.

Two numbers drive every DR decision.

- **RTO, recovery time objective:** how long the service may be down. Esha's target for the loan service was 1 hour.
- **RPO, recovery point objective:** how much recent data you may lose, measured in time. Esha's target was 15 minutes.

DR is not the same as high availability. High availability keeps you running through small failures, like a node or a zone dying, usually without anyone noticing. Disaster recovery is for the big ones, where the whole cluster, its storage or its data is gone or untrustworthy, and a human decides to recover somewhere else or from an earlier point in time.

> High availability is about not falling down. Disaster recovery is about getting up again.

---

## 2. What Can Actually Go Wrong

Each kind of disaster needs a different protection. A replica protects you from losing a site, but it happily copies a deleted table or ransomware encrypted files to the other side within minutes.

| Disaster | Example | What protects you |
|---|---|---|
| Site or region loss | Power or network gone at the Chennai data centre | A DR cluster with replicated storage |
| Storage corruption | Firmware bug corrupts volumes | Point in time backups stored off the cluster |
| Human error | oc delete project loans on the wrong context | OADP backups and GitOps for manifests |
| Control plane failure | Failed upgrade, etcd quorum lost | etcd backup and the documented restore procedure |
| Ransomware or a bad actor | Data encrypted or deleted on purpose | Immutable, separately owned backup copies |

So a real DR design has layers. Esha settled on three: etcd snapshots for the cluster itself, OADP backups for applications and their volumes, and ODF Regional DR to a second data centre in Hyderabad for the services with the tightest targets.

---

## 3. Picking a DR Tier for Each App

Not every app needs the same protection. Esha sorted all 40 namespaces into tiers instead of buying the most expensive option for everything.

| Tier | How it works | Typical RTO | Typical RPO | Used for |
|---|---|---|---|---|
| Backup and restore | OADP backups to object storage, restore to any cluster | Hours | Hours (backup interval) | Internal tools, reports |
| Pilot light | DR cluster ready, data replicated, apps not running | 30 to 60 minutes | Minutes | Customer portal |
| Warm standby | DR cluster runs apps at small scale, data replicated | Minutes | Minutes | Loan origination |
| Active active | Both sites serve users and write data | Near zero | Near zero | Rarely worth it on premises |

The loan service went into warm standby. Everything, including the loan service, also got regular backups, because replication is not a backup.

---

## 4. Layer One: etcd Backups for the Cluster Itself

etcd holds every object in the cluster: deployments, secrets, routes, operators. OpenShift ships a script on every control plane node that saves an etcd snapshot plus the static pod resources. You run it from a debug pod on one control plane node.

```bash
oc debug --as-root node/master-0.ocp-chennai.example.in
chroot /host
/usr/local/bin/cluster-backup.sh /home/core/assets/backup
```

*Open a root shell on a control plane node, switch to the host file system, then run the backup script.*

On an OpenShift 4.20 control plane node the output looks like this, trimmed; your pod revisions and timestamps will differ.

```plaintext
found latest kube-apiserver: /etc/kubernetes/static-pod-resources/kube-apiserver-pod-14
found latest kube-controller-manager: /etc/kubernetes/static-pod-resources/kube-controller-manager-pod-9
found latest kube-scheduler: /etc/kubernetes/static-pod-resources/kube-scheduler-pod-8
found latest etcd: /etc/kubernetes/static-pod-resources/etcd-pod-11
Snapshot saved at /home/core/assets/backup/snapshot_2026-11-30_020001.db
snapshot db and kube resources are successfully saved to /home/core/assets/backup
```

Two files land in that folder: `snapshot_<timestamp>.db` and `static_kuberesources_<timestamp>.tar.gz`. Esha runs this daily from a scheduled job and copies both files off the node to the backup bucket, because a backup that lives only on the cluster dies with the cluster.

> **Note**
> 
> An etcd backup restores the same cluster to an earlier state, for example after a failed upgrade or lost quorum. It is not a tool for moving apps to a new cluster, and it does not contain the data inside persistent volumes. That is what OADP is for.

---

## 5. Layer Two: OADP for Applications and Volumes

**OADP**, the OpenShift API for Data Protection, is a Red Hat operator built on the open source Velero project. It backs up namespaces, their Kubernetes objects and their persistent volume data to object storage, and can restore them into the same cluster or a different one. After installing the OADP Operator in the `openshift-adp` namespace, you describe where backups go with a `DataProtectionApplication`.

```yaml
apiVersion: oadp.openshift.io/v1alpha1
kind: DataProtectionApplication
metadata:
  name: dpa-loans
  namespace: openshift-adp
spec:
  configuration:
    velero:
      defaultPlugins:
        - openshift
        - aws
    nodeAgent:
      enable: true
      uploaderType: kopia
  backupLocations:
    - velero:
        provider: aws
        default: true
        credential:
          name: cloud-credentials
          key: cloud
        objectStorage:
          bucket: ocp-backups
          prefix: chennai
        config:
          region: hyderabad-dc
          s3ForcePathStyle: "true"
          s3Url: https://s3.dr.example.in
          profile: default
```

*The aws plugin works with any S3 compatible store. Here the bucket lives in the Hyderabad data centre, away from the cluster it protects.*

OADP names the backup location after the DPA, so this one becomes `dpa-loans-1`. A `Schedule` then takes backups automatically. `defaultVolumesToFsBackup` tells the node agent to copy volume data with Kopia, and `ttl` keeps each backup for 30 days.

```yaml
apiVersion: velero.io/v1
kind: Schedule
metadata:
  name: loans-every-4h
  namespace: openshift-adp
spec:
  schedule: "0 */4 * * *"
  template:
    includedNamespaces:
      - loans
    defaultVolumesToFsBackup: true
    storageLocation: dpa-loans-1
    ttl: 720h0m0s
```

The most important habit is checking that backups actually succeed. The Velero CLI is inside the Velero pod:

```bash
oc -n openshift-adp exec deployment/velero -c velero -- ./velero backup get
```

```plaintext
NAME                            STATUS            ERRORS   WARNINGS   CREATED                         EXPIRES   STORAGE LOCATION   SELECTOR
loans-every-4h-20261130080019   Completed         0        0          2026-11-30 08:00:19 +0000 UTC   29d       dpa-loans-1        <none>
loans-every-4h-20261130040019   Completed         0        0          2026-11-30 04:00:19 +0000 UTC   29d       dpa-loans-1        <none>
loans-every-4h-20261130000019   PartiallyFailed   1        2          2026-11-30 00:00:19 +0000 UTC   29d       dpa-loans-1        <none>
```

That `PartiallyFailed` line is exactly what had been hiding for weeks before the outage. Esha now alerts on any backup that is not `Completed`. To restore on the Hyderabad cluster, OADP there points at the same bucket, ideally with `accessMode: ReadOnly` so a restore can never overwrite the backups, and a `Restore` names the backup to use.

```yaml
apiVersion: velero.io/v1
kind: Restore
metadata:
  name: loans-restore-1130
  namespace: openshift-adp
spec:
  backupName: loans-every-4h-20261130080019
  includedNamespaces:
    - loans
  restorePVs: true
```

---

## 6. Layer Three: ODF Regional DR With RHACM

Backups every 4 hours cannot meet a 15 minute RPO. For the loan service, Esha used **ODF Regional DR**. A Red Hat Advanced Cluster Management hub manages both clusters, the ODF Multicluster Orchestrator sets up asynchronous mirroring of Ceph RBD volumes from Chennai to Hyderabad, and the OpenShift DR operators handle failover and relocation of apps.

![Esha's DR layout. A black RHACM hub node with a DRPolicy every 5 minutes manages two clusters: ocp-chennai, the primary with ODF storage, and ocp-hyderabad, the DR site with ODF storage. Chennai sends RBD mirroring to Hyderabad. Chennai also writes etcd snapshots, daily and copied off the node, shown in grey, and OADP backups every 4 hours to a yellow backup bucket. A dashed arrow from the bucket to Hyderabad is labelled restore if needed.](../images/openshift-disaster-recovery-architecture/1796022841698-892986984.png)

*Replication gives a small RPO for a site loss. Backups give a way back in time.*

The `DRPolicy` names the two clusters and how often volumes are replicated. The `DRPlacementControl` (DRPC) attaches an application's Placement and its PVCs to that policy.

```yaml
apiVersion: ramendr.openshift.io/v1alpha1
kind: DRPolicy
metadata:
  name: odr-policy-5m
spec:
  drClusters:
    - ocp-chennai
    - ocp-hyderabad
  schedulingInterval: 5m
---
apiVersion: ramendr.openshift.io/v1alpha1
kind: DRPlacementControl
metadata:
  name: loans-drpc
  namespace: loans
spec:
  drPolicyRef:
    name: odr-policy-5m
  placementRef:
    kind: Placement
    name: loans-placement
  preferredCluster: ocp-chennai
  pvcSelector:
    matchLabels:
      app: loans
```

*Both objects live on the hub. In practice most teams create them from the RHACM console, then keep the YAML in Git.*

Failover is one change on the hub, either from the console or with a patch:

```bash
oc patch drpc loans-drpc -n loans --type merge -p '{"spec":{"action":"Failover","failoverCluster":"ocp-hyderabad"}}'
oc get drpc -n loans
```

```plaintext
NAME         AGE   PREFERREDCLUSTER   FAILOVERCLUSTER   DESIREDSTATE   CURRENTSTATE
loans-drpc   41d   ocp-chennai        ocp-hyderabad     Failover       FailedOver
```

| Option | Replication | Distance | RPO |
|---|---|---|---|
| ODF Regional DR | Asynchronous, on a schedule | Any distance | Minutes, set by schedulingInterval |
| ODF Metro DR | Synchronous, external Red Hat Ceph Storage stretched across sites | Sites with very low latency between them | Zero |
| OADP restore | None, backups only | Any | The backup interval |

---

## 7. The Runbook and Esha's Drill

A DR architecture without a runbook and a drill is a guess. Esha wrote a one page runbook and the decision at its top is always the same.

![Runbook decision flow from top to bottom. A black node says disaster declared, the incident lead decides. A yellow node asks can Chennai recover within one hour. If yes, fix in place with an etcd or OADP restore. If no, a yellow node says failover with DRPC, apps start in Hyderabad, then switch DNS so users reach Hyderabad. Both paths end at a black node: verify and record, RTO and RPO met.](../images/openshift-disaster-recovery-architecture/1796022842473-380418050.png)

*The first decision is a human one: recover in place or move to the DR site.*

1. **Declare:** the incident lead declares a disaster and freezes all deployments.
2. **Check the last good copy:** on the hub, confirm when the last volume sync finished for the DRPC.
3. **Fail over:** set the DRPC action to Failover with `ocp-hyderabad` as the target.
4. **Switch traffic:** point the loan service DNS record at the Hyderabad router.
5. **Verify:** log in as a test branch user, submit a test application, check the last real application in the database.
6. **Record:** write down the RTO, the RPO and every step that surprised anyone.

The first drill took 2 hours 10 minutes. DNS changes needed a ticket to another team, and the Hyderabad cluster was missing an image pull secret. Esha moved both into the runbook and into Git. The third drill, on a planned Saturday, finished in 38 minutes and lost 4 minutes of test data, inside both targets. Esha also schedules a monthly OADP restore into a scratch namespace, so the backups are proven too.

> 💡 **What changed**
> 
> The storage, the cluster and the people were the same as on the day of the outage. What changed was that every layer had a named protection, every backup was checked, and the team had already done the failover three times before they ever needed it.

---

## 8. Common Myths

**✅ Pros**

- Reality: replication copies deletions and corruption too, so you still need point in time backups.
- Reality: a backup only counts once you have restored it successfully.
- Reality: etcd snapshots restore cluster state, while OADP covers apps and volume data.
- Reality: most apps are fine with backup and restore; only a few need warm standby.

**❌ Cons**

- Myth: we replicate to another site, so we do not need backups.
- Myth: the backup job runs every night, so we are safe.
- Myth: an etcd backup protects all our application data.
- Myth: every app needs the most expensive DR tier.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Storing backups on the same cluster or storage | The disaster destroys the backups too | Keep copies in another site, ideally immutable |
| Never testing restores | Failures stay hidden until the worst day | Restore into a scratch namespace every month |
| Ignoring PartiallyFailed backups | Some volumes are silently missing | Alert on any backup that is not Completed |
| Missing secrets and pull secrets on the DR cluster | Pods start in Hyderabad but cannot pull images | Manage both clusters from the same Git repo |
| DR plan only on a wiki | Nobody remembers the steps under pressure | A short runbook, practised in drills |
| No agreed RTO and RPO | Arguments about what good enough means | Agree targets per app before choosing a tier |

---

## 10. Interview Questions on This Topic

Platform and SRE interviews almost always probe DR, often as "what happens if your data centre disappears".

| Question | What a strong answer includes |
|---|---|
| What are RTO and RPO? | Allowed downtime versus allowed data loss, agreed per app |
| Why is replication not a backup? | It copies deletions, corruption and ransomware to the other side |
| What does an etcd backup cover? | Cluster state for restoring the same cluster, not volume data |
| How do you back up apps on OpenShift? | OADP with a DataProtectionApplication, Schedules, off site object storage |
| How does ODF Regional DR fail over? | RHACM hub, DRPolicy interval, DRPC action Failover, then DNS |

#### A weak answer and a strong one

> We take nightly backups of the cluster, so if anything goes wrong we restore from backup.

> We agree RTO and RPO per app first. etcd snapshots go off the nodes daily for control plane recovery. OADP backs up every namespace and its volumes every 4 hours to a bucket in another site, and we alert on anything not Completed. Our loan service uses ODF Regional DR with a 5 minute DRPolicy, and our last drill failed over in 38 minutes with 4 minutes of data loss.

The strong answer separates the layers, explains what each protects, and proves it with a measured drill.

---

## 11. Try This Today

You can practise backup and restore for free on a laptop in about 45 minutes, using upstream Velero, the project OADP is built on.

- **Create a cluster:** run `kind create cluster --name dr-lab` and deploy a small app with a PersistentVolumeClaim.
- **Add object storage:** run MinIO in the cluster as a stand in for an S3 bucket, following the Velero MinIO example.
- **Install Velero:** use `velero install` with the AWS plugin, pointing at your MinIO bucket, and enable the node agent.
- **Back up and break:** run `velero backup create lab-1 --include-namespaces demo --default-volumes-to-fs-backup`, then delete the namespace.
- **Restore and time it:** run `velero restore create --from-backup lab-1`, check your data is back, and write down how long it took. That number is your first RTO.

---

## 12. Key Takeaways

- RTO is how long you may be down and RPO is how much data you may lose; agree both per app.
- Use layers: etcd snapshots for the cluster, OADP for apps and volumes, ODF Regional DR for tight targets.
- Replication protects against losing a site, not against deletion, corruption or ransomware.
- Keep backups off the cluster, alert on any backup that is not Completed, and restore them regularly.
- A short runbook and real drills turn a DR plan into a DR capability.
- This completes the **OpenShift** course. You can now design, run and recover production OpenShift platforms, so pick a real workload and build its multi-region and DR plan end to end.
