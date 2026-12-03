# VM snapshots

*OpenShift › OpenShift Virtualization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-vm-snapshots

Saanvi was the infrastructure engineer at a hospital software company in Hyderabad. The company ran 30 RHEL virtual machines on OpenShift Virtualization, and one of them, `lab-reports`, generated test reports for 40 diagnostic centres. Every month Saanvi patched the VMs on a Saturday night with `dnf update`.

One Saturday the update pulled a new OpenSSL build, and the old reporting app on `lab-reports` refused to start. There was no easy way back. Saanvi spent three hours downgrading packages one by one while about 1,200 lab reports sat in a queue and centres called the support line. The VM was running again at 2:40 AM, but nobody slept well.

The fix the team needed was not a better downgrade. It was a way to take the whole VM back to 11 PM in a few minutes. That is exactly what a VM snapshot does.

![Map of this topic. At the top is VM snapshots. Below it are six parts: snapshot basics, the disks at one moment. Restoring, rolling back in minutes. How it is taken, with freeze, snapshot and thaw. Patch night, Saanvi's 4 minute rollback. Storage support, the CSI snapshot class. And interview questions, what they really ask.](../images/openshift-vm-snapshots/1796028390510-670227842.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a VM Snapshot Is

> 💡 **In one line**
> 
> A VM snapshot in OpenShift Virtualization is a VirtualMachineSnapshot object that records the VM's spec and takes a CSI volume snapshot of each of its disks at one moment, so you can later restore the VM to exactly that point.

A snapshot captures two things. The first is the **VM definition**: CPU, memory, disks, networks and labels, saved in a `VirtualMachineSnapshotContent` object. The second is the **disk data**, saved as one Kubernetes `VolumeSnapshot` per disk PVC by the storage driver.

It does *not* capture the VM's memory. When you restore, the VM boots from the saved disks, like a machine that was switched off at that moment. Snapshots also live in the same namespace and on the same storage as the VM. That makes them fast, and it also means they are not backups, which is the next topic.

> A snapshot is an undo button for the disks, not a copy you can take somewhere else.

---

## 2. How a Snapshot Is Taken

You can take a snapshot of a running VM. If the QEMU guest agent runs inside the guest, OpenShift Virtualization freezes the file systems for a moment so the disks are consistent.

![Snapshot flow from top to bottom: a VirtualMachineSnapshot object with the source lab-reports. The snapshot controller checks every disk. The guest agent freezes the file systems, highlighted in yellow. A CSI VolumeSnapshot is taken for each disk PVC, also yellow. The guest agent thaws the file systems and writes resume. Finally the snapshot content is ready and readyToUse is true.](../images/openshift-vm-snapshots/1796028391273-817544960.png)

*The freeze lasts only as long as the storage needs to cut the snapshots, usually a few seconds.*

- **Freeze:** the guest agent flushes buffers and pauses writes, like `fsfreeze` on Linux or VSS on Windows.
- **Snapshot:** the CSI driver, such as ODF Ceph RBD, creates copy on write snapshots, so even a 120 GiB disk is captured in seconds.
- **Thaw:** writes resume. Users of the app normally see nothing more than a short pause.

Without the guest agent the snapshot still works, but it is only crash consistent, like pulling the power cable. The snapshot status tells you which case you got.

---

## 3. Before You Start: Storage Support

Snapshots need a CSI storage class whose driver supports volume snapshots, and a matching `VolumeSnapshotClass`. ODF Ceph RBD, and many vendor CSI drivers, support this. The old local storage and hostpath provisioners usually do not.

```bash
oc get volumesnapshotclass
oc get vm lab-reports -n clinic -o jsonpath='{.status.volumeSnapshotStatuses}{"\n"}'
```

*The second command shows, for every disk of the VM, whether it can be snapshotted.*

On an OpenShift cluster with ODF the output looks like this; your names will differ:

```plaintext
NAME                                        DRIVER                                  DELETIONPOLICY   AGE
ocs-storagecluster-cephfsplugin-snapclass   openshift-storage.cephfs.csi.ceph.com   Delete           210d
ocs-storagecluster-rbdplugin-snapclass      openshift-storage.rbd.csi.ceph.com      Delete           210d
[{"enabled":true,"name":"rootdisk"},{"enabled":true,"name":"datadisk"},{"enabled":false,"name":"cloudinitdisk","reason":"Snapshot is not supported for this volumeSource type [cloudinitdisk]"}]
```

The cloud init disk is generated from the VM spec, so it is not snapshotted, and that is fine. If `rootdisk` or `datadisk` showed `enabled: false`, the snapshot would be incomplete and you would need a different storage class.

---

## 4. Taking a Snapshot

You can click **Take snapshot** on the VM's Snapshots tab in the web console, but YAML is easier to repeat and automate.

```yaml
apiVersion: snapshot.kubevirt.io/v1beta1
kind: VirtualMachineSnapshot
metadata:
  name: lab-reports-pre-patch
  namespace: clinic
spec:
  source:
    apiGroup: kubevirt.io
    kind: VirtualMachine
    name: lab-reports
  failureDeadline: 5m
```

*failureDeadline marks the snapshot as failed if it is not ready within 5 minutes, so a stuck freeze cannot hang forever.*

```bash
oc apply -f snapshot.yaml
oc get vmsnapshot -n clinic
oc get vmsnapshot lab-reports-pre-patch -n clinic -o jsonpath='{.status.indications}{"\n"}'
```

For a running VM with the guest agent connected, the output looks like this:

```plaintext
virtualmachinesnapshot.snapshot.kubevirt.io/lab-reports-pre-patch created
NAME                    SOURCEKIND       SOURCENAME    PHASE       READYTOUSE   CREATIONTIME   ERROR
lab-reports-pre-patch   VirtualMachine   lab-reports   Succeeded   true         38s
["Online","GuestAgent"]
```

`Online` means the VM was running, and `GuestAgent` means the file systems were frozen. If you see `NoGuestAgent`, the snapshot is only crash consistent, so install and start `qemu-guest-agent` in the guest.

#### What it creates behind the scenes

Each snapshot capable disk gets its own VolumeSnapshot, named after the snapshot's UID and the volume name. You rarely touch these directly, but they are what the restore uses.

```bash
oc get volumesnapshot -n clinic
```

```plaintext
NAME                                                            READYTOUSE   SOURCEPVC          SOURCESNAPSHOTCONTENT   RESTORESIZE   SNAPSHOTCLASS                            SNAPSHOTCONTENT                                    CREATIONTIME   AGE
vmsnapshot-6f1c2a9e-4b7d-4c0e-9d1a-2f8e5c3b7a10-volume-datadisk   true         lab-reports-data                           50Gi          ocs-storagecluster-rbdplugin-snapclass   snapcontent-0b9e7d41-1c2a-4f6e-8a3b-5d7c9e1f2a34   41s            41s
vmsnapshot-6f1c2a9e-4b7d-4c0e-9d1a-2f8e5c3b7a10-volume-rootdisk   true         lab-reports-root                           120Gi         ocs-storagecluster-rbdplugin-snapclass   snapcontent-7c2d5e83-9a1b-4e0f-b6c4-3f8a2d1e9b57   41s            41s
```

Deleting the VirtualMachineSnapshot deletes these VolumeSnapshots too, so always clean up through the VM snapshot, not the volume snapshots.

#### A pre patch script

Saanvi wrapped this in a small script that the patch runbook calls for every VM before `dnf update`.

```bash
#!/bin/bash
set -euo pipefail

vm="$1"
ns="$2"
name="${vm}-pre-patch-$(date +%Y%m%d)"

oc apply -f - <<EOF
apiVersion: snapshot.kubevirt.io/v1beta1
kind: VirtualMachineSnapshot
metadata:
  name: ${name}
  namespace: ${ns}
spec:
  source:
    apiGroup: kubevirt.io
    kind: VirtualMachine
    name: ${vm}
EOF

oc wait vmsnapshot "${name}" -n "${ns}" --for condition=Ready --timeout=5m
oc get vmsnapshot "${name}" -n "${ns}" -o jsonpath='{.status.indications}{"\n"}'
```

*Usage: ./pre-patch.sh lab-reports clinic. It creates a dated snapshot and waits until it is Ready.*

> **Note**
> 
> Ceph RBD snapshots are copy on write. They use almost no space when taken, then grow as the disk changes. Keeping dozens of old snapshots slowly eats your storage, so delete them once a patch is confirmed good.

---

## 5. Restoring From a Snapshot

Restoring replaces the VM's disks with new PVCs created from the snapshots and puts the saved spec back. Stop the VM first so nothing is writing to the old disks.

![Restore flow in two rows. First row from left to right: stop the VM with virtctl stop. Create a VirtualMachineRestore that names the snapshot, highlighted in yellow. New PVCs are made from the snapshots. Second row: the VM spec is updated to point at the new PVCs. Finally start the VM and the old state is back.](../images/openshift-vm-snapshots/1796028391925-793888532.png)

*A restore never edits the old disks in place. It builds new PVCs and swaps the VM over to them.*

```yaml
apiVersion: snapshot.kubevirt.io/v1beta1
kind: VirtualMachineRestore
metadata:
  name: lab-reports-rollback
  namespace: clinic
spec:
  target:
    apiGroup: kubevirt.io
    kind: VirtualMachine
    name: lab-reports
  virtualMachineSnapshotName: lab-reports-pre-patch
```

```bash
virtctl stop lab-reports -n clinic
oc apply -f restore.yaml
oc get vmrestore -n clinic
virtctl start lab-reports -n clinic
```

When the restore has finished, `oc get vmrestore` shows:

```plaintext
NAME                   TARGETKIND       TARGETNAME    COMPLETE   RESTORETIME   ERROR
lab-reports-rollback   VirtualMachine   lab-reports   true       41s
```

Everything written after the snapshot is lost on the restored disks, including database rows and logs. If you need a copy of the snapshot without touching the original VM, clone a new VM from it with a `VirtualMachineClone` or the console's create from snapshot option instead.

---

## 6. Snapshots Compared With Similar Tools

| Tool | What it captures | Where it lives | Typical use |
|---|---|---|---|
| VirtualMachineSnapshot | VM spec plus every snapshot capable disk | Same namespace and storage | Undo before a patch or risky change |
| Plain VolumeSnapshot | One PVC only, no VM spec | Same namespace and storage | Copying a single data disk |
| VirtualMachineClone | A new VM from a VM or a snapshot | Same cluster | Test copies of production VMs |
| OADP backup with Data Mover | Objects plus disk data | Object storage outside the cluster | Disaster recovery |
| VMware style memory snapshot | Disks plus RAM | Not offered by OpenShift Virtualization | Not available, plan around disk only |

---

## 7. Saanvi's Patch Night, Done Properly

The next month Saanvi ran the patch window again with snapshots in the runbook.

1. **Check storage:** confirm every data disk shows `enabled: true` in `volumeSnapshotStatuses`.
2. **Snapshot:** run `./pre-patch.sh lab-reports clinic` and confirm `GuestAgent` in the indications.
3. **Patch:** `dnf update -y` and reboot inside the guest.
4. **Test:** open the reporting app and generate one sample report.
5. **If it fails:** `virtctl stop`, apply the VirtualMachineRestore, `virtctl start`.
6. **If it works:** keep the snapshot for 7 days, then `oc delete vmsnapshot lab-reports-pre-patch -n clinic`.

The same OpenSSL problem did appear on one VM. This time the rollback took four minutes, no reports were delayed, and Saanvi fixed the app compatibility on Monday during working hours.

> 💡 **What changed**
> 
> The patch and the bug were the same. What changed was having a known good point to return to, taken seconds before the risky step, with the guest frozen so the disks were consistent.

---

## 8. Common Myths

**✅ Pros**

- Reality: snapshots live in the same namespace and storage, so they are not backups.
- Reality: OpenShift Virtualization snapshots capture disks only, not memory.
- Reality: running VMs can be snapshotted, and the guest agent makes it consistent.
- Reality: copy on write snapshots grow over time, so old ones cost real storage.

**❌ Cons**

- Myth: a snapshot protects you if the namespace is deleted.
- Myth: restoring brings back the VM exactly as it was in RAM.
- Myth: you must shut the VM down to take a snapshot.
- Myth: snapshots are free, so keep them forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No guest agent in the VM | Snapshots are only crash consistent | Install qemu-guest-agent and check for GuestAgent |
| Disks on a class without snapshot support | Some disks are silently left out or the snapshot fails | Check volumeSnapshotStatuses before relying on it |
| Restoring while the VM runs | The restore waits or the guest sees disks change | Stop the VM, restore, then start it |
| Keeping every snapshot | Ceph pool usage creeps up month after month | Delete snapshots once a change is confirmed |
| Calling snapshots backups | One namespace delete removes VM and snapshots together | Add real backups with OADP |

---

## 10. Interview Questions on This Topic

Expect these in OpenShift Virtualization and VMware migration interviews.

| Question | What a strong answer includes |
|---|---|
| What does a VM snapshot capture? | VM spec in snapshot content plus a CSI VolumeSnapshot per disk; no memory |
| Can you snapshot a running VM? | Yes; with the guest agent the file systems are frozen, shown by the GuestAgent indication |
| What does storage need? | A CSI driver with snapshot support and a VolumeSnapshotClass |
| How do you restore? | Stop the VM, create a VirtualMachineRestore naming the snapshot, start the VM |
| Is a snapshot a backup? | No; it shares the namespace and storage, so use OADP for real backups |

#### A weak answer and a strong one

> Snapshots save the VM so you can restore it later if something goes wrong.

> A VirtualMachineSnapshot saves the VM spec and takes a CSI snapshot of each disk. With the QEMU guest agent the file systems are frozen first, so it is consistent, but memory is not captured. To roll back I stop the VM, apply a VirtualMachineRestore and start it again. We snapshot before every patch window, and last month that turned a broken OpenSSL update into a four minute rollback. Snapshots share the VM's storage, so we also run OADP backups.

---

## 11. Try This Today

You can try snapshots for free on a laptop with about 16 GB of RAM.

- **Start a cluster:** `minikube start --memory 8g --cpus 4`, then enable the `kubevirt`, `volumesnapshots` and `csi-hostpath-driver` addons.
- **Add CDI:** install the Containerized Data Importer from its GitHub release manifests so you can import a disk image into a PVC.
- **Create a VM:** use a DataVolume that imports a Fedora cloud image onto the `csi-hostpath-sc` storage class, and start it.
- **Snapshot and break:** apply a VirtualMachineSnapshot, then log in with `virtctl console` and delete a file such as `/etc/motd`.
- **Restore:** stop the VM, apply a VirtualMachineRestore, start it and check that the file is back.

---

## 12. Key Takeaways

- A VirtualMachineSnapshot saves the VM spec plus one CSI VolumeSnapshot per disk, but not memory.
- With the QEMU guest agent, running VMs are frozen briefly for a consistent snapshot.
- Check volumeSnapshotStatuses and the VolumeSnapshotClass before trusting snapshots.
- Restore by stopping the VM, applying a VirtualMachineRestore and starting it again.
- Snapshots share the VM's namespace and storage, so delete old ones and never treat them as backups.
- Next up is **VM backup**, which shows how OADP copies VMs out of the cluster so they survive a deleted namespace or a lost cluster.
