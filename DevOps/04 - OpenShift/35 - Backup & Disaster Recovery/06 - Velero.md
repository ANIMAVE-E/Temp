# Velero

*OpenShift › Backup & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-velero

Kartik was a platform engineer at a motor insurance company in Pune. The claims system ran on an OpenShift cluster with 9 persistent volumes holding about 210 GB of data. A consultant had installed OADP six months earlier, a Schedule ran every night, and the console showed green ticks. Nobody on the team had ever looked deeper than that.

Then the yearly IT audit asked for proof that the `claims` namespace could actually be restored. Kartik ran a fresh backup to show the auditors, and it ended as **PartiallyFailed**. Three PVCs, the ones holding the Postgres database, had no data in the backup at all. The nightly backups had been failing the same way for 41 days. Kartik spent two days clicking around the OADP screens before realising the operator was only a wrapper. The thing doing the real work was Velero, and to fix it Kartik had to understand Velero.

![Map of this topic. A black header node reads Velero and points to six parts. The engine under OADP, what Velero really is. Three ways to save volumes, snapshot, data mover and Kopia. The moving parts, server, node agent and plugins. Reading a failed backup, describe and logs. How a backup runs, from CR to bucket. And interview questions, what they really ask.](../images/openshift-velero/1796029413848-656391867.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Velero Actually Is

> 💡 **In one line**
> 
> Velero is an open source Kubernetes tool that backs up cluster resources and persistent volume data to object storage and restores them later, and on OpenShift it is the backup engine that the OADP operator installs and configures for you.

Velero started life at Heptio under the name Ark and was renamed Velero in 2019. It is a controller that runs inside the cluster and watches its own custom resources: `Backup`, `Restore`, `Schedule`, `BackupStorageLocation` and a few more. You ask for a backup by creating a `Backup` object, and Velero does the work.

On OpenShift you do not install upstream Velero yourself. The **OpenShift API for Data Protection** (OADP) operator deploys a Red Hat supported build of Velero into the `openshift-adp` namespace, along with OpenShift specific plugins. You configure it through one `DataProtectionApplication` object. Everything after that, every backup, schedule and restore, is plain Velero.

> OADP is the installer and the support contract. Velero is the engine. When a backup fails, you debug Velero.

---

## 2. The Moving Parts

Run `oc get pods -n openshift-adp` on a cluster with OADP and you will see the pieces. The output below is from a three worker cluster; names and ages will differ on yours.

```bash
oc get pods -n openshift-adp
```

```plaintext
NAME                                                READY   STATUS    RESTARTS   AGE
node-agent-7kq2x                                    1/1     Running   0          6d
node-agent-m9tfd                                    1/1     Running   0          6d
node-agent-wz4hc                                    1/1     Running   0          6d
openshift-adp-controller-manager-6f8d9c7b54-qx2lp   1/1     Running   0          6d
velero-5c8b7d9f6d-tn8vr                             1/1     Running   0          6d
```

| Part | What it is | What it does |
|---|---|---|
| velero | A Deployment, one pod | Runs the backup, restore and schedule controllers |
| node-agent | A DaemonSet, one pod per node | Reads volume data from nodes for file system backup and the data mover |
| Plugins | Init containers on the velero pod | Talk to a cloud (aws, azure, gcp) and handle OpenShift objects |
| BackupStorageLocation | A custom resource | Points to the bucket where backups are stored |
| VolumeSnapshotLocation | A custom resource | Used only for native cloud disk snapshots |
| openshift-adp-controller-manager | The OADP operator | Turns your DataProtectionApplication into all of the above |

The `BackupStorageLocation` is the one you check first. OADP creates it from the DataProtectionApplication, so change the DPA rather than this object, or the operator will put your edit back.

```yaml
apiVersion: velero.io/v1
kind: BackupStorageLocation
metadata:
  name: dpa-claims-1
  namespace: openshift-adp
spec:
  provider: aws
  default: true
  objectStorage:
    bucket: claims-backups
    prefix: velero
  config:
    region: ap-south-1
  credential:
    name: cloud-credentials
    key: cloud
```

*The bucket, a folder prefix inside it, the region and the Secret holding the access keys. The aws provider also works with any S3 compatible store such as MinIO or Ceph RGW.*

```bash
oc get backupstoragelocations -n openshift-adp
```

```plaintext
NAME           PHASE       LAST VALIDATED   AGE   DEFAULT
dpa-claims-1   Available   38s              6d    true
```

If the phase says *Unavailable*, no backup can succeed. The usual causes are wrong keys in the Secret, a wrong region or a bucket name typo.

---

## 3. How a Backup Runs

![Backup flow in two rows. First row, left to right: a Backup CR is created by the CLI, a Schedule or YAML. The Velero server validates the request. Velero collects resources, reading API objects as JSON, highlighted in yellow. Second row: hooks and volumes, where the pre hook runs and volumes are snapshotted or copied, highlighted in yellow. Upload to the bucket, a tarball plus logs and metadata. Finally the phase becomes Completed or PartiallyFailed, shown in black.](../images/openshift-velero/1796029414640-933181781.png)

*Velero turns one Backup object into a tarball of manifests plus volume data in your bucket.*

1. **A Backup object appears** in `openshift-adp`, made by you, the CLI or a `Schedule`.
2. **The server validates it:** is the storage location available, do the namespaces exist.
3. **It walks the API** and saves every matching object as JSON, filtered by namespace, resource type and labels.
4. **It runs pre hooks** inside pods, for example a database checkpoint, then handles each PVC.
5. **It uploads** a compressed tarball of the manifests, the backup log and metadata files to the bucket.
6. **It sets the phase:** *Completed*, *PartiallyFailed* if some items failed, or *Failed*.

*PartiallyFailed* is the dangerous one. The backup exists and looks healthy in a list, but parts of it are missing. That is exactly what had happened to Kartik for 41 nights.

---

## 4. Talking to Velero

You can drive Velero with YAML through `oc`, or with the `velero` CLI. The CLI is already inside the velero pod, and the OADP docs suggest an alias so you do not need to install anything.

```bash
alias velero='oc -n openshift-adp exec deployment/velero -c velero -it -- ./velero'
velero backup create claims-audit-1 --include-namespaces claims --exclude-resources events --snapshot-move-data --ttl 720h0m0s
velero backup get
```

*Back up the claims namespace without Events, move snapshot data to the bucket and keep it for 30 days.*

```plaintext
NAME             STATUS            ERRORS   WARNINGS   CREATED                         EXPIRES   STORAGE LOCATION   SELECTOR
claims-audit-1   PartiallyFailed   3        0          2026-11-24 11:02:47 +0530 IST   29d       dpa-claims-1       <none>
```

The same backup as a custom resource, which is what you keep in Git:

```yaml
apiVersion: velero.io/v1
kind: Backup
metadata:
  name: claims-audit-1
  namespace: openshift-adp
spec:
  includedNamespaces:
    - claims
  excludedResources:
    - events
  storageLocation: dpa-claims-1
  snapshotMoveData: true
  ttl: 720h0m0s
```

- **includedNamespaces:** which projects to back up. Leave it out and Velero backs up every namespace.
- **excludedResources:** resource types to skip. Events are noise and expire anyway.
- **snapshotMoveData:** copies CSI snapshot data into the bucket, explained in the next section.
- **ttl:** how long Velero keeps the backup before deleting it and its data. The default is 720 hours, 30 days.

---

## 5. Three Ways to Save a Volume

Manifests are easy. Volume data is where backups go wrong. Velero picks a method per PVC.

![Decision flow for each PVC, top to bottom. A black node reads a PVC in the backup. A yellow question asks whether there is a labelled snapshot class for this CSI driver. If no, a file system backup runs, where the node agent runs Kopia. If yes, a second yellow question asks whether snapshotMoveData is set on the backup. If no, the result is a CSI snapshot only, which stays on the storage, shown in grey. If yes, the data mover copies the snapshot to the bucket.](../images/openshift-velero/1796029415420-246416029.png)

*Velero only uses a CSI snapshot class that carries its label. Otherwise the volume falls through to another path or fails.*

| Method | How it works | Survives losing the storage? | Good for |
|---|---|---|---|
| CSI snapshot | Asks the CSI driver for a VolumeSnapshot | No, the snapshot lives on the same storage | Fast rollback of a bad change |
| CSI snapshot data mover | Takes a snapshot, then node agent copies it to the bucket with Kopia | Yes | Most production backups |
| File system backup | Node agent reads files from the mounted volume with Kopia | Yes | Volumes with no snapshot support, like NFS |

For CSI snapshots, Velero looks for a `VolumeSnapshotClass` whose driver matches the PVC and which carries the label `velero.io/csi-volumesnapshot-class: "true"`. This was Kartik's bug. The ODF class had the label. The Postgres volumes used the vSphere CSI driver, and its snapshot class had never been labelled.

```yaml
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshotClass
metadata:
  name: vsphere-snapclass
  labels:
    velero.io/csi-volumesnapshot-class: "true"
driver: csi.vsphere.vmware.com
deletionPolicy: Retain
```

*One labelled class per CSI driver. Retain keeps the storage side snapshot even if the Kubernetes VolumeSnapshot object is removed.*

> **Note**
> 
> Kopia replaced Restic as the uploader for file system backup and the data mover. Restic is deprecated in Velero, so new setups should use Kopia.

---

## 6. Hooks and Filters

A snapshot of a busy database can catch it mid write. A **pre hook** runs a command in the pod just before Velero takes its volumes. Hooks are pod annotations.

```bash
oc annotate pod -n claims claims-db-0 \
  pre.hook.backup.velero.io/container=postgres \
  pre.hook.backup.velero.io/command='["/bin/bash", "-c", "psql -U postgres -c CHECKPOINT"]' \
  pre.hook.backup.velero.io/timeout=60s
```

*Flush Postgres to disk before the snapshot. Put these annotations in the StatefulSet pod template so new pods keep them.*

To leave something out, label it. Kartik excluded a 40 GB cache volume that could be rebuilt in minutes.

```bash
oc label pvc -n claims scratch-cache velero.io/exclude-from-backup=true
```

| Flag | What it filters | Example |
|---|---|---|
| --include-namespaces | Projects to back up | claims,claims-portal |
| --exclude-resources | Resource types to skip | events,events.events.k8s.io |
| --selector | Only objects with a label | app=claims-api |
| --snapshot-move-data | Copy CSI snapshots to the bucket | no value needed |
| --default-volumes-to-fs-backup | Use file system backup for every volume | no value needed |

---

## 7. Reading a Failed Backup

The two commands that solve most Velero problems are `describe --details` and `logs`.

```bash
velero backup describe claims-audit-1 --details
velero backup logs claims-audit-1 | grep -iE "error|volumesnapshotclass"
```

On Kartik's cluster the log contained lines like this one, trimmed for width:

```plaintext
level=error msg="Error backing up item" backup=openshift-adp/claims-audit-1
  error="failed to get volumesnapshotclass for provisioner csi.vsphere.vmware.com,
  ensure that the desired volumesnapshot class has the velero.io/csi-volumesnapshot-class label"
  name=data-claims-db-0 namespace=claims resource=persistentvolumeclaims
```

Three errors, three Postgres PVCs, one missing label. Once the label was added, the next backup showed the data mover at work. You can watch it with `oc get datauploads -n openshift-adp`, where each PVC gets a DataUpload object that moves from *InProgress* to *Completed*.

> 💡 **What changed**
> 
> Kartik stopped trusting the green tick and started reading the backup itself. A Velero backup tells you exactly which items failed and why. The skill is knowing to look at describe and logs instead of the list view.

---

## 8. Common Myths

**✅ Pros**

- Reality: OADP installs and configures Velero; the backups themselves are Velero objects you can inspect.
- Reality: PartiallyFailed means some items, often whole volumes, are missing from the backup.
- Reality: a plain CSI snapshot sits on the same storage; you need the data mover or file system backup to leave it.
- Reality: a Velero backup is only as good as the last restore you tested from it.

**❌ Cons**

- Myth: OADP is a separate backup product with its own engine.
- Myth: PartiallyFailed is close enough to Completed to ignore.
- Myth: CSI snapshots alone protect you if the storage array dies.
- Myth: a green backup list means you can restore.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Ignoring PartiallyFailed | Volumes silently missing for weeks | Alert on any phase other than Completed |
| Forgetting the snapshot class label | Velero cannot snapshot that driver's PVCs | Label one VolumeSnapshotClass per CSI driver |
| Editing the BSL by hand | The OADP operator reverts it | Change the DataProtectionApplication |
| Snapshots without data movement | Storage failure takes backups with it | Set snapshotMoveData or use file system backup |
| No hooks on databases | Restored database needs crash recovery or is inconsistent | Add a pre hook or use the database's own dump |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do OADP and Velero relate? | OADP is the operator that deploys and configures Velero; backups are Velero CRs in openshift-adp |
| What does a Velero backup contain? | Resource manifests as a tarball plus volume data from snapshots or Kopia, all tied to a BSL |
| CSI snapshot vs data mover? | Snapshot stays on the storage; data mover copies it to object storage with Kopia via node agent |
| A backup is PartiallyFailed. What next? | describe --details, logs, find failed items, fix cause, rerun, then test a restore |
| How do you get consistent database backups? | Pre hooks or app level dumps, plus a tested restore |

#### A weak answer and a strong one

> Velero is a backup tool for Kubernetes. On OpenShift we use OADP, which takes backups automatically.

> Velero is the engine and OADP is the operator that installs it in openshift-adp. A backup saves manifests as a tarball in the bucket, and volumes go through CSI snapshots, the data mover or Kopia file system backup. Last month a backup was PartiallyFailed; the logs showed our vSphere snapshot class was missing the Velero label, so the Postgres volumes were never saved.

The strong answer explains the split between OADP and Velero, knows where volume data goes and ends with a real failure the candidate debugged.

---

## 11. Try This Today

You can learn Velero for free on your laptop with kind and MinIO. The upstream Velero docs have a MinIO quick start.

- **Create a cluster:** `kind create cluster --name velero-lab`, then deploy MinIO from the Velero repo example and create a bucket called `velero`.
- **Install Velero:** `velero install --provider aws --plugins velero/velero-plugin-for-aws:v1.12.0 --bucket velero --secret-file ./credentials-velero --use-volume-snapshots=false --backup-location-config region=minio,s3ForcePathStyle="true",s3Url=http://minio.velero.svc:9000`. Pick the plugin version that matches your Velero version from the plugin's compatibility table.
- **Back up:** deploy nginx in a namespace, run `velero backup create lab-1 --include-namespaces demo` and read `velero backup describe lab-1 --details`.
- **Break and restore:** delete the namespace, run `velero restore create --from-backup lab-1` and confirm the pods come back.

---

## 12. Key Takeaways

- Velero is the backup engine; OADP installs, configures and supports it on OpenShift.
- A backup is a Backup CR that becomes a tarball of manifests plus volume data in a bucket.
- Check the BackupStorageLocation is Available before anything else.
- Volumes use CSI snapshots, the data mover or Kopia file system backup; only the last two leave the storage.
- Label one VolumeSnapshotClass per CSI driver, and treat PartiallyFailed as a failure.
- Next up is **Disaster recovery**, which covers what to do when the whole cluster, not just one namespace, is in trouble.
