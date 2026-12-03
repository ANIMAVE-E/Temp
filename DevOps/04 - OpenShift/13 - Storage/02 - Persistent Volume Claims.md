# Persistent Volume Claims

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-persistent-volume-claims

Avni was the only platform engineer at a logistics startup in Hyderabad that billed about 600 transporters every day. The team moved its invoice renderer, a small Java service that wrote roughly 4,000 PDF invoices a day, from an old VM to OpenShift on AWS. The developers kept writing PDFs to `/var/invoices` inside the container, exactly as they had on the VM. Everything looked fine for nine days.

On the tenth day a routine cluster update drained the worker node, the pod restarted on another node, and the 2,300 invoices generated since morning were simply gone. The accounts team spent the evening regenerating them by hand from database rows. Avni quickly wrote a claim for storage, asked for `ReadWriteMany` "just to be safe", and watched it sit in `Pending` for two hours while the service stayed half broken. This lesson is about getting that claim right the first time.

![Map of this topic. A black header node says Persistent Volume Claims and points to a dashed box of six parts. A request for storage, with size, mode and class, in yellow. Mounting it in a pod, with claimName and oc set volume, in yellow. Anatomy of the YAML, every field explained. Resize, protect, limit, covering expansion and quotas. How binding works, from Pending to Bound. And Avni's lost invoices, 2,300 PDFs gone, in grey.](../images/openshift-persistent-volume-claims/1796024684727-957452298.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Persistent Volume Claim Is

> 💡 **In one line**
> 
> A PersistentVolumeClaim (PVC) is a namespaced request for storage that says how much space you need, how it will be accessed and which StorageClass should supply it, and OpenShift answers it by binding the claim to exactly one PersistentVolume that your pods can then mount.

In the previous topic you met the **PersistentVolume** (PV), a cluster wide object that represents a real piece of storage such as an Amazon EBS volume, an Azure Disk or a Ceph RBD image. A PVC is the other half of the deal. The PV is the supply, the PVC is the demand, and the binding between them is one to one.

The split exists so that people with different jobs do not step on each other. A developer writes "I need 20 GiB that one node can write to" in their own project. The cluster admin, or more often a CSI driver, decides which disk in which zone actually provides it. The developer never needs a cloud console login, and the pod spec never mentions a disk ID.

> Pods do not ask for disks. Pods ask for claims, and claims ask for disks.

---

## 2. PV, PVC and Pod: Who Owns What

| Object | Scope | Usually created by | What it describes |
|---|---|---|---|
| PersistentVolume | Cluster wide | CSI driver (dynamic) or admin (static) | The real storage: driver, volume handle, capacity, reclaim policy |
| PersistentVolumeClaim | One namespace | Developer or Helm chart or Operator | The request: size, access mode, volume mode, StorageClass |
| StorageClass | Cluster wide | Cluster admin or installer | How to create volumes: provisioner, parameters, binding mode |
| Pod volume | Inside a pod spec | Developer | Which claim to mount and at which path |

On a fresh OpenShift cluster on AWS you already have StorageClasses such as `gp3-csi` (the default) and `gp2-csi`, backed by the AWS EBS CSI driver. With OpenShift Data Foundation you also get classes like `ocs-storagecluster-ceph-rbd` for block and `ocs-storagecluster-cephfs` for shared file storage. Run `oc get storageclass` to see what your cluster offers before writing any claim.

---

## 3. Anatomy of a PVC

Here is the claim Avni should have written on day one.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: invoice-files
  namespace: billing-prod
  labels:
    app: invoice-renderer
spec:
  accessModes:
    - ReadWriteOnce
  volumeMode: Filesystem
  resources:
    requests:
      storage: 20Gi
  storageClassName: gp3-csi
```

*A 20 GiB claim that one node at a time can read and write, served by the gp3-csi class.*

- **accessModes:** how the volume may be mounted. `ReadWriteOnce` (RWO) means one node can mount it read write. `ReadWriteMany` (RWX) means many nodes at once. `ReadOnlyMany` (ROX) means many nodes, read only. `ReadWriteOncePod` (RWOP) restricts it to a single pod in the whole cluster.
- **volumeMode:** `Filesystem` (the default) gives the pod a formatted, mounted directory. `Block` hands over a raw device, which some databases and VM disks want.
- **resources.requests.storage:** the minimum size. A dynamic provisioner creates at least this much, sometimes rounded up to what the backend supports.
- **storageClassName:** which class should satisfy the claim. Leave it out and the default class is used. Set it to an empty string `""` and the claim only binds to existing PVs that have no class, which is how static provisioning works.
- **selector and volumeName:** optional fields that pin the claim to a specific pre created PV. You will use them in static provisioning.
- **dataSource:** optional field to start the new volume as a copy of a snapshot or another PVC, covered later in this module.

> **Note**
> 
> The access mode is a promise the storage must be able to keep. Amazon EBS and Azure Disk are block devices attached to one node at a time, so their CSI drivers only support RWO and RWOP for normal file system volumes. Asking for RWX on gp3-csi is exactly what kept Avni's claim Pending.

---

## 4. How a Claim Gets Bound

When you apply a claim, the PV controller in the control plane tries to find a PV that matches. With dynamic provisioning there usually is none yet, so it asks the provisioner named in the StorageClass to create one.

![Binding flow in two rows, read left to right. Top row: a PVC is created, invoice-files, 20Gi, RWO, in yellow. The StorageClass gp3-csi uses WaitForFirstConsumer. A pod is scheduled onto a node in ap-south-1b. Bottom row: the EBS CSI driver creates a gp3 volume. A PV named pvc-7c1e and so on is bound one to one with the claim, in yellow. Finally the claim is bound and mounted at /var/invoices, in black.](../images/openshift-persistent-volume-claims/1796024685920-975645595.png)

*With WaitForFirstConsumer, the disk is created only after the scheduler picks a node, so it lands in the right availability zone.*

The `gp3-csi` class uses `volumeBindingMode: WaitForFirstConsumer`. That is why a brand new claim with no pod stays `Pending`, and that is normal. An EBS volume lives in one availability zone, so the driver waits until the scheduler has chosen a node and then creates the disk in that node's zone. Classes with `Immediate` binding create the volume as soon as the claim appears.

A claim moves through three phases: **Pending** (not bound yet), **Bound** (tied to one PV) and **Lost** (its PV disappeared, which is rare and serious).

---

## 5. Mounting the Claim in a Deployment

A claim does nothing until a pod mounts it. The pod refers to the claim by name, never to the PV.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: invoice-renderer
  namespace: billing-prod
spec:
  replicas: 1
  strategy:
    type: Recreate
  selector:
    matchLabels:
      app: invoice-renderer
  template:
    metadata:
      labels:
        app: invoice-renderer
    spec:
      containers:
        - name: renderer
          image: quay.io/example/invoice-renderer:2.4.1
          ports:
            - containerPort: 8080
          volumeMounts:
            - name: invoices
              mountPath: /var/invoices
      volumes:
        - name: invoices
          persistentVolumeClaim:
            claimName: invoice-files
```

*The volumes section points at the claim, and volumeMounts decides where it appears inside the container.*

Notice `strategy: Recreate`. With the default `RollingUpdate`, a new pod starts before the old one stops. If the scheduler places it on a different node, the RWO volume is still attached to the old node, and the new pod waits with a `Multi-Attach error`. Recreate stops the old pod first, so the disk can move cleanly.

#### The quick way with oc

```bash
oc set volume deployment/invoice-renderer -n billing-prod \
  --add --name=invoices --type=pvc \
  --claim-name=invoice-files --claim-size=20Gi \
  --claim-mode=rwo --claim-class=gp3-csi \
  --mount-path=/var/invoices
```

*If the claim does not exist yet, oc set volume creates it with the given size, mode and class, then patches the Deployment.*

This triggers a new rollout. It is handy for experiments, but for production keep the claim as YAML in Git so it is reviewed and repeatable.

---

## 6. Checking a Claim

```bash
oc get pvc -n billing-prod
oc describe pvc invoice-files -n billing-prod | tail -6
```

On an OpenShift 4.18 cluster on AWS, right after the pod started, the output looks like this; names, IDs and ages will differ.

```plaintext
NAME            STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
invoice-files   Bound    pvc-7c1e2b9a-41d6-4f0e-9a3c-5d2e8f61b0a4   20Gi       RWO            gp3-csi        <unset>                 3m

Events:
  Type    Reason                 Age   From                                                                 Message
  ----    ------                 ----  ----                                                                 -------
  Normal  WaitForFirstConsumer   3m    persistentvolume-controller                                          waiting for first consumer to be created before binding
  Normal  Provisioning           2m    ebs.csi.aws.com_aws-ebs-csi-driver-controller-6d9f7c8b5-k2xqp_1f0e   External provisioner is provisioning volume for claim "billing-prod/invoice-files"
  Normal  ProvisioningSucceeded  2m    ebs.csi.aws.com_aws-ebs-csi-driver-controller-6d9f7c8b5-k2xqp_1f0e   Successfully provisioned volume pvc-7c1e2b9a-41d6-4f0e-9a3c-5d2e8f61b0a4
```

When a claim is stuck, the Events section almost always names the reason. This small script prints every claim that is not Bound plus the last few storage related events in a project.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:-billing-prod}"

echo "Claims that are not Bound in ${ns}:"
oc get pvc -n "$ns" --no-headers | awk '$2 != "Bound" {print "  " $1 " is " $2}'

echo "Recent storage events in ${ns}:"
oc get events -n "$ns" --sort-by=.lastTimestamp \
  | grep -E 'ProvisioningFailed|FailedBinding|FailedAttachVolume|FailedMount' \
  | tail -5 || echo "  none"
```

*Run it as ./pvc-check.sh billing-prod. It only reads, it never changes anything.*

![Decision flow for a PVC stuck in Pending. A black node says PVC stuck Pending, run oc describe pvc. It leads to Read the Events, where the reason tells the story. Three branches follow. WaitForFirstConsumer, no pod uses it yet, leads to Deploy the pod and binding then happens. ProvisioningFailed, mode or size not supported, in yellow, leads to Fix the request, RWO on EBS or a RWX class. FailedBinding, no class and no matching PV, leads to Set storageClassName or create a matching PV.](../images/openshift-persistent-volume-claims/1796024687029-394954969.png)

*Three event reasons explain almost every Pending claim.*

---

## 7. Resizing, Protection and Quotas

#### Growing a claim

If the StorageClass has `allowVolumeExpansion: true`, as `gp3-csi` does, you can grow a claim by raising its request. You can never shrink one.

```bash
oc patch pvc invoice-files -n billing-prod \
  --type=merge -p '{"spec":{"resources":{"requests":{"storage":"50Gi"}}}}'
oc get pvc invoice-files -n billing-prod -o jsonpath='{.status.capacity.storage}{"\n"}'
```

```plaintext
persistentvolumeclaim/invoice-files patched
50Gi
```

The CSI driver resizes the EBS volume and the kubelet grows the file system online. If a claim shows a `FileSystemResizePending` condition, the last step finishes when a pod mounts it again.

#### Protection from accidental delete

Every claim carries the `kubernetes.io/pvc-protection` finalizer. If you delete a claim that a running pod still uses, it shows `Terminating` and waits until the pod is gone. That saves you from pulling a disk out from under a live database. Remember, though, that dynamically provisioned volumes usually have reclaim policy `Delete`, so once the claim really goes, the cloud disk goes with it.

#### Limiting storage per project

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: storage-limits
  namespace: billing-prod
spec:
  hard:
    persistentvolumeclaims: "10"
    requests.storage: 200Gi
    gp3-csi.storageclass.storage.k8s.io/requests.storage: 150Gi
```

*A quota caps the number of claims, the total requested storage and the storage from one particular class.*

---

## 8. Avni's Fix, Done Properly

1. **Read the event:** `oc describe pvc invoice-files` showed `ProvisioningFailed` because the EBS driver only supports ReadWriteOnce.
2. **Ask what the app really needs:** one renderer pod writes the files, so RWO is enough. RWX would need a shared file backend like CephFS or Amazon EFS.
3. **Recreate the claim:** delete the Pending claim and apply the 20Gi RWO claim on gp3-csi from Git.
4. **Mount it:** add the volume at `/var/invoices` and switch the Deployment to the Recreate strategy.
5. **Prove it survives:** generate a test invoice, delete the pod, and check the file is still there in the new pod.
6. **Guard the project:** add a ResourceQuota so a typo like 2000Gi cannot create a huge bill.

```bash
oc delete pod -n billing-prod -l app=invoice-renderer
oc rollout status deployment/invoice-renderer -n billing-prod
oc exec -n billing-prod deploy/invoice-renderer -- ls /var/invoices | wc -l
```

```plaintext
pod "invoice-renderer-7b8c9d6f4-q4zt9" deleted
deployment "invoice-renderer" successfully rolled out
2318
```

> 💡 **What changed**
> 
> Avni stopped treating the container file system as storage. The data now lives on an EBS volume that OpenShift tracks through a claim, so pod restarts, node drains and cluster updates no longer touch the invoices. The same 2,318 files were still there after every test restart.

---

## 9. Common Myths

**✅ Pros**

- Reality: a claim is just a request; the PV is the storage and the CSI driver creates it.
- Reality: Pending with WaitForFirstConsumer is normal until a pod uses the claim.
- Reality: RWX needs a shared file backend; block disks like EBS are RWO only.
- Reality: with reclaim policy Delete, deleting the claim deletes the cloud disk and its data.

**❌ Cons**

- Myth: a PVC is a disk you can log in to.
- Myth: a Pending claim always means something is broken.
- Myth: you can ask any StorageClass for ReadWriteMany.
- Myth: deleting a claim is safe because the data stays on the disk.

---

## 10. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing files inside the container | Data vanishes on every restart or node drain | Mount a PVC at the path the app writes to |
| Asking for RWX on gp3-csi | Claim stays Pending with ProvisioningFailed | Use RWO, or a CephFS or EFS class for shared data |
| RollingUpdate with an RWO claim | New pod hits Multi-Attach error on another node | Use the Recreate strategy for single writer apps |
| Scaling a Deployment with one RWO claim | Extra replicas cannot mount it | Use a StatefulSet with volumeClaimTemplates |
| Deleting the claim to fix a pod | Reclaim policy Delete wipes the disk | Fix the pod; back up or snapshot before any delete |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between a PV and a PVC? | PV is cluster wide real storage, PVC is a namespaced request, one to one binding |
| Explain the access modes. | RWO, ROX, RWX, RWOP, and that the backend decides which are possible |
| Why is my new PVC Pending? | WaitForFirstConsumer, unsupported mode, missing class, read the Events |
| What happens to data when you delete a PVC? | Depends on reclaim policy: Delete removes the disk, Retain keeps the PV |
| How do you grow a PVC? | allowVolumeExpansion on the class, raise the request, no shrinking |

#### A weak answer and a strong one

> A PVC is a volume that you attach to a pod so data is saved.

> A PVC is a namespaced request for storage with a size, access mode and StorageClass. The control plane binds it one to one to a PV, which the CSI driver usually creates on demand. The pod only references the claim name. On AWS the gp3-csi class is RWO and waits for the first consumer so the EBS disk lands in the pod's zone. I once fixed a claim stuck Pending because someone asked for RWX on EBS; the Events showed ProvisioningFailed and switching to RWO solved it.

The strong answer separates request from storage, names real fields, knows why Pending happens and ends with a real debugging story.

---

## 12. Try This Today and Key Takeaways

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local on your laptop. In about 20 minutes:

- **Look around:** run `oc get storageclass` and note the default class and its binding mode.
- **Create a claim:** apply a 1Gi RWO claim without a pod and see whether it stays Pending, then read `oc describe pvc`.
- **Use it:** run `oc set volume` on a small Deployment, write a file into the mount, delete the pod and check the file survives.
- **Break it on purpose:** create a second claim asking for ReadWriteMany and read the event that explains the result.

#### Key Takeaways

- A PVC is a namespaced request for storage; a PV is the real storage, and the two bind one to one.
- Size, access mode, volume mode and StorageClass are the four choices that matter in every claim.
- Pending with WaitForFirstConsumer is normal; ProvisioningFailed and FailedBinding need a fix, and the Events tell you which.
- Single writer apps with RWO claims should use the Recreate strategy; growing a claim works only if the class allows expansion.
- With reclaim policy Delete, deleting the claim deletes the data, so treat claims like databases.
- Next up is **Storage Classes**, which shows how provisioners, parameters, binding modes and the default class decide what kind of disk every claim receives.
