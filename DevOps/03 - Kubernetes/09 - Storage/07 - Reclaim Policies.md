# Reclaim Policies

*Kubernetes › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-reclaim-policies

Yuvan worked on the platform team of a payments company in Chennai. One of the clusters ran an internal reports service backed by MySQL, holding three years of GST invoice data for 4,000 merchants on a 180 GiB EBS volume. On a Tuesday evening, a teammate cleaning up old test environments ran `kubectl delete namespace reports`, believing it was a leftover copy. It was the real one.

The namespace took the PVC with it. The StorageClass used the default reclaim policy, `Delete`, so within about a minute the EBS CSI driver deleted the disk itself. The latest backup was six days old. It took 14 hours and two finance analysts re-entering data to recover, and the merchant reports page showed errors the whole time. Yuvan spent the next week making sure a single delete could never destroy production data again, and it all came down to one field: the reclaim policy.

![Map of this topic. A black header node reads Reclaim Policies and points to six parts. Retain and Delete, keep or destroy the disk. Switching live PVs, one patch command. Where it lives, PV and StorageClass. Recovering data, Released back to Bound. On PVC delete, what really happens. Interview questions, what they really ask.](../images/kubernetes-reclaim-policies/1796029049080-523916213.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Reclaim Policy Is

> 💡 **In one line**
> 
> A reclaim policy is the setting on a PersistentVolume that tells Kubernetes what to do with the underlying disk and its data once the PersistentVolumeClaim using it is deleted: destroy it, or keep it for a human to decide.

A PVC is a request, and a PV is the real volume that satisfied it. When the request goes away, Kubernetes must decide what happens to the volume. That decision is stored in `spec.persistentVolumeReclaimPolicy` on the PV. It is a small field with big consequences, because it decides whether your data survives a mistaken delete.

Think of renting a locker at a railway station. When you hand the key back, the staff can either empty the locker and give it to the next person, or lock it with your bags inside until someone checks. Delete is the first choice, Retain is the second.

---

## 2. The Three Policies

| Policy | What happens when the PVC is deleted | Status of the PV | When to use it |
|---|---|---|---|
| Delete | The PV object and the real disk are both deleted | Gone | Scratch data, caches, test and preview environments |
| Retain | The PV and disk stay; data is untouched | Released | Databases, anything you cannot rebuild quickly |
| Recycle | Deprecated basic wipe (rm -rf) so the PV can be reused | Available | Do not use; dynamic provisioning replaced it |

Two defaults trip people up. A **dynamically provisioned** PV copies the `reclaimPolicy` of its StorageClass, and if the class does not set one, it is `Delete`. A **manually created** PV defaults to `Retain` if you leave the field out. So the volumes most teams create every day, through dynamic provisioning, are the ones that get destroyed by default.

---

## 3. Where the Policy Lives

The policy is set in two places, and it matters which one you change.

- **StorageClass reclaimPolicy:** a template. Every new PV created by the class gets this value. The field cannot be edited after the class is created.
- **PV persistentVolumeReclaimPolicy:** the value that actually counts. Each PV keeps its own copy, and you can patch it at any time.

Changing or replacing a StorageClass never touches PVs that already exist. Yuvan created a second class for stateful workloads instead of editing the old one.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-retain
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  encrypted: "true"
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
```

*gp3-retain.yaml, a class for data that must survive a deleted claim.*

```bash
kubectl get storageclass
kubectl get pv
```

On an EKS 1.31 cluster in ap-south-1 the output looks like this; names and ages will differ.

```plaintext
NAME            PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp3 (default)   ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   3y
gp3-retain      ebs.csi.aws.com   Retain          WaitForFirstConsumer   true                   12s

NAME                                       CAPACITY   ACCESS MODES   RECLAIM POLICY   STATUS   CLAIM                 STORAGECLASS   VOLUMEATTRIBUTESCLASS   REASON   AGE
pvc-1a9c3f52-6d0e-4b7a-9e21-c84f5d3b7a10   20Gi       RWO            Delete           Bound    payments/redis-data   gp3            <unset>                          211d
pvc-8f0d4b6a-2e17-4c93-b5a8-71e9c0d2f346   250Gi      RWO            Delete           Bound    payments/pg-data      gp3            <unset>                          2y
```

The `RECLAIM POLICY` column is the one to scan. Both payments volumes above would be destroyed by a mistaken namespace delete.

---

## 4. What Happens When a PVC Is Deleted

![Flow when a claim goes away, top to bottom. A PVC is deleted, or its namespace is deleted. The PV controller, in yellow, reads the reclaim policy. On the Delete branch, the provisioner deletes the disk and the PV object is removed, shown in black. On the Retain branch, the PV becomes Released and the disk and data are kept, in yellow, and then an admin decides to reuse, back up or delete it, shown in black.](../images/kubernetes-reclaim-policies/1796029049912-897295152.png)

*Delete ends with no disk. Retain ends with a human decision.*

1. A PVC is deleted directly, or indirectly when its namespace is deleted. If a running pod still uses it, the `kubernetes.io/pvc-protection` finalizer keeps it in Terminating until the pod is gone.
2. The PV controller in kube-controller-manager notices the PV has lost its claim and reads the reclaim policy.
3. With **Delete**, the CSI driver's provisioner calls `DeleteVolume`, the cloud disk is destroyed, and the PV object is removed.
4. With **Retain**, the PV moves to **Released**. It still points at the old claim through `spec.claimRef`, so no new claim can grab it by accident.

> **Note**
> 
> A Released PV is not Available. Kubernetes will not hand old data to a new claim on its own, because that could leak one team's data to another.

---

## 5. Yuvan's Incident, Replayed

Here is what Yuvan saw that Tuesday, reconstructed from the audit log and shell history.

```bash
kubectl get pv | grep reports
aws ec2 describe-volumes --volume-ids vol-07c3e9a1b5d2f4e68 --region ap-south-1
```

```plaintext
An error occurred (InvalidVolume.NotFound) when calling the DescribeVolumes operation: The volume 'vol-07c3e9a1b5d2f4e68' does not exist.
```

The first command printed nothing: the PV object was gone. The second confirmed the EBS volume itself had been deleted. With `Retain`, the same delete would have left a Released PV and an intact disk, and the fix would have taken ten minutes instead of fourteen hours.

---

## 6. Switching Live Volumes to Retain

You do not need to recreate anything to protect existing data. The PV field can be patched in place.

```bash
kubectl patch pv pvc-8f0d4b6a-2e17-4c93-b5a8-71e9c0d2f346 -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
kubectl get pv pvc-8f0d4b6a-2e17-4c93-b5a8-71e9c0d2f346 -o custom-columns=NAME:.metadata.name,POLICY:.spec.persistentVolumeReclaimPolicy,STATUS:.status.phase
```

```plaintext
persistentvolume/pvc-8f0d4b6a-2e17-4c93-b5a8-71e9c0d2f346 patched
NAME                                       POLICY   STATUS
pvc-8f0d4b6a-2e17-4c93-b5a8-71e9c0d2f346   Retain   Bound
```

To fix a whole cluster, Yuvan wrote a small script that patches every PV with Delete whose claim lives in a critical namespace.

```bash
#!/usr/bin/env bash
set -euo pipefail

kubectl get pv -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.spec.persistentVolumeReclaimPolicy}{"\t"}{.spec.claimRef.namespace}{"\n"}{end}' |
  while IFS=$'\t' read -r pv policy ns; do
    if [[ "$policy" == "Delete" && "$ns" =~ ^(reports|payments|prod)$ ]]; then
      echo "Setting Retain on $pv in $ns"
      kubectl patch pv "$pv" -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
    fi
  done
```

*protect-pvs.sh. The jsonpath prints name, policy and claim namespace per PV; the loop patches only critical ones.*

```plaintext
Setting Retain on pvc-1a9c3f52-6d0e-4b7a-9e21-c84f5d3b7a10 in payments
persistentvolume/pvc-1a9c3f52-6d0e-4b7a-9e21-c84f5d3b7a10 patched
Setting Retain on pvc-8f0d4b6a-2e17-4c93-b5a8-71e9c0d2f346 in payments
persistentvolume/pvc-8f0d4b6a-2e17-4c93-b5a8-71e9c0d2f346 patched
```

---

## 7. Recovering a Released Volume

Retain only helps if you know how to bring the data back. A month later a similar mistake hit the rebuilt reports namespace, and this time the PV showed up as Released.

![Recovery flow in two rows. Top row: PV Released with claimRef still set, then snapshot the disk as a safety copy first, then remove claimRef with kubectl patch pv, in yellow. Bottom row: PV Available, free for one claim, then a new PVC with volumeName set, in yellow, then Bound again with the data back, in black.](../images/kubernetes-reclaim-policies/1796029050602-489784731.png)

*Snapshot first, clear the old claim, then bind a new claim to the exact PV by name.*

```bash
kubectl get pv pvc-4e7b2d19-8c3a-4f60-a5d1-9b2c7e0f3a68
kubectl patch pv pvc-4e7b2d19-8c3a-4f60-a5d1-9b2c7e0f3a68 --type json -p '[{"op":"remove","path":"/spec/claimRef"}]'
kubectl get pv pvc-4e7b2d19-8c3a-4f60-a5d1-9b2c7e0f3a68
```

*Before removing claimRef, Yuvan took an EBS snapshot of the volume from the console as a safety copy.*

```plaintext
NAME                                       CAPACITY   ACCESS MODES   RECLAIM POLICY   STATUS     CLAIM                STORAGECLASS   VOLUMEATTRIBUTESCLASS   REASON   AGE
pvc-4e7b2d19-8c3a-4f60-a5d1-9b2c7e0f3a68   180Gi      RWO            Retain           Released   reports/mysql-data   gp3-retain     <unset>                          34d
persistentvolume/pvc-4e7b2d19-8c3a-4f60-a5d1-9b2c7e0f3a68 patched
NAME                                       CAPACITY   ACCESS MODES   RECLAIM POLICY   STATUS      CLAIM   STORAGECLASS   VOLUMEATTRIBUTESCLASS   REASON   AGE
pvc-4e7b2d19-8c3a-4f60-a5d1-9b2c7e0f3a68   180Gi      RWO            Retain           Available           gp3-retain     <unset>                          34d
```

Now a new claim names the PV directly. The class, access mode and size must be compatible with the PV.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: mysql-data
  namespace: reports
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: gp3-retain
  volumeName: pvc-4e7b2d19-8c3a-4f60-a5d1-9b2c7e0f3a68
  resources:
    requests:
      storage: 180Gi
```

*mysql-data-rebind.yaml. volumeName pins this claim to the old PV so no new disk is created.*

```plaintext
persistentvolumeclaim/mysql-data created
NAME         STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
mysql-data   Bound    pvc-4e7b2d19-8c3a-4f60-a5d1-9b2c7e0f3a68   180Gi      RWO            gp3-retain     <unset>                 3s
```

---

## 8. Yuvan's Cluster, Fixed Properly

1. **Audit:** list every PV with its policy and claim namespace, and mark which data cannot be rebuilt.
2. **Patch:** run protect-pvs.sh so every critical PV is Retain right now.
3. **New class:** add gp3-retain and point every StatefulSet and database PVC at it.
4. **Keep Delete where it fits:** preview environments and caches stay on gp3 so they clean up after themselves.
5. **Back up anyway:** schedule daily EBS snapshots, because Retain does not protect against bad writes or a deleted disk in the console.
6. **Clean up on purpose:** review Released PVs every Friday, snapshot and delete the ones nobody needs, so retained disks do not quietly cost money.
7. **Write the runbook:** the recovery steps from section 7 go into the team wiki, practised once a quarter.

> 💡 **What changed**
> 
> Yuvan stopped trusting that nobody would ever delete the wrong thing. With Retain on critical volumes, a mistaken delete became a Released PV and a ten minute recovery, not a lost disk and a fourteen hour outage.

When the reports namespace was deleted by mistake a second time, the merchants never noticed. The service was back on the same disk, with zero data lost, in eleven minutes.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: dynamic PVs default to Delete, so production data needs an explicit Retain.
- Reality: Retain protects only against PVC deletion; you still need snapshots and backups.
- Reality: the PV field can be patched live, without restarting any pod.
- Reality: a Released PV needs claimRef removed before a new claim can bind it.

**❌ Cons**

- Myth: Kubernetes always keeps your data when a claim is deleted.
- Myth: Retain is a backup strategy.
- Myth: you must recreate a volume to change its reclaim policy.
- Myth: a Released PV is picked up by the next matching claim automatically.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving databases on the default Delete class | A namespace delete destroys the disk | Use a Retain class or patch the PV |
| Editing the StorageClass and expecting old PVs to change | Existing PVs keep their own policy | Patch each existing PV |
| Forgetting Released PVs | Retained disks keep costing money for months | Review and delete them on a schedule |
| Removing claimRef before taking a snapshot | Any mistake while rebinding has no safety copy | Snapshot first, then rebind |
| Using Recycle | Deprecated and limited to a few volume types | Use dynamic provisioning with Delete |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What reclaim policies exist? | Delete, Retain, and deprecated Recycle, with what each does to the disk |
| What is the default? | Delete for dynamic PVs from a class, Retain for manually created PVs |
| Can you change the policy of a live volume? | Yes, kubectl patch pv on persistentVolumeReclaimPolicy; StorageClass is immutable |
| What does Released mean? | Claim deleted, data kept, claimRef still set, not available for new claims |
| How do you reuse a Released PV? | Snapshot, remove claimRef, new PVC with volumeName, matching class and size |

#### A weak answer and a strong one

> Retain keeps the volume and Delete deletes it when you delete the PVC.

> The reclaim policy lives on each PV and decides what happens to the real disk after the claim goes. Dynamic PVs inherit the class policy, which defaults to Delete, so I put databases on a Retain class and patch older PVs. Retain leaves the PV Released with its claimRef set; to recover I snapshot the disk, remove claimRef and bind a new PVC with volumeName. Retain is not a backup, so snapshots still run daily.

The strong answer covers defaults, the Released state and a real recovery path, which is exactly what interviewers probe next.

---

## 11. Try This Today

Practise the whole cycle for free on a kind cluster in about 20 minutes.

- **Create a cluster:** run `kind create cluster --name reclaim-lab`.
- **See Delete:** create a PVC and a busybox pod on the default `standard` class, write a file, delete both, and watch the PV disappear with `kubectl get pv`.
- **Switch to Retain:** create a new PVC and pod, then patch the new PV to Retain.
- **See Released:** delete the pod and PVC and confirm the PV shows `Released`.
- **Recover:** remove claimRef with the JSON patch from section 7, create a PVC with `volumeName`, mount it in a new pod and read your file back.

---

## 12. Key Takeaways

- The reclaim policy decides what happens to the real disk after its PVC is deleted.
- Dynamic PVs inherit the StorageClass policy, which defaults to Delete; manual PVs default to Retain.
- Patch persistentVolumeReclaimPolicy on live PVs to protect them; StorageClass changes do not reach old PVs.
- Retain leaves a Released PV; snapshot it, remove claimRef and bind a new PVC with volumeName to recover.
- Retain is not a backup, and retained disks cost money until someone cleans them up.
- Next up is **Stateful Storage Concepts**, which shows how StatefulSets, volumeClaimTemplates and stable identities give each database replica its own disk.
