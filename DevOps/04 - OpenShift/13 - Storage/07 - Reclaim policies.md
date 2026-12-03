# Reclaim policies

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-reclaim-policies

Kabir was a platform engineer at a logistics startup in Gurugram that ran OpenShift 4.16 on AWS. The AWS bill had crossed ₹18 lakh a month, and the CTO asked for a cleanup. On a Friday afternoon Kabir listed 40 projects with no deployments in the last 90 days and started deleting them one by one. One of them was `reports-legacy`.

It was not legacy. A PostgreSQL StatefulSet in that project held 14 months of delivery reports on a 300Gi `gp3-csi` volume, and the finance team used it for monthly GST reconciliation. When the project went, the claim went, and because the storage class said `Delete`, the EBS volume behind it was gone within a minute. The newest snapshot was six days old. Restoring it took 9 hours, and two engineers spent the weekend rebuilding six days of reports from raw event logs. One field on one PersistentVolume decided all of that. That field is the reclaim policy.

![Map of this topic. A black header node reads Reclaim policies and points to six parts in a dashed box. The three policies, Retain, Delete and Recycle. Changing live PVs, one oc patch command. When a claim goes, Released or deleted. Recovering data, rebinding a Released PV. Where it comes from, StorageClass or PV. Interview questions, what they really ask.](../images/openshift-reclaim-policies/1796025296342-622039852.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Reclaim Policy Is

> 💡 **In one line**
> 
> A reclaim policy is the field persistentVolumeReclaimPolicy on a PersistentVolume that tells OpenShift what to do with the volume and its data after the claim bound to it is deleted: keep it, or delete it.

A PV outlives the pod that uses it, but it does not automatically outlive its claim. The moment a PVC is deleted, whether by `oc delete pvc`, by deleting a StatefulSet's claims, or by deleting the whole project, the PV controller looks at the reclaim policy on the PV and acts on it. There is no confirmation prompt and no recycle bin.

Deleting a pod or a Deployment does not touch the claim, so the policy does not apply there. It only matters when the **PVC** itself goes away.

---

## 2. The Three Policies

| Policy | What happens after the PVC is deleted | Where you see it | Use it for |
|---|---|---|---|
| Delete | The PV object and the real disk are deleted by the provisioner | Default for dynamic PVs from most StorageClasses | Scratch data, caches, CI workspaces, test projects |
| Retain | The PV moves to Released and the disk with its data is kept | Default for PVs created by hand | Databases, anything you cannot rebuild |
| Recycle | Old behaviour that wiped files with a basic delete and reused the PV | Deprecated, only ever for NFS and hostPath | Nothing; do not use it |

In practice you choose between **Retain** and **Delete**. Recycle is deprecated upstream and CSI drivers do not support it. The modern way to give a clean volume to the next user is dynamic provisioning.

---

## 3. What Happens When a Claim Is Deleted

![Flow after a PVC is deleted. A black node says the PVC is deleted, by hand or with its project. It leads to the PV reclaim policy, read by the PV controller, in yellow. One branch, Delete, in grey, means the provisioner removes the disk, and ends in a grey node saying the PV and EBS volume are gone and the data cannot come back. The other branch, Retain, in yellow, makes the PV Released, and ends in a white node saying the disk and data are kept and the admin decides what next.](../images/openshift-reclaim-policies/1796025297718-245330524.png)

*The same delete command has opposite results depending on one field.*

- **Delete:** the external provisioner calls the CSI driver, which deletes the EBS volume, vSphere disk or Ceph image. Then the PV object is removed.
- **Retain:** the PV stays with status `Released`. Its `claimRef` still names the old claim, so no new claim can bind to it by accident.

Two protections sit in front of this. The `kubernetes.io/pvc-protection` finalizer stops a PVC from being removed while any pod still mounts it, so the claim shows `Terminating` until the pod is gone. The `kubernetes.io/pv-protection` finalizer does the same for a PV that is still bound. Neither one saves you once the pod is deleted, which is what happens when a whole project is deleted.

---

## 4. Where the Policy Comes From

For a dynamically provisioned volume, the PV copies the `reclaimPolicy` of its StorageClass at creation time. If the StorageClass does not set it, the value is `Delete`. For a PV you write by hand, the default is `Retain`.

```bash
oc get storageclass
```

*On an OpenShift 4.16 cluster installed on AWS the output looks like this; ages will differ.*

```plaintext
NAME                PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp2-csi             ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   412d
gp3-csi (default)   ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   412d
```

Every claim that took the default class got `Delete`, including the finance database. The reclaim policy of a StorageClass cannot be edited after creation, so the clean fix is a second class for data that must survive.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-csi-retain
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  encrypted: "true"
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
```

*Same driver and disk type as gp3-csi, but every PV it creates keeps its disk when the claim is deleted.*

- **reclaimPolicy: Retain:** copied into every PV this class creates.
- **volumeBindingMode: WaitForFirstConsumer:** creates the disk only after the pod is scheduled, so it lands in the right zone.
- **allowVolumeExpansion:** lets teams grow the claim later without moving data.

---

## 5. Changing the Policy on a Live PV

A new class only helps new claims. For volumes that already exist, you can change the policy directly on the PV. This is safe on a bound, running volume and does not restart anything.

```bash
oc patch pv pvc-7c2e4a91-3b5d-4f8e-a6c1-9d0b2e8f4a17 -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
oc get pv pvc-7c2e4a91-3b5d-4f8e-a6c1-9d0b2e8f4a17
```

*Needs cluster admin rights, because PVs are cluster scoped.*

```plaintext
persistentvolume/pvc-7c2e4a91-3b5d-4f8e-a6c1-9d0b2e8f4a17 patched
NAME                                       CAPACITY   ACCESS MODES   RECLAIM POLICY   STATUS   CLAIM                     STORAGECLASS   VOLUMEATTRIBUTESCLASS   REASON   AGE
pvc-7c2e4a91-3b5d-4f8e-a6c1-9d0b2e8f4a17   200Gi      RWO            Retain           Bound    orders/data-orders-pg-0   gp3-csi        <unset>                          233d
```

> **Note**
> 
> The PV still says gp3-csi in STORAGECLASS. The policy now lives on the PV itself and no longer follows the class.

---

## 6. Bringing Back a Released Volume

A Released PV keeps the old `claimRef`, so it will never bind to a new claim by itself. That is deliberate: the old data might be private to another team. To reuse it, an admin removes the reference on purpose.

![Recovery flow in two rows. First row from left to right: a Released PV with the old claimRef still set, then remove the claimRef with one oc patch, highlighted in yellow, then the PV is Available with the data still on disk. Second row: a new PVC with volumeName and the same storage class, then bound again to the old disk in yellow, then the app starts with all old data, shown as the black outcome node.](../images/openshift-reclaim-policies/1796025298685-176305359.png)

*Rebinding a Released PV is how Retain turns an accident into a short outage.*

```bash
oc patch pv pvc-7c2e4a91-3b5d-4f8e-a6c1-9d0b2e8f4a17 --type json -p '[{"op":"remove","path":"/spec/claimRef"}]'
oc get pv pvc-7c2e4a91-3b5d-4f8e-a6c1-9d0b2e8f4a17 -o jsonpath='{.status.phase}{"\n"}'
```

*Removing claimRef moves the PV from Released to Available.*

```plaintext
persistentvolume/pvc-7c2e4a91-3b5d-4f8e-a6c1-9d0b2e8f4a17 patched
Available
```

Then create the claim again with the same name the StatefulSet expects, the same class and the PV pinned with `volumeName`:

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: data-orders-pg-0
  namespace: orders
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: gp3-csi
  volumeName: pvc-7c2e4a91-3b5d-4f8e-a6c1-9d0b2e8f4a17
  resources:
    requests:
      storage: 200Gi
```

*The class must match the PV's storageClassName, or the claim stays Pending.*

Retain has a cost too. A Released volume is still a real disk, and you keep paying for every GB until someone deletes it. This small script lists Released PVs so they get reviewed every month:

```bash
#!/usr/bin/env bash
set -euo pipefail

oc get pv --no-headers \
  -o custom-columns=NAME:.metadata.name,PHASE:.status.phase,SIZE:.spec.capacity.storage,NS:.spec.claimRef.namespace,CLAIM:.spec.claimRef.name |
  awk '$2 == "Released" { print $1, $3, $4 "/" $5 }'
```

```plaintext
pvc-0b8f3d21-6a4e-4c9b-8e7f-1a2d3c4b5e6f 50Gi qa-perf/data-redis-0
pvc-5e9a1c7d-2f3b-4d8e-9a6c-0b1e2f3a4d5c 300Gi reports-legacy/data-reports-pg-0
```

To finally remove a retained disk, delete the PV object and then delete the backing volume in the cloud console or with your cloud CLI. With Retain, deleting the PV object alone leaves the disk in place.

---

## 7. Kabir's Setup, Done Properly

After the weekend, Kabir and the team lead wrote down a storage policy and applied it the following Tuesday. It took about an hour.

1. **Create gp3-csi-retain** and tell every team that databases and anything not rebuildable must use it.
2. **Patch existing database PVs** to Retain with `oc patch pv`. There were 11 of them.
3. **Keep gp3-csi as the default** with Delete, so caches, CI workspaces and test projects clean up after themselves.
4. **Add a review step** before deleting any project: `oc get pvc -n PROJECT` and check each claim's owner.
5. **Run the Released PV report monthly** and delete disks only after the owning team signs off.
6. **Keep snapshots anyway**, because Retain protects against deleted claims, not against a bad migration or a corrupt table.

> 💡 **What changed**
> 
> The cleanup itself was a good idea. What was missing was a deliberate choice about which data could disappear with its claim. With Retain on the finance database, the same mistake would have meant a Released PV, one patch, one new claim and about 15 minutes of downtime instead of 9 hours and a lost weekend.

Two months later a developer deleted the wrong claim in the `orders` project during a test. The PV went to Released, Kabir ran the two commands from section 6, and Postgres came back with every row in 12 minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: dynamic PVs usually get Delete from the StorageClass unless you choose otherwise.
- Reality: a Released PV keeps its claimRef and will not bind to a new claim until an admin removes it.
- Reality: Retain protects against a deleted claim only; you still need snapshots and backups.
- Reality: you can patch the policy on a live PV at any time without downtime.

**❌ Cons**

- Myth: OpenShift keeps your data by default when a claim is deleted.
- Myth: a Released PV is immediately ready for the next claim.
- Myth: Retain is a backup strategy.
- Myth: the reclaim policy is fixed once the volume is created.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Databases on a Delete class | Deleting the claim or project destroys the disk | Use a Retain class or patch the PV to Retain |
| Deleting projects without checking claims | Every PVC and its Delete volumes go with it | Run oc get pvc in the project first |
| Editing reclaimPolicy on a StorageClass | The API rejects the change | Create a new class and patch existing PVs |
| Never cleaning Released PVs | Orphaned disks keep adding to the cloud bill | Report Released PVs monthly and delete with sign off |
| Using Recycle | Deprecated and unsupported by CSI drivers | Use dynamic provisioning for clean volumes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What reclaim policies exist? | Retain, Delete, and Recycle as deprecated |
| What is the default for dynamic PVs? | Taken from the StorageClass, Delete when unset |
| What does Released mean? | Claim deleted, data kept, claimRef still set, not bindable yet |
| How do you reuse a Released PV? | Remove claimRef, then bind a new PVC with volumeName and the same class |
| How do you protect an existing database volume? | oc patch pv to Retain, plus snapshots and backups |

#### A weak answer and a strong one

> Retain keeps the data and Delete deletes it.

> The reclaim policy on a PV decides what happens after its claim is deleted. Delete removes the PV and the real disk, which is the usual default from a StorageClass. Retain moves the PV to Released and keeps the disk, and I can rebind it by removing claimRef and creating a claim with volumeName. I keep databases on a Retain class, patch older PVs to Retain, and review Released disks monthly because they still cost money. Retain is not a backup, so snapshots still run.

---

## 11. Try This Today

PVs are cluster scoped, so use OpenShift Local, which is free and gives you cluster admin. Plan for about 20 minutes.

- **Check the default:** run `oc get storageclass` and note the RECLAIMPOLICY of the default class.
- **Make a claim:** create a 1Gi PVC and a pod that writes a file into it, then find its PV with `oc get pv`.
- **Switch to Retain:** patch that PV to Retain, delete the pod and the PVC, and watch the PV turn Released.
- **Bring it back:** remove the claimRef, create a new PVC with `volumeName`, mount it in a new pod and check that your file is still there.

---

## 12. Key Takeaways

- The reclaim policy on a PV decides what happens to the disk after its claim is deleted.
- Delete removes the PV and the real disk; Retain keeps the disk and marks the PV Released.
- Dynamic PVs copy the StorageClass reclaimPolicy, which defaults to Delete; hand made PVs default to Retain.
- oc patch pv changes the policy on a live volume, and removing claimRef lets a Released PV bind again.
- Retain is not a backup, and Released disks still cost money until someone deletes them.
- Next up is **CSI**, which explains the Container Storage Interface, the drivers that actually create, attach and delete these volumes on OpenShift.
