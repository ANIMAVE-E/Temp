# Storage troubleshooting

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-storage-troubleshooting

Rudra was an SRE at a logistics startup in Hyderabad. During the Diwali sale the company was printing shipping labels for about 1.8 lakh parcels a day. The `tracking-api` service wrote every label PDF to a 50 GiB PersistentVolumeClaim on OpenShift running on AWS. At 11:05 PM a developer pushed a small fix, and the rollout started.

The new pod never came up. It sat in `ContainerCreating` while the old pod kept running, and the warehouse team in Medchal started calling. Rudra restarted the pod, then restarted it again, then drained a node that looked busy. That made things worse, because a second app lost its volume too. After 22 minutes Rudra deleted the old pod by chance and the new one started. Nobody could explain why.

The next morning Rudra wrote a rule for the team: storage problems are never random. Every one of them sits at a specific layer, and the events tell you which. This lesson is that rule turned into a method.

![Map of this topic. A black header node says Storage troubleshooting and points to six parts in a dashed box. The four layers, claim, attach, mount and app. PVC stuck Pending, class, binding and quota. Attach errors, Multi-Attach and dead nodes. Mount and permissions, fsGroup, SCC and SELinux. Full disks and Terminating, expand and finalizers. And interview questions, what they really ask.](../images/openshift-storage-troubleshooting/1796024817902-849727173.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Four Layers of a Volume

> 💡 **In one line**
> 
> Storage troubleshooting means finding which of four layers is broken, the claim, the attach, the mount or the app inside the container, by reading events and object status in that order, and fixing only that layer.

Before a pod can write a single byte, four things must happen in order. If any one fails, everything after it waits, and the pod shows the same vague status: `Pending` or `ContainerCreating`.

![The four layers in two rows. Top row: 1, claim, the PVC is bound to a PV. 2, attach, the disk is joined to the node. 3, mount, the kubelet mounts it into the pod, highlighted in yellow. Bottom row: 4, inside the app, permissions and space, highlighted in yellow, then pod Running, the app writes data, shown in black.](../images/openshift-storage-troubleshooting/1796024818688-538499933.png)

*A volume passes four layers before the app can use it. Find the first one that failed.*

| Layer | Who does the work | Where you see failures |
|---|---|---|
| 1. Claim | CSI external provisioner, PV controller | oc describe pvc, events on the PVC |
| 2. Attach | attach detach controller, CSI external attacher | FailedAttachVolume events on the pod, VolumeAttachment objects |
| 3. Mount | kubelet and the CSI node plugin on that node | FailedMount events on the pod, kubelet logs |
| 4. App | your container | Pod logs: permission denied, no space left on device |

Some volumes skip a layer. CephFS and NFS have no attach step, for example. The order still holds.

---

## 2. Start With Events, Every Time

Rudra's first move now is always the same three commands. The outputs below are from an OpenShift 4.18 cluster on AWS; your names will differ.

```bash
oc get pod -n shipping
oc describe pod tracking-api-6d9f7c8b5-k2xvq -n shipping | tail -8
oc get pvc -n shipping
```

```plaintext
NAME                           READY   STATUS              RESTARTS   AGE
tracking-api-6d9f7c8b5-k2xvq   0/1     ContainerCreating   0          9m
tracking-api-7b4c9d6f8-p8wzn   1/1     Running             0          3d

Events:
  Type     Reason              Age   From                     Message
  ----     ------              ----  ----                     -------
  Normal   Scheduled           9m    default-scheduler        Successfully assigned shipping/tracking-api-6d9f7c8b5-k2xvq to ip-10-0-2-41.ap-south-1.compute.internal
  Warning  FailedAttachVolume  9m    attachdetach-controller  Multi-Attach error for volume "pvc-8e2a41c7-5b3d-4f0e-9a6c-2d7e1f9b3c50" Volume is already used by pod(s) tracking-api-7b4c9d6f8-p8wzn

NAME              STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
tracking-labels   Bound    pvc-8e2a41c7-5b3d-4f0e-9a6c-2d7e1f9b3c50   50Gi       RWO            gp3-csi        <unset>                 61d
```

There was the answer all along. The PVC is `Bound`, so layer 1 is fine. The event is `FailedAttachVolume`, so layer 2 is broken. And the message names the exact pod holding the volume.

---

## 3. Layer 1: The PVC Is Stuck Pending

A `Pending` claim means no PV has been bound yet. `oc describe pvc` tells you which of these it is.

| Event message | Cause | Fix |
|---|---|---|
| no persistent volumes available for this claim and no storage class is set | No storageClassName and no default class | Set storageClassName or mark a default class |
| waiting for first consumer to be created before binding | Class uses WaitForFirstConsumer | Normal; it binds when a pod using it is scheduled |
| ProvisioningFailed with an rpc error | The CSI driver or backend refused | Read the provisioner pod logs and the backend health |
| Error at create time: exceeded quota | A ResourceQuota limits requests.storage | Free space in the quota or ask for a bigger quota |

```bash
oc get storageclass
oc describe pvc reports-cache -n shipping | tail -4
```

*The default class carries `(default)` after its name.*

```plaintext
NAME                PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp2-csi             ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   212d
gp3-csi (default)   ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   212d

Events:
  Type    Reason                Age                 From                         Message
  ----    ------                ----                ----                         -------
  Normal  WaitForFirstConsumer  14s (x3 over 40s)   persistentvolume-controller  waiting for first consumer to be created before binding
```

> **Note**
> 
> A Pending PVC with WaitForFirstConsumer is not a bug. On AWS it is how OpenShift makes sure the EBS volume is created in the same availability zone as the node that will run the pod.

---

## 4. Layer 2: Attach Errors

Block volumes like EBS, Azure Disk and Ceph RBD are `ReadWriteOnce`. They can be attached to one node at a time. Two situations break this.

#### A rolling update with an RWO volume

This was Rudra's Diwali night. A Deployment with the default `RollingUpdate` strategy starts the new pod before stopping the old one. If the new pod lands on another node, the volume cannot follow, and the old pod is never removed because the new one never becomes ready. The fix is one line in the Deployment.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking-api
  namespace: shipping
spec:
  replicas: 1
  strategy:
    type: Recreate
  selector:
    matchLabels:
      app: tracking-api
  template:
    metadata:
      labels:
        app: tracking-api
    spec:
      securityContext:
        fsGroupChangePolicy: OnRootMismatch
      containers:
        - name: api
          image: quay.io/example/tracking-api:2.4.1
          ports:
            - containerPort: 8080
          volumeMounts:
            - name: labels
              mountPath: /var/lib/tracking/labels
      volumes:
        - name: labels
          persistentVolumeClaim:
            claimName: tracking-labels
```

*`Recreate` stops the old pod before starting the new one, so the RWO volume is free to move. `OnRootMismatch` is explained in layer 3.*

You accept a few seconds of downtime per rollout. For real zero downtime, the app needs shared storage such as CephFS with `ReadWriteMany`, or it should keep files in object storage instead.

#### A node died with the volume attached

If a node loses power, its VolumeAttachment can stay behind. Check it:

```bash
oc get volumeattachment | grep pvc-8e2a41c7
```

```plaintext
csi-2b7e9c41d08f3a65e1c4b9d70a2f86e3c5d1b4a79e0f2c68d3a1b5e7f9c0d2a4   ebs.csi.aws.com   pvc-8e2a41c7-5b3d-4f0e-9a6c-2d7e1f9b3c50   ip-10-0-1-23.ap-south-1.compute.internal   true       3d
```

If you have confirmed the node is really powered off, add the out of service taint. Kubernetes then deletes the pods on that node and force detaches their volumes, so they can attach elsewhere.

```bash
oc adm taint nodes ip-10-0-1-23.ap-south-1.compute.internal node.kubernetes.io/out-of-service=nodeshutdown:NoExecute
```

> **Note**
> 
> Never add this taint to a node that might still be running. If the old pod is still writing, two nodes could write to one disk and corrupt it. Remove the taint once the node is back or replaced.

---

## 5. Layer 3 and 4: Mount and Permission Problems

If the attach worked but you see `FailedMount`, the kubelet and the CSI node plugin on that node are your suspects. Look at the node plugin pod running on the same node, and at the node itself.

```bash
oc get pods -n openshift-cluster-csi-drivers -o wide | grep ip-10-0-2-41
oc debug node/ip-10-0-2-41.ap-south-1.compute.internal -- chroot /host lsblk
```

If the pod starts but the app logs `Permission denied`, think about OpenShift's security defaults. The `restricted-v2` SCC runs your container as a random high UID, such as 1000680000, and sets a matching `fsGroup` from the namespace range. For block volumes like EBS, the kubelet changes group ownership of the volume to that fsGroup, so writes work. Problems usually come from:

- **Writing outside the volume:** the app writes to a folder baked into the image and owned by root. Mount a volume there or fix the image to be group writable by group 0.
- **NFS and some shared storage:** the kubelet may not change ownership, depending on the driver's `fsGroupPolicy`. Fix permissions on the export instead.
- **Slow pod starts:** with millions of files, changing ownership on every start can take minutes. `fsGroupChangePolicy: OnRootMismatch` skips it when the top folder already matches.

> 💡 **Read the error text literally**
> 
> "Permission denied" is layer 4 and means user and group ownership. "Read-only file system" usually means the volume was mounted read only or the file system hit errors and was remounted. "No space left on device" means the volume is full. Three different messages, three different fixes.

---

## 6. Full Volumes and Claims Stuck Terminating

#### The volume is full

```bash
oc rsh -n shipping deploy/tracking-api df -h /var/lib/tracking/labels
```

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme1n1     49G   49G     0 100% /var/lib/tracking/labels
```

If the class shows `ALLOWVOLUMEEXPANSION true`, grow the claim in place. EBS and ODF RBD expand online while the pod runs.

```bash
oc patch pvc tracking-labels -n shipping -p '{"spec":{"resources":{"requests":{"storage":"100Gi"}}}}'
oc get pvc tracking-labels -n shipping -o jsonpath='{.status.capacity.storage}{"\n"}'
```

```plaintext
persistentvolumeclaim/tracking-labels patched
100Gi
```

You can only grow a PVC, never shrink it. Also fix the cause: old label PDFs should move to object storage after 30 days.

#### The PVC is stuck Terminating

A PVC that is still used by a pod has the `kubernetes.io/pvc-protection` finalizer, so a delete waits. `oc describe pvc` shows the pod in the `Used By` line. Delete or scale down that pod and the claim goes away by itself. Removing the finalizer by hand while a pod still uses the volume is how people lose data.

---

## 7. A Triage Script for the On Call Phone

Rudra keeps this script in the team repo. Given a namespace and a pod, it prints the latest events, every claim the pod uses and where each volume is attached.

```bash
#!/usr/bin/env bash
set -euo pipefail

NS="${1:?usage: triage.sh <namespace> <pod>}"
POD="${2:?usage: triage.sh <namespace> <pod>}"

echo "== Pod events =="
oc get events -n "$NS" --field-selector involvedObject.name="$POD" \
  --sort-by=.lastTimestamp | tail -5

echo "== Claims used by the pod =="
for claim in $(oc get pod "$POD" -n "$NS" \
  -o jsonpath='{.spec.volumes[*].persistentVolumeClaim.claimName}'); do
  oc get pvc "$claim" -n "$NS" --no-headers \
    -o custom-columns=NAME:.metadata.name,STATUS:.status.phase,PV:.spec.volumeName,CLASS:.spec.storageClassName
  pv="$(oc get pvc "$claim" -n "$NS" -o jsonpath='{.spec.volumeName}')"
  if [ -n "$pv" ]; then
    oc get volumeattachment --no-headers \
      -o custom-columns=PV:.spec.source.persistentVolumeName,NODE:.spec.nodeName,ATTACHED:.status.attached |
      awk -v pv="$pv" '$1 == pv'
  fi
done
```

*Prints events, claim status and attachments for one pod. Passes `shellcheck` cleanly.*

```plaintext
== Pod events ==
LAST SEEN   TYPE      REASON               OBJECT                             MESSAGE
9m          Normal    Scheduled            pod/tracking-api-6d9f7c8b5-k2xvq   Successfully assigned shipping/tracking-api-6d9f7c8b5-k2xvq to ip-10-0-2-41.ap-south-1.compute.internal
9m          Warning   FailedAttachVolume   pod/tracking-api-6d9f7c8b5-k2xvq   Multi-Attach error for volume "pvc-8e2a41c7-5b3d-4f0e-9a6c-2d7e1f9b3c50" Volume is already used by pod(s) tracking-api-7b4c9d6f8-p8wzn
== Claims used by the pod ==
tracking-labels   Bound   pvc-8e2a41c7-5b3d-4f0e-9a6c-2d7e1f9b3c50   gp3-csi
pvc-8e2a41c7-5b3d-4f0e-9a6c-2d7e1f9b3c50   ip-10-0-3-17.ap-south-1.compute.internal   true
```

In ten seconds it shows the volume attached to `ip-10-0-3-17` while the new pod waits on `ip-10-0-2-41`. For anything deeper, collect a support bundle with `oc adm must-gather`; ODF has its own must-gather image for Ceph details.

![Decision diagram. A black node says pod stuck or failing, read the events first. A yellow decision asks: which symptom? If the PVC is Pending, check the claim: class, binding mode and quota. If the event is FailedAttachVolume, check attachments with oc get volumeattachment. If the event is FailedMount or the app shows an error, check the node and app: the CSI node pod, fsGroup and df.](../images/openshift-storage-troubleshooting/1796024819472-945985392.png)

*Let the first symptom pick the layer. Do not restart things until you know which one it is.*

---

## 8. Common Myths

**✅ Pros**

- Reality: the events name the layer and often the exact object at fault.
- Reality: a Pending PVC with WaitForFirstConsumer is waiting by design.
- Reality: RWO plus RollingUpdate on more than one node is a design problem, fixed with Recreate or shared storage.
- Reality: finalizers protect your data; remove the user, not the finalizer.

**❌ Cons**

- Myth: storage problems are random, so restarting pods is the fix.
- Myth: every Pending PVC is broken.
- Myth: Multi-Attach errors are a cloud provider bug.
- Myth: a PVC stuck Terminating needs its finalizer removed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting pods before reading events | The real cause hides and new failures appear | Run oc describe on the pod and the PVC first |
| Draining nodes during a storage incident | More volumes have to move and more pods stall | Fix the one layer that is broken |
| RollingUpdate with an RWO volume | New pod waits forever on a Multi-Attach error | Use strategy Recreate or RWX storage |
| Out of service taint on a live node | Two nodes may write the same disk | Confirm the node is powered off first |
| Removing pvc-protection by hand | Volume deleted while a pod still uses it | Delete the pod using the claim |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A pod is stuck in ContainerCreating with a PVC. How do you debug it? | Events first, then PVC status, then VolumeAttachment, then the node and CSI node pod |
| What causes a Multi-Attach error? | An RWO volume still attached to another node, often RollingUpdate or a dead node |
| Why is a PVC Pending? | No class, WaitForFirstConsumer, provisioner failure or quota, read from oc describe pvc |
| Permission denied on a volume in OpenShift? | Random UID from restricted-v2, fsGroup, driver fsGroupPolicy, writing outside the mount |
| How do you grow a full PVC? | allowVolumeExpansion on the class, patch the request, grow only, online for most CSI drivers |

#### A weak answer and a strong one

> I would delete the pod and if that does not work I would recreate the PVC.

> I read the pod events first. A Pending PVC is layer one, so I check the class, binding mode and quota. FailedAttachVolume is layer two, so I check VolumeAttachments and which pod holds the volume. FailedMount points at the node and the CSI node plugin, and app errors like permission denied point at fsGroup and the SCC. Once a rollout hit Multi-Attach on an RWO volume, and switching the Deployment to Recreate fixed it for good.

The strong answer is a method, names real objects and never destroys data on a guess.

---

## 11. Try This Today

Break storage on purpose on a free local cluster and fix it.

1. Install OpenShift Local (CRC) or kind on your laptop.
2. Create a PVC with `storageClassName: does-not-exist`. Read the events in `oc describe pvc`, then fix the class name.
3. Create a ResourceQuota with `requests.storage: 1Gi` and try a 2Gi PVC. Read the quota error.
4. Run a pod as a non root user that writes to `/data` on a volume, then remove the `fsGroup` and watch what changes.
5. Write a small Deployment with an RWO PVC and switch its strategy between RollingUpdate and Recreate.

---

## 12. Key Takeaways

At the next sale Rudra's team pushed five rollouts of `tracking-api` in one night. Each took about 20 seconds of downtime with `Recreate`, and when a node did fail, the triage script pointed at the stale attachment in under a minute.

- Every volume passes four layers: claim, attach, mount and app. Find the first one that failed.
- Events on the pod and the PVC tell you the layer, so read them before restarting anything.
- Pending PVCs come from the class, the binding mode, the provisioner or a quota.
- Multi-Attach errors mean an RWO volume is still on another node; use Recreate and the out of service taint carefully.
- Permission errors on OpenShift come down to the random UID, fsGroup and the driver's fsGroupPolicy.
- Next up is **OpenShift security model**, which explains the layers that decide what users and pods are allowed to do, from authentication and RBAC to SCCs and SELinux.
