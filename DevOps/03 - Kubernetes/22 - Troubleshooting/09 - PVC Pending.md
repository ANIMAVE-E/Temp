# PVC Pending

*Kubernetes › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pvc-pending

Kartik was a DevOps engineer at a health tech startup in Chennai that ran appointment booking for about 3,500 clinics. One Sunday at 2 AM the team began a planned two hour window to move the main Postgres database, a StatefulSet with a 100 GiB volume, onto a brand new Amazon EKS cluster running Kubernetes 1.31. The data dump was ready. The manifests had worked on the old cluster for a year.

Kartik applied the StatefulSet and waited for `postgres-0` to start. It stayed Pending. So did its claim, `data-postgres-0`. Five minutes became twenty, then fifty. Kartik deleted the pod, reapplied the manifest and even tried a smaller disk. Nothing moved. The window ran 40 minutes over, and about 900 early morning bookings failed before the old cluster was switched back on.

The manifests were not wrong. The new cluster was missing two things the old one had quietly provided. This lesson shows how a PersistentVolumeClaim gets bound, how to read exactly why it is stuck, and how Kartik fixed it in ten minutes the following week.

![Map of this topic. A black header node, PVC Pending, points to a dashed box with six parts. How binding works, the static and dynamic paths. Provisioner failures, the CSI driver and IAM. Read the events, describe tells you why. Static PV mismatch, size, mode and class. No StorageClass, a missing default class. And interview questions, what they really ask.](../images/kubernetes-pvc-pending/1796029503744-80437548.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What PVC Pending Means

> 💡 **In one line**
> 
> A PVC is Pending when Kubernetes has not yet linked it to a PersistentVolume, either because no existing volume matches it, because no provisioner has created one, or, with WaitForFirstConsumer, because no pod has asked for it yet.

A **PersistentVolumeClaim** (PVC) is a request for storage: a size, an access mode and usually a StorageClass. A **PersistentVolume** (PV) is the actual disk, such as an EBS volume, an Azure Disk or an NFS share. Binding is the one to one link between them.

A pod that mounts an unbound claim cannot be scheduled. That is why a PVC problem almost always shows up first as a Pending pod with an event like this:

```plaintext
Warning  FailedScheduling  default-scheduler  0/3 nodes are available: pod has unbound immediate PersistentVolumeClaims. preemption: 0/3 nodes are available: 3 Preemption is not helpful for scheduling.
```

The pod is only the messenger. The real answer is always on the claim.

---

## 2. How a Claim Gets Bound

![Binding flow from top to bottom. A PVC is created asking for 100Gi ReadWriteOnce. A yellow node checks whether a StorageClass is set or a default exists, which decides the path. With no class, the static path runs: the PV controller matches an existing PV. With a class found, the binding mode is checked, Immediate or WaitForFirstConsumer. Then a yellow CSI provisioner node calls CreateVolume in the cloud, and a new PV is created and linked to the claim. Both paths end at a black node, PVC Bound, the pod can start.](../images/kubernetes-pvc-pending/1796029504507-159585514.png)

*Every Pending claim is stuck somewhere on one of these two paths.*

- **Static provisioning:** an admin creates PVs ahead of time. The PV controller binds a claim to an Available PV whose class, access modes, volume mode and selector match and whose size is equal or larger.
- **Dynamic provisioning:** the claim names a StorageClass, or the cluster has a default one. The CSI driver named in `provisioner` creates a new disk and a PV for it.
- **Immediate:** the disk is created as soon as the claim exists.
- **WaitForFirstConsumer:** the disk is created only after the scheduler picks a node for a pod using the claim, so the disk lands in the same zone as that node.

---

## 3. Read the Events First

Two commands answer most cases. The output below is from Kartik's new EKS 1.31 cluster; names and ages on yours will differ.

```bash
kubectl get pvc -n clinic
kubectl describe pvc data-postgres-0 -n clinic
```

```plaintext
NAME              STATUS    VOLUME   CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
data-postgres-0   Pending                                                     <unset>                 8m

Name:          data-postgres-0
Namespace:     clinic
StorageClass:
Status:        Pending
Volume:
Labels:        app=postgres
Finalizers:    [kubernetes.io/pvc-protection]
Capacity:
Access Modes:
VolumeMode:    Filesystem
Used By:       postgres-0
Events:
  Type    Reason         Age                From                         Message
  ----    ------         ----               ----                         -------
  Normal  FailedBinding  2m (x26 over 8m)   persistentvolume-controller  no persistent volumes available for this claim and no storage class is set
```

An empty `StorageClass` field and that message mean the claim never asked for a class and the cluster has no default. Here is a reference for the messages you will meet most often.

| Event message | What it means | Where to look next |
|---|---|---|
| no persistent volumes available for this claim and no storage class is set | No class on the claim and no default class | kubectl get storageclass |
| storageclass.storage.k8s.io "fast-ssd" not found | The claim names a class that does not exist | Fix the name or create the class |
| waiting for first consumer to be created before binding | WaitForFirstConsumer and no pod uses it yet | Normal; check the pod instead |
| Waiting for a volume to be created either by the external provisioner | No CSI driver is acting on the claim | Driver pods in kube-system |
| ProvisioningFailed with an AWS, Azure or GCP error | The driver tried and the cloud said no | The error text and the driver logs |

---

## 4. Cause One: No Default StorageClass

On the old cluster, the `gp2` StorageClass was marked as default, so claims without a class just worked. On newer EKS clusters, from Kubernetes 1.30 onwards, that gp2 class is no longer marked as default. Kartik's StatefulSet never set `storageClassName`, so it silently depended on a default.

```bash
kubectl get storageclass
```

```plaintext
NAME   PROVISIONER             RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp2    kubernetes.io/aws-ebs   Delete          WaitForFirstConsumer   false                  6d
```

No class shows `(default)` next to its name. The fix is a modern gp3 class marked as default:

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  encrypted: "true"
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
```

*The provisioner is the EBS CSI driver. WaitForFirstConsumer keeps each disk in the same Availability Zone as its pod.*

Since Kubernetes 1.28, Kubernetes also assigns a new default class to existing claims that have no class set, so `data-postgres-0` does not need to be recreated. A claim with `storageClassName: ""` is different: the empty string means "no class, static PVs only", and a default class never touches it.

> **Note**
> 
> Keep exactly one default StorageClass. If two are marked default, Kubernetes uses the most recently created one, which surprises people during upgrades.

---

## 5. Cause Two: The Provisioner Is Missing or Failing

After the gp3 class existed, Kartik's claim moved on and got stuck again with a new event:

```plaintext
Normal  ExternalProvisioning  12s (x8 over 1m)  persistentvolume-controller  Waiting for a volume to be created either by the external provisioner "ebs.csi.aws.com" or manually by the system administrator. If volume creation is delayed, please verify that the provisioner is running and correctly registered.
```

The class points at `ebs.csi.aws.com`, but on EKS the EBS CSI driver is an add-on you install yourself. No driver means nobody ever answers the request.

```bash
kubectl get csidrivers
kubectl get pods -n kube-system -l app.kubernetes.io/name=aws-ebs-csi-driver
```

```plaintext
No resources found
No resources found in kube-system namespace.
```

The driver is installed as an EKS add-on with an IAM role that has the AWS managed policy `AmazonEBSCSIDriverPolicy`. Without that role, the driver starts but every request fails:

```bash
aws eks create-addon --cluster-name clinic-prod --addon-name aws-ebs-csi-driver --service-account-role-arn arn:aws:iam::111122223333:role/AmazonEKS_EBS_CSI_DriverRole
kubectl logs -n kube-system deploy/ebs-csi-controller -c csi-provisioner --tail=20
```

*Install the driver with its IAM role, then read the provisioner sidecar's logs if claims still fail.*

```plaintext
Warning  ProvisioningFailed  3s  ebs.csi.aws.com_ebs-csi-controller-6d9f8b7c5-x2kqp  failed to provision volume with StorageClass "gp3": rpc error: code = Internal desc = Could not create volume "pvc-7c1e2a4b": could not create volume in EC2: operation error EC2: CreateVolume, https response error StatusCode: 403, api error UnauthorizedOperation: You are not authorized to perform this operation.
```

A 403 with UnauthorizedOperation always means IAM. Other ProvisioningFailed causes include hitting an EBS volume quota, asking for an access mode the driver cannot give, such as ReadWriteMany on EBS, or wrong values in `parameters`.

---

## 6. Cause Three: A Static PV That Almost Matches

With static provisioning, the claim binds only if every field lines up. This pair binds a 50 GiB NFS share for clinic reports:

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: reports-nfs
spec:
  capacity:
    storage: 50Gi
  accessModes:
    - ReadWriteMany
  persistentVolumeReclaimPolicy: Retain
  storageClassName: ""
  nfs:
    server: 10.0.4.20
    path: /exports/reports
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: reports
  namespace: clinic
spec:
  accessModes:
    - ReadWriteMany
  storageClassName: ""
  volumeName: reports-nfs
  resources:
    requests:
      storage: 50Gi
```

*`storageClassName: ""` on both sides keeps the default class away, and `volumeName` pins the claim to this exact PV.*

| Field | Rule for binding | Typical mismatch |
|---|---|---|
| storage | PV size must be equal or larger | Claim asks 100Gi, PV has 50Gi |
| accessModes | PV must offer every mode the claim asks for | Claim wants ReadWriteMany, PV is ReadWriteOnce |
| storageClassName | Must be the same string, including empty | PV has no class, claim gets the default |
| volumeMode | Filesystem or Block must match | Raw Block PV, Filesystem claim |
| claimRef | A Released PV still points at the old claim | PV stays Released and never Available |

```bash
kubectl get pv
kubectl patch pv reports-nfs --type=json -p '[{"op":"remove","path":"/spec/claimRef"}]'
```

*A Retain PV whose old claim was deleted stays Released. Removing claimRef makes it Available again, so only do it once you know the old data is safe to reuse.*

---

## 7. WaitForFirstConsumer and Zones

A claim that says *waiting for first consumer* is not broken. The provisioner is waiting for the scheduler to pick a node so it can create the disk in the right zone. If no pod uses the claim yet, it will wait forever, and that is correct.

Zones matter because an EBS volume lives in one Availability Zone. With Immediate binding, a disk can be created in ap-south-1a while every node with free capacity is in ap-south-1b. The claim shows Bound, but the pod then fails with `volume node affinity conflict`.

> 💡 **The real lesson**
> 
> A Pending PVC is never random. Kubernetes writes the exact reason into the claim's events. The skill is reading those events in order: class, provisioner, cloud error, and only then the static fields.

---

## 8. Kartik's Migration, Replayed Properly

![Decision flow for a Pending PVC. Step 1, in yellow: read kubectl describe pvc events. If the message says no storage class is set, fix the class by setting a default or storageClassName. If it says waiting for the provisioner, Step 2 in yellow: are the CSI driver pods running? If no, install the driver, the EBS CSI add-on. If yes, Step 3 in yellow: read the ProvisioningFailed message. If access is denied, fix IAM, the driver role and policy. For anything else, a black node says read the csi-provisioner logs for quota, zone or access mode problems.](../images/kubernetes-pvc-pending/1796029505306-164781461.png)

*Three steps, each driven by what the events actually say.*

The next Sunday, Kartik ran a preflight on the new cluster before touching Postgres. The whole check took ten minutes.

1. **Check the classes:** `kubectl get storageclass` and confirm exactly one shows `(default)`.
2. **Check the driver:** `kubectl get csidrivers` lists `ebs.csi.aws.com` and its controller pods are Running.
3. **Smoke test:** create a 1 GiB test claim and a busybox pod that mounts it, and wait for Bound.
4. **Pin the class:** set `storageClassName: gp3` in the StatefulSet's volumeClaimTemplates so it no longer depends on a default.
5. **Migrate:** apply the StatefulSet. `data-postgres-0` was Bound in 14 seconds.
6. **Clean up:** delete the test pod and claim, and add the preflight to the cluster setup runbook.

The database was serving traffic 55 minutes into the window, with no failed bookings.

---

## 9. Common Myths and Mistakes

**✅ Pros**

- Reality: Pending under WaitForFirstConsumer is normal until a pod uses the claim.
- Reality: the claim's events state the exact reason, so you rarely need to guess.
- Reality: recreating the pod changes nothing while the claim itself is unbound.
- Reality: cluster defaults differ, so pin storageClassName in production manifests.

**❌ Cons**

- Myth: every Pending PVC is a failure.
- Myth: PVC problems are hard to diagnose.
- Myth: deleting the pod will unstick the claim.
- Myth: a manifest that worked on one cluster works on every cluster.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on a default StorageClass | A new cluster has none and claims hang | Set storageClassName explicitly |
| Asking EBS or Azure Disk for ReadWriteMany | Provisioning fails, block disks attach to one node | Use EFS, Azure Files or another shared file system |
| Installing the CSI driver without IAM | 403 UnauthorizedOperation on every claim | Attach the managed driver policy through IRSA or Pod Identity |
| Using storageClassName "" by accident | The claim ignores the default class and waits for a static PV | Remove the field or name a real class |
| Debugging the pod instead of the claim | Hours spent on scheduler and node settings | Run kubectl describe pvc first |

---

## 10. Interview Questions on This Topic

Storage troubleshooting comes up often in Kubernetes and SRE interviews, usually as "a pod is Pending, walk me through it".

| Question | What a strong answer includes |
|---|---|
| A pod is Pending with unbound PVCs. What do you do? | describe pvc, read events, then class, provisioner and cloud error |
| Static vs dynamic provisioning? | Admin made PVs vs CSI driver creating disks from a StorageClass |
| What does WaitForFirstConsumer do? | Delays provisioning until scheduling so the disk lands in the pod's zone |
| Why can't two pods on different nodes share an EBS volume? | Block storage is ReadWriteOnce; use a file system like EFS for RWX |
| What does storageClassName empty string mean? | No class at all; only static PVs with no class can bind |

#### A weak answer and a strong one

> I would delete the pod and the PVC and create them again, and maybe increase the disk size.

> I run kubectl describe pvc and read the events. No storage class set means the cluster has no default, so I add or name one. Waiting for the external provisioner means the CSI driver is missing, and ProvisioningFailed shows the cloud error, often IAM or quota. On a new EKS cluster I hit both: no default class and no EBS CSI driver. I fixed them and pinned storageClassName in our manifests.

The strong answer follows the events in order and ends with a real fix the candidate can explain in detail.

---

## 11. Try This Today

Reproduce three kinds of Pending claims on a free local cluster in about 30 minutes.

- **Create a cluster:** `kind create cluster --name pvclab`. kind ships a default class called `standard`.
- **Watch WaitForFirstConsumer:** create a 1Gi claim with no pod and run `kubectl describe pvc`. Then add a busybox pod that mounts it and watch it bind.
- **Break the class:** create a claim with `storageClassName: fast-ssd` and read the not found event.
- **Break the static path:** create a claim with `storageClassName: ""` and read the event, then create a matching hostPath PV and watch it bind.
- **Clean up:** `kind delete cluster --name pvclab`.

---

## 12. Key Takeaways

- A PVC binds to a PV either by matching an existing PV or through a CSI driver that creates one.
- kubectl describe pvc and its events tell you exactly why a claim is Pending.
- Missing default classes and missing or unauthorised CSI drivers cause most stuck claims on new clusters.
- WaitForFirstConsumer Pending is normal until a pod uses the claim.
- Static binding needs size, access modes, class, volume mode and claimRef to line up.
- Next up is **Probe Failures**, which explains why liveness, readiness and startup probes fail and how to tune them without hiding real problems.
