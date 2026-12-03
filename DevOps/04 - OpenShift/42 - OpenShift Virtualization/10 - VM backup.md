# VM backup

*OpenShift › OpenShift Virtualization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-vm-backup

Advik ran the platform team at a third party logistics company in Pune. Six months earlier the team had moved 14 virtual machines from VMware to OpenShift Virtualization, including `billing-db`, a RHEL 9 VM with a 200 GiB PostgreSQL disk that produced every customer invoice. Advik had set up nightly VirtualMachineSnapshots and felt safe. The snapshots showed up in the console every morning, all green.

Then on a Thursday evening an engineer cleaning up a test cluster ran `oc delete project billing` with the wrong context selected. The VM, its disk, and every snapshot lived inside that namespace on the same Ceph storage, so all of it went together. The only other copy was a VMware export from three weeks earlier. Rebuilding took nine hours, and the finance team spent two days reconciling about ₹18 lakh of invoices that had to be raised again.

A snapshot had never been a backup. This lesson follows how Advik fixed that.

![Map of this topic. At the top is VM backup. Below it are six parts: backup versus snapshot, where the copy leaves the cluster. Backup and Schedule, nightly and kept 30 days. How OADP works, with Velero, plugins and Kopia. Restore drill, Advik's 22 minutes. Setting up OADP, with the DPA and a bucket. And interview questions, what they really ask.](../images/openshift-vm-backup/1796028229966-289885698.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What VM Backup Actually Means

> 💡 **In one line**
> 
> A VM backup is a copy of the virtual machine's definition and disk data that is stored outside the cluster and its storage, so you can rebuild the VM even when the namespace, the storage system or the whole cluster is gone.

The key word is **outside**. A VirtualMachineSnapshot, which you meet in the previous topic, is stored on the same storage backend as the VM and is a namespaced object. It is perfect for rolling back a bad patch in two minutes. It does nothing when the namespace is deleted, the Ceph pool breaks or ransomware encrypts the storage.

On OpenShift the supported way to back up VMs is **OADP**, the OpenShift API for Data Protection operator. OADP installs and manages **Velero**, an open source backup tool for Kubernetes, and adds plugins for OpenShift and for KubeVirt, the project under OpenShift Virtualization.

> If deleting one namespace can delete your only copy, you have a snapshot, not a backup.

---

## 2. How OADP Backs Up a VM

A VM in OpenShift is several Kubernetes objects working together. A backup has to capture all of them plus the bytes on disk.

![Backup flow from top to bottom: a Backup custom resource for the namespace billing. Velero with the kubevirt plugin collects the VirtualMachine, DataVolume and PVC objects. A pre backup hook runs virt-freezer to freeze the guest file systems. A CSI VolumeSnapshot takes a point in time copy on Ceph, highlighted in yellow. The Data Mover on a node uses Kopia to upload deduplicated data, also yellow. The final step is an S3 bucket in Mumbai, outside the cluster.](../images/openshift-vm-backup/1796028230794-49782940.png)

*The snapshot is only a stepping stone. The Data Mover copies the disk data off the cluster.*

| Piece | What it does in a VM backup |
|---|---|
| OADP operator | Installs Velero and its plugins in the openshift-adp namespace from one DataProtectionApplication object |
| Velero | Reads Backup, Schedule and Restore objects and saves Kubernetes objects as a tarball in object storage |
| kubevirt plugin | Knows that a VM needs its VMI, virt-launcher pod, DataVolumes and PVCs, and handles them in the right order |
| csi plugin | Creates CSI VolumeSnapshots of each VM disk PVC |
| Data Mover (node agent) | Mounts the snapshot and uploads its data to object storage with Kopia, so the copy no longer depends on cluster storage |
| Backup storage location | The bucket and prefix where everything lands, for example S3, Azure Blob, GCS or ODF Multicloud Object Gateway |

Your VM disks must use a CSI storage class that supports snapshots, such as ODF Ceph RBD. The Data Mover only starts when the backup asks for it with `snapshotMoveData: true`. Without that flag, the backup keeps the disk data as a snapshot on the same storage, which brings back Advik's original problem.

---

## 3. Setting Up OADP for Virtual Machines

Install the **OADP** operator from OperatorHub into the `openshift-adp` namespace. Then create a credentials secret for the bucket. The file `credentials-velero` holds an access key in the normal AWS profile format, and the IAM user should only have access to this one bucket.

```bash
oc create secret generic cloud-credentials -n openshift-adp --from-file cloud=credentials-velero
oc label volumesnapshotclass ocs-storagecluster-rbdplugin-snapclass velero.io/csi-volumesnapshot-class=true
```

*The label tells Velero which VolumeSnapshotClass to use for ODF Ceph RBD disks.*

Now describe what you want in a **DataProtectionApplication**, usually called the DPA.

```yaml
apiVersion: oadp.openshift.io/v1alpha1
kind: DataProtectionApplication
metadata:
  name: dpa-vm
  namespace: openshift-adp
spec:
  configuration:
    velero:
      defaultPlugins:
        - openshift
        - aws
        - kubevirt
        - csi
    nodeAgent:
      enable: true
      uploaderType: kopia
  backupLocations:
    - velero:
        provider: aws
        default: true
        objectStorage:
          bucket: shipfast-vm-backups
          prefix: ocp-prod
        config:
          region: ap-south-1
          profile: default
        credential:
          name: cloud-credentials
          key: cloud
```

*The kubevirt and csi plugins are what make VM backups work. The node agent with Kopia is the Data Mover.*

- **defaultPlugins:** `openshift` handles OpenShift objects, `aws` talks to any S3 compatible bucket, `kubevirt` understands VMs and `csi` takes volume snapshots.
- **nodeAgent:** runs a `node-agent` pod on each node that moves snapshot data. Kopia is the uploader in current OADP releases.
- **backupLocations:** the bucket, prefix and region. OADP names this location `dpa-vm-1`, the DPA name plus a number.

```bash
oc get backupstoragelocations.velero.io -n openshift-adp
oc get pods -n openshift-adp
```

On a three worker cluster the output looks like this; your names and ages will differ. The location must say *Available* before any backup can succeed.

```plaintext
NAME       PHASE       LAST VALIDATED   AGE   DEFAULT
dpa-vm-1   Available   21s              4m    true

NAME                                               READY   STATUS    RESTARTS   AGE
node-agent-7xk2p                                   1/1     Running   0          4m
node-agent-b9q4d                                   1/1     Running   0          4m
node-agent-wm5tz                                   1/1     Running   0          4m
openshift-adp-controller-manager-6d8f9c7b5-q2lzr   1/1     Running   0          2d
velero-7c9d6b8f4d-x8n2k                            1/1     Running   0          4m
```

---

## 4. Taking and Scheduling Backups

#### A one off backup

Back up the whole namespace rather than picking objects by label. The kubevirt plugin pulls in the VM's related objects, and a namespace backup also catches Secrets, Services and NetworkPolicies the VM needs.

```yaml
apiVersion: velero.io/v1
kind: Backup
metadata:
  name: billing-manual
  namespace: openshift-adp
spec:
  includedNamespaces:
    - billing
  snapshotMoveData: true
  storageLocation: dpa-vm-1
  ttl: 720h0m0s
```

*ttl 720h keeps this backup for 30 days, after which Velero deletes it from the bucket.*

#### Making the backup consistent

A CSI snapshot of a running VM is crash consistent, like pulling the power cable. The `compute` container of every virt-launcher pod includes a small `virt-freezer` tool that asks the QEMU guest agent inside the VM to freeze and thaw its file systems. Velero hooks can call it around the snapshot.

```yaml
spec:
  template:
    metadata:
      annotations:
        pre.hook.backup.velero.io/container: compute
        pre.hook.backup.velero.io/command: '["/usr/bin/virt-freezer", "--freeze", "--name", "billing-db", "--namespace", "billing"]'
        post.hook.backup.velero.io/container: compute
        post.hook.backup.velero.io/command: '["/usr/bin/virt-freezer", "--unfreeze", "--name", "billing-db", "--namespace", "billing"]'
```

*Add these annotations to the VM template. They reach the virt-launcher pod on the next VM restart.*

The guest needs `qemu-guest-agent` running. The RHEL templates in OpenShift Virtualization install it by default. Check with `oc get vmi billing-db -n billing -o jsonpath='{.status.conditions[?(@.type=="AgentConnected")].status}'`, which should print `True`.

```bash
oc apply -f backup.yaml
oc get datauploads.velero.io -n openshift-adp
oc -n openshift-adp exec deployment/velero -c velero -- ./velero backup describe billing-manual
```

*No local install needed: run the velero binary inside the Velero pod.*

For a 200 GiB disk with about 61 GiB used, the output looks like this. The upload only carries used data, so it is far smaller than the disk size.

```plaintext
NAME                   STATUS      STARTED   BYTES DONE    TOTAL BYTES   STORAGE LOCATION   AGE   NODE
billing-manual-7kq2d   Completed   14m       65498251264   65498251264   dpa-vm-1           14m   worker-1

Name:         billing-manual
Namespace:    openshift-adp
Phase:  Completed

Namespaces:
  Included:  billing
  Excluded:  <none>

Storage Location:  dpa-vm-1

Started:    2026-11-28 15:02:11 +0000 UTC
Completed:  2026-11-28 15:16:40 +0000 UTC
Expiration:  2026-12-28 15:02:11 +0000 UTC

Total items to be backed up:  47
Items backed up:              47

Backup Volumes:
  CSI Snapshots:
    billing/billing-db-root:
      Data Movement: included, specify --details for more information

HooksAttempted:  2
HooksFailed:     0
```

#### Nightly schedule

```yaml
apiVersion: velero.io/v1
kind: Schedule
metadata:
  name: billing-nightly
  namespace: openshift-adp
spec:
  schedule: "30 21 * * *"
  template:
    includedNamespaces:
      - billing
    snapshotMoveData: true
    storageLocation: dpa-vm-1
    ttl: 720h0m0s
```

*The Velero pod runs in UTC, so 21:30 UTC is 3:00 AM IST.*

Each run creates a Backup named after the schedule plus a timestamp, such as `billing-nightly-20261128213000`. For Advik's 14 VMs the bucket settled at about 1.4 TB, a few thousand rupees a month in S3 Standard in Mumbai.

---

## 5. Restoring a VM

A backup you have never restored is a hope, not a plan. The safest test restores into a new namespace with `namespaceMapping`, leaving production untouched.

![Restore flow in two rows. First row from left to right: a Restore custom resource maps the backup to billing-drill. Velero recreates the VM objects. A DataDownload, highlighted in yellow, pulls the disk data from S3. Second row: a new PVC is filled and the 200Gi disk is ready. Finally the VM boots and billing-db shows Running.](../images/openshift-vm-backup/1796028231512-516310186.png)

*Velero brings back the objects first, then the Data Mover fills the new disk before the VM starts.*

```yaml
apiVersion: velero.io/v1
kind: Restore
metadata:
  name: billing-drill-1
  namespace: openshift-adp
spec:
  backupName: billing-nightly-20261128213000
  includedNamespaces:
    - billing
  namespaceMapping:
    billing: billing-drill
  restorePVs: true
```

```bash
oc apply -f restore.yaml
oc get restores.velero.io billing-drill-1 -n openshift-adp -o jsonpath='{.status.phase}{"\n"}'
oc get vm -n billing-drill
```

Once the restore finishes, the output looks like this:

```plaintext
Completed
NAME         AGE   STATUS    READY
billing-db   6m    Running   True
```

> **Note**
> 
> A restored copy keeps the same MAC address, hostname and SSH keys inside the guest. On a secondary network shared with the original VM that can cause address clashes. Run drills in an isolated namespace or network, or stop the copy right after you have checked it.

For a real disaster on a new cluster, install OADP there with the same DPA and bucket. Velero syncs the backup list from the bucket, and you restore without `namespaceMapping`.

---

## 6. VM Backup Options Compared

| Method | Where the copy lives | Survives namespace delete | Survives cluster loss | Best for |
|---|---|---|---|---|
| VirtualMachineSnapshot | Same storage as the VM | No | No | Quick rollback before a patch |
| OADP without Data Mover | Snapshot on cluster storage, objects in the bucket | Partly | No | Fast local restores only |
| OADP with Data Mover | Object storage such as S3 | Yes | Yes | Everyday disaster recovery |
| virtctl vmexport | A disk image file you download | Yes | Yes | One off copies and moving a disk |
| Partner tools such as Veeam Kasten or Trilio | The tool's own target | Yes | Yes | Teams that want a GUI and policies |
| In guest backup such as pg_dump | Wherever you send it | Yes | Yes | Application level restores |

---

## 7. Advik's Recovery, Done Properly

A month after the incident, Advik ran a planned drill on a Friday afternoon. Here is the routine the team now follows every quarter.

1. **Pick a backup:** `oc get backups.velero.io -n openshift-adp` and choose last night's `billing-nightly` run.
2. **Restore into a drill namespace:** apply the Restore with `namespaceMapping` from `billing` to `billing-drill`.
3. **Watch the data come back:** `oc get datadownloads.velero.io -n openshift-adp` until the status is Completed.
4. **Check the VM:** `oc get vm -n billing-drill` shows Running, then `virtctl console billing-db -n billing-drill` to log in.
5. **Check the data:** count last night's invoices in PostgreSQL and compare with production.
6. **Clean up:** `oc delete project billing-drill` and write down how long it all took.

The whole drill took 22 minutes, compared with nine hours on the day of the incident. The schedule now covers every VM namespace, and the bucket sits in a separate AWS account where only the backup role can write.

> 💡 **What changed**
> 
> The VMs, the storage and the cluster stayed the same. What changed was where the copy lived. Snapshots stayed for quick rollbacks, and OADP with the Data Mover put a tested copy outside the cluster, in another account, with a restore time the team had measured.

---

## 8. Common Myths

**✅ Pros**

- Reality: a snapshot lives on the same storage, so it is a rollback point, not a backup.
- Reality: without snapshotMoveData the disk data still sits on cluster storage.
- Reality: restores fail for reasons you only find in a drill, such as missing secrets or storage classes.
- Reality: a frozen guest gives a cleaner copy, and the freeze lasts only seconds.

**❌ Cons**

- Myth: nightly VirtualMachineSnapshots are enough protection.
- Myth: any OADP backup copies the VM disk to S3.
- Myth: if the Backup says Completed, the restore will work.
- Myth: freezing the guest will cause noticeable downtime.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Treating snapshots as backups | Namespace delete or storage failure removes every copy | Use OADP with the Data Mover to object storage |
| Forgetting the kubevirt plugin | VMs come back without disks or in the wrong order | List kubevirt and csi in defaultPlugins |
| No label on the VolumeSnapshotClass | Velero cannot pick a snapshot class and volume backups fail | Label it velero.io/csi-volumesnapshot-class=true |
| Bucket in the same account with wide access | One stolen key can delete every backup | Use a separate account and a write only role |
| Never testing a restore | The first restore happens during a real outage | Run a namespaceMapping drill every quarter |

---

## 10. Interview Questions on This Topic

This usually comes right after the snapshot questions.

| Question | What a strong answer includes |
|---|---|
| Snapshot vs backup for a VM? | Snapshot is on the same storage and namespace; backup is stored outside and survives cluster loss |
| How do you back up VMs on OpenShift? | OADP operator, Velero, kubevirt and csi plugins, Data Mover with Kopia, a bucket |
| What does snapshotMoveData do? | Copies snapshot data to object storage so the backup no longer depends on cluster storage |
| How do you make the backup consistent? | QEMU guest agent plus virt-freezer hooks, or app level dumps for databases |
| How do you prove backups work? | Restore drills with namespaceMapping, check data, measure restore time |

#### A weak answer and a strong one

> We take snapshots of our VMs every night, so we can restore them whenever needed.

> Snapshots are our quick rollback, but they live on the same Ceph storage. For real backups we use OADP with the kubevirt and csi plugins and snapshotMoveData, so Kopia copies the disk data to S3 in another account. Hooks call virt-freezer for a consistent copy. Every quarter we restore into a drill namespace with namespaceMapping, and our last drill for a 200 GiB database VM took 22 minutes.

---

## 11. Try This Today

You can practise the same flow for free on a laptop with about 16 GB of RAM in roughly an hour.

- **Start a cluster:** run `minikube start --memory 8g --cpus 4` and then `minikube addons enable kubevirt`.
- **Add object storage:** run MinIO in the cluster using the Velero MinIO quick start from the Velero docs. It stands in for S3.
- **Install Velero:** use the `velero install` command from that quick start with the AWS plugin, then add the KubeVirt plugin from `quay.io/kubevirt/kubevirt-velero-plugin` with `velero plugin add`.
- **Back up and break:** create a small Fedora VM in a namespace called `lab`, run `velero backup create lab-1 --include-namespaces lab`, then delete the namespace.
- **Restore:** run `velero restore create --from-backup lab-1` and confirm the VM object comes back with `kubectl get vm -n lab`.

---

## 12. Key Takeaways

- A VM backup must live outside the cluster and its storage; a VirtualMachineSnapshot does not.
- On OpenShift, OADP installs Velero with the openshift, kubevirt, csi and cloud provider plugins.
- snapshotMoveData: true turns on the Data Mover, which uploads disk data to object storage with Kopia.
- Back up whole namespaces, use virt-freezer hooks for consistency and set a ttl for retention.
- Test restores into a separate namespace with namespaceMapping and measure how long they take.
- Next up is **VM high availability**, which shows how OpenShift keeps VMs running when a node fails, so you need backups less often.
