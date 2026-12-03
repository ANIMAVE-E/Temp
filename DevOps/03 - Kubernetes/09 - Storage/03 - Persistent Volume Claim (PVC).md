# Persistent Volume Claim (PVC)

*Kubernetes › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-persistent-volume-claim-pvc

Aarav was a backend developer at a logistics company in Chennai that handled last mile deliveries for online shops. Delivery partners took a photo at every doorstep as proof of delivery, and Aarav's new photo service would store those images on shared storage so four replicas could read and write them. The company ran Kubernetes on six servers in its own data centre, and the platform team kept a few NFS backed volumes ready for teams to use.

The release was planned for 7 PM on a Friday. Aarav applied the manifests, and the four Pods sat in *Pending*. Thirty minutes later they were still Pending. By 9 PM about 3,200 photos were queued on riders' phones, the app was warning them that uploads had failed, and Aarav was scrolling through YAML with no idea what Kubernetes wanted. Nothing had crashed. The storage request simply had not been answered.

The request Aarav had written was a **PersistentVolumeClaim**, and once you know how claims are matched, a Pending claim usually takes five minutes to explain.

![Map of this topic. At the top is a black header node, Persistent Volume Claim (PVC), pointing to a dashed box with six parts: what a PVC is, a request for storage. Using it in Pods, claimName and mounts. Writing a claim, size, mode and class. Debugging Pending, Aarav's Friday release. How binding works, the matching rules. And interview questions, what they really ask.](../images/kubernetes-persistent-volume-claim-pvc/1796028842492-24674660.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a PVC Actually Is

> 💡 **In one line**
> 
> A PersistentVolumeClaim (PVC) is a namespaced request for storage, stating a size, an access mode and optionally a StorageClass, which Kubernetes satisfies by binding it to exactly one PersistentVolume that Pods can then mount by the claim's name.

If a PV is a disk sitting on the shelf, a PVC is the order slip. The app team writes what it needs, and Kubernetes finds or creates a matching PV. The app never needs to know whether the storage is NFS in Chennai, an EBS volume in Mumbai or an Azure managed disk. It only knows the claim name.

Claims live in a namespace, just like the Deployments that use them. A Pod can only use a claim from its own namespace, and once a claim is bound, no other claim can use that PV until it is released.

---

## 2. PV and PVC Side by Side

|  | PersistentVolume (PV) | PersistentVolumeClaim (PVC) |
|---|---|---|
| Who usually creates it | Platform team or a provisioner | App team, in its own manifests |
| Scope | Cluster wide | One namespace |
| Describes | Real storage and its capacity | What the app needs |
| Size field | spec.capacity.storage | spec.resources.requests.storage |
| Used by Pods | Never directly | Through persistentVolumeClaim.claimName |
| Typical life | Can outlive many claims with Retain | Lives as long as the app needs data |

This split is the reason the same Helm chart can run on a laptop, on EKS and on an on premises cluster. Only the PVs or the StorageClass change. The claim stays the same.

---

## 3. Writing a Claim

Here is the claim Aarav applied for the photo service.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: pod-photos
  namespace: delivery
spec:
  accessModes:
    - ReadWriteMany
  volumeMode: Filesystem
  storageClassName: ""
  resources:
    requests:
      storage: 100Gi
  selector:
    matchLabels:
      team: delivery
```

*A claim for 100Gi of shared storage from the platform team's pre created volumes.*

- **accessModes:** `ReadWriteMany` because four replicas on different nodes must write photos at the same time.
- **volumeMode:** `Filesystem` is the default and gives the Pod a mounted folder.
- **storageClassName:** the empty string `""` means "only bind to pre created PVs with no class, never provision". Leaving the field out entirely means "use the default StorageClass if there is one", which is a very different request.
- **resources.requests.storage:** the minimum size. A bigger PV can satisfy it, a smaller one never can.
- **selector:** optional. Only PVs carrying these labels are considered.

```bash
kubectl apply -f pod-photos-pvc.yaml
kubectl get pvc -n delivery
```

On Aarav's cluster the output looked like this. The STORAGECLASS column is blank because the class is the empty string.

```plaintext
persistentvolumeclaim/pod-photos created
NAME         STATUS    VOLUME   CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
pod-photos   Pending                                                     <unset>                 5s
```

---

## 4. How Binding Decides

The PV controller inside kube-controller-manager watches every unbound claim and walks through the same checks each time.

![A top to bottom decision. A new PVC with size, mode, class and selector leads to the question, matching PV free, highlighted in yellow, which checks class, mode, size and labels. If yes, the claim is Bound, shown in black, to the smallest PV that fits. If no, the next step checks the class. When the class has a provisioner, a new PV is created. When there is no provisioner, shown in grey, the claim stays Pending.](../images/kubernetes-persistent-volume-claim-pvc/1796028843199-674306383.png)

*Static matching is tried first. Dynamic provisioning only happens when the class can create volumes.*

- **Class:** the PV's `storageClassName` must equal the claim's, including the empty string case.
- **Access mode:** the PV must offer every mode the claim asks for.
- **Size:** the PV's capacity must be at least the requested size. Among candidates, the smallest one wins.
- **Volume mode:** Filesystem claims only bind to Filesystem PVs, Block to Block.
- **Selector and volumeName:** a selector limits candidates by label; `volumeName` asks for one exact PV.

> **Note**
> 
> A bound claim reports the PV's full capacity. Ask for 100Gi, bind to a 150Gi PV, and `kubectl get pvc` shows 150Gi. The extra 50Gi is not available to anyone else.

---

## 5. Using the Claim in a Pod

Pods refer to the claim by name under `volumes`, then mount it like any other volume.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: photo-service
  namespace: delivery
spec:
  replicas: 4
  selector:
    matchLabels:
      app: photo-service
  template:
    metadata:
      labels:
        app: photo-service
    spec:
      containers:
        - name: api
          image: registry.example.com/delivery/photo-service:2.3.1
          ports:
            - containerPort: 8080
          volumeMounts:
            - name: photos
              mountPath: /srv/photos
      volumes:
        - name: photos
          persistentVolumeClaim:
            claimName: pod-photos
```

*All four replicas mount the same RWX claim at /srv/photos.*

This works only because the claim is ReadWriteMany. With an RWO claim, replicas scheduled on other nodes would fail to start because the volume cannot attach to a second node. For databases, where each replica needs its own disk, a StatefulSet uses `volumeClaimTemplates` to create one claim per Pod, such as `data-postgres-0` and `data-postgres-1`.

---

## 6. Debugging a Pending Claim: Aarav's Fix

A senior platform engineer, Divya, joined the call at 9:15 PM and went through the same order every time.

![Two rows. Top row from left to right: kubectl get pvc shows the status is Pending. Then describe pvc to read the events, highlighted in yellow. Then kubectl get pv to list free volumes. An arrow goes down to the second row: compare class, mode and size, highlighted in yellow. Then fix one side, a new PV or a new claim. Then Bound, shown in black, and the Pods start.](../images/kubernetes-persistent-volume-claim-pvc/1796028843834-244312117.png)

*Pending is never random. The events and the PV list always explain it.*

```bash
kubectl describe pvc pod-photos -n delivery | tail -4
kubectl get pv
```

```plaintext
Events:
  Type    Reason         Age                 From                         Message
  ----    ------         ----                ----                         -------
  Normal  FailedBinding  12s (x481 over 2h)  persistentvolume-controller  no persistent volumes available for this claim and no storage class is set
NAME             CAPACITY   ACCESS MODES   RECLAIM POLICY   STATUS      CLAIM   STORAGECLASS   VOLUMEATTRIBUTESCLASS   REASON   AGE
shared-nfs-01    50Gi       RWX            Retain           Available                          <unset>                          41d
shared-nfs-02    50Gi       RWX            Retain           Available                          <unset>                          41d
reports-disk     200Gi      RWO            Retain           Available                          <unset>                          12d
```

The answer was in front of them. The RWX volumes were too small, and the only big volume was RWO. No single PV matched both size and mode, and with no class there was nothing to provision. The Pods' own events said the same thing in scheduler language: *pod has unbound immediate PersistentVolumeClaims*.

1. **Read the claim:** 100Gi, RWX, class empty, label `team: delivery`.
2. **Read the supply:** nothing free was both RWX and at least 100Gi, and none carried that label.
3. **Fix the supply:** Divya exported a new folder on the NFS server and created a 150Gi RWX PV labelled `team: delivery`.
4. **Watch it bind:** within seconds the claim turned Bound and the four Pods started.
5. **Flush the queue:** riders' phones retried, and all 3,200 photos landed by 10:05 PM.

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: photos-nfs-pv
  labels:
    team: delivery
spec:
  capacity:
    storage: 150Gi
  accessModes:
    - ReadWriteMany
  persistentVolumeReclaimPolicy: Retain
  storageClassName: ""
  mountOptions:
    - nfsvers=4.1
  nfs:
    server: 10.20.0.15
    path: /exports/delivery-photos
```

*The PV that finally matched Aarav's claim.*

```plaintext
NAME         STATUS   VOLUME          CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
pod-photos   Bound    photos-nfs-pv   150Gi      RWX                           <unset>                 3h
```

> 💡 **The lesson Aarav kept**
> 
> A Pending claim is a conversation between supply and demand. Read the claim, read the free PVs, and compare four things: class, access mode, size and labels. Since that night Aarav checks `kubectl get pv` before writing any static claim.

---

## 7. Resizing and Deleting Claims

A claim can grow if its StorageClass has `allowVolumeExpansion: true` and the driver supports it, which is common for cloud disks and rare for static NFS PVs. You edit the requested size and the driver expands the disk and usually the filesystem, often without restarting the Pod.

```bash
kubectl patch pvc data-postgres-0 -n payments -p '{"spec":{"resources":{"requests":{"storage":"80Gi"}}}}'
```

- **No shrinking:** Kubernetes rejects a smaller size. To shrink, copy the data to a new smaller claim.
- **Protection:** a claim used by a running Pod has the `kubernetes.io/pvc-protection` finalizer, so deleting it leaves it in Terminating until the Pod is gone.
- **What deletion does:** the PV becomes Released, and its reclaim policy decides whether the disk is kept or deleted.

---

## 8. Common Myths

**✅ Pros**

- Reality: an empty class and a missing class mean different things, and the difference decides between static and dynamic.
- Reality: a claim binds to the smallest PV that fits, which can be larger than requested.
- Reality: Pods can only mount claims from their own namespace.
- Reality: claims can grow when the class allows expansion, but never shrink.

**❌ Cons**

- Myth: storageClassName: "" and leaving the field out do the same thing.
- Myth: the bound volume is always exactly the size you asked for.
- Myth: any Pod in the cluster can mount any claim.
- Myth: you can shrink a claim by lowering the requested size.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Asking for RWX on a block disk class | The claim never binds or the provisioner fails | Use NFS, EFS or Azure Files for RWX |
| Omitting the class when meaning static | The default class provisions a new empty disk | Set storageClassName: "" for static binding |
| Sharing an RWO claim across replicas | Replicas on other nodes fail to attach | Use RWX or a StatefulSet with templates |
| Deleting a claim to fix it | With Delete policy the data goes too | Check the reclaim policy first |
| Only reading Pod events | The real reason is hidden | Run kubectl describe pvc and read its events |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a PVC and why not mount a PV directly? | Namespaced request, decouples apps from storage details |
| How does Kubernetes choose a PV for a claim? | Class, access mode, size, volume mode, selector, smallest fit |
| A PVC is Pending. How do you debug it? | describe pvc events, kubectl get pv, compare, check the class |
| Empty class versus no class field? | Empty means static only; missing means default class |
| Can you resize a PVC? | Grow with allowVolumeExpansion, never shrink |

#### A weak answer and a strong one

> A PVC is used to get storage for a Pod. If it is Pending I would delete it and create it again.

> A PVC is a namespaced request for size, access mode and class. The PV controller binds it to the smallest matching PV, or a StorageClass provisions one. When a claim is Pending I read its events with kubectl describe pvc, list free PVs, and compare class, mode, size and labels. Last quarter an RWX claim stayed Pending because every free RWX volume was too small; adding a larger NFS PV fixed it in minutes.

The strong answer explains matching, gives a repeatable debugging order and ends with a real case. Deleting and recreating a claim fixes nothing when no PV matches.

---

## 11. Try This Today

A free kind cluster on your laptop comes with a default StorageClass called `standard`, so you can watch both static ideas and dynamic binding in about 15 minutes.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: lab-claim
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
```

*No storageClassName here, so the default class is used.*

- **Create a cluster:** `kind create cluster --name pvc-lab`, then apply the claim above.
- **Watch it wait:** `kubectl get pvc` shows Pending, and `kubectl describe pvc lab-claim` says it is waiting for the first consumer.
- **Add a Pod:** run a busybox Pod that mounts `lab-claim` and watch the claim turn Bound.
- **Break it on purpose:** create a second claim with `storageClassName: ""` and 1Gi, read its FailedBinding event, then create a matching hostPath PV and watch it bind.

---

## 12. Key Takeaways

- A PVC is a namespaced request for storage; Pods mount claims, never PVs.
- Binding matches class, access mode, size, volume mode and labels, and picks the smallest PV that fits.
- storageClassName: "" means static only, while leaving it out means the default class.
- For a Pending claim, read kubectl describe pvc events and compare them with kubectl get pv.
- Claims can grow when the class allows expansion, cannot shrink, and are protected while in use.
- Next up is **StorageClass**, which explains how a cluster describes its kinds of storage so claims can get new volumes automatically.
