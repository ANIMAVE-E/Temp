# Access modes

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-access-modes

Pari was an SRE at an edtech company in Hyderabad that ran its platform on Red Hat OpenShift Service on AWS. Every March the company hosted mock board exams, and students uploaded photos of their handwritten answer sheets through a small service called `uploads`. For a year it had run as a single pod with a 100Gi `gp3-csi` volume, and nobody had thought about it twice.

The night before the biggest mock exam, with 1.2 lakh students expected, Pari scaled `uploads` from 1 replica to 4. One new pod started. Three sat in `ContainerCreating`. For 18 minutes about a third of the uploads timed out while Pari restarted pods, checked quotas and stared at the dashboard. The real answer was in one event line: *Multi-Attach error for volume*. The claim had been created with `ReadWriteOnce`, and the three stuck pods had landed on other nodes. This topic is about that one field.

![Map of this topic. A black header node reads Access modes and points to six parts in a dashed box. The four modes, RWO, ROX, RWX and RWOP. Multi-Attach errors, reading the events. Node or pod, what is really enforced. Picking a mode, Pari's upload fix. Storage support, block versus file. Interview questions, what they really ask.](../images/openshift-access-modes/1796024949110-89529923.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Access Modes Are

> 💡 **In one line**
> 
> An access mode is a field on a PersistentVolume and PersistentVolumeClaim that says how the volume may be mounted: read write by one node, read only by many nodes, read write by many nodes, or read write by exactly one pod.

Access modes do two jobs. First, they are a **matching rule**: a claim only binds to a PV that lists every mode the claim asks for. Second, they describe what the **storage itself can do**. A block disk such as an AWS EBS volume can be attached to one machine at a time. A file system such as Amazon EFS, CephFS or NFS can be mounted by many machines at once. Writing a mode in YAML does not give the disk new powers.

You set access modes in `spec.accessModes`, which is a list. A PV may advertise several modes, but a volume is mounted with only one mode at a time.

---

## 2. The Four Modes

| Mode | Short form in oc output | What it allows | Typical use |
|---|---|---|---|
| ReadWriteOnce | RWO | Read write by pods on a single node | Databases, single replica apps |
| ReadOnlyMany | ROX | Read only by pods on many nodes | Shared reference data, static assets |
| ReadWriteMany | RWX | Read write by pods on many nodes | Shared uploads, CMS media, legacy file shares |
| ReadWriteOncePod | RWOP | Read write by exactly one pod in the whole cluster | Strict single writer workloads |

`ReadWriteOncePod` became stable in Kubernetes 1.29, which OpenShift 4.16 ships. It works only with CSI volumes, and the CSI driver must support it, so check your driver's documentation before relying on it.

---

## 3. Node or Pod: What Is Really Enforced

This is the detail most people get wrong. `ReadWriteOnce` means one **node**, not one pod. If two pods land on the same node, both can mount the same RWO volume and both can write to it. The trouble starts only when a pod lands on a different node, because the disk is already attached to the first one.

![Diagram of a ReadWriteOnce volume. At the top, a black node shows an EBS volume with RWO, attached to node A. A solid arrow goes to node A in yellow, where the volume is attached, and from there to pods 1 and 2, which both mount and write. A dashed arrow goes to node B in grey, where the attach is refused, and from there to pod 3, also grey, stuck in ContainerCreating.](../images/openshift-access-modes/1796024950482-82488045.png)

*ReadWriteOnce limits nodes, not pods. Pods on a second node cannot attach the disk.*

- **RWO:** enforced by the attach and detach controller per node. Pods on the attached node share it freely.
- **RWOP:** enforced per pod. A second pod using the same claim stays Pending, even on the same node.
- **ROX:** the storage is mounted read only on every node.
- **RWX:** many nodes mount it read write at the same time. Your app still has to handle two writers touching one file.

For a read only consumer of any volume, you can also set `readOnly: true` on the claim inside the pod spec. That mounts the volume read only for that pod without changing the PVC.

---

## 4. Which Storage Supports Which Mode

The access modes you can actually use depend on the storage behind the StorageClass. These are the common combinations on OpenShift clusters today.

| Storage | Typical OpenShift class | RWO | ROX | RWX |
|---|---|---|---|---|
| AWS EBS | gp3-csi | Yes | No | No |
| Amazon EFS | efs-sc, created by an admin | Yes | Yes | Yes |
| vSphere disks | thin-csi | Yes | No | Only with vSAN file services |
| Azure Disk | managed-csi | Yes | No | No |
| Azure Files | azurefile-csi | Yes | Yes | Yes |
| OpenShift Data Foundation RBD | ocs-storagecluster-ceph-rbd | Yes | No | Block mode only, for VMs |
| OpenShift Data Foundation CephFS | ocs-storagecluster-cephfs | Yes | Yes | Yes |
| NFS export | Static PVs or an NFS provisioner | Yes | Yes | Yes |

> **Note**
> 
> The rule of thumb: block storage gives you one node at a time, file storage gives you many. If you need RWX for files, you need a file system class.

If a claim asks for a mode the driver cannot provide, dynamic provisioning fails and the PVC stays `Pending` with a `ProvisioningFailed` event saying the requested volume capabilities are not supported.

---

## 5. Asking for a Mode and Checking It

This was the original claim behind Pari's upload service. Nothing about it looks wrong until you scale.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: uploads
  namespace: media
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: gp3-csi
  resources:
    requests:
      storage: 100Gi
```

*An RWO claim on EBS. Fine for one pod, a trap for four.*

```bash
oc get pvc -n media
oc get pvc uploads -n media -o jsonpath='{.spec.accessModes}{"\n"}'
```

*The ACCESS MODES column shows the short form. The jsonpath query prints the full list.*

```plaintext
NAME      STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
uploads   Bound    pvc-3f1c2b9e-8a4d-4c1e-9b7a-2d6e5f0a1c34   100Gi      RWO            gp3-csi        <unset>                 371d
["ReadWriteOnce"]
```

Access modes on a bound claim cannot be edited. To change them you create a new claim and move the data, which is exactly what Pari ended up doing.

---

## 6. Reading a Multi-Attach Error

When pods are stuck in `ContainerCreating`, check which nodes they landed on and then read the events. The output below is from Pari's ROSA cluster in ap-south-1.

```bash
oc get pods -n media -l app=uploads -o wide
oc describe pod uploads-6f8b9c7d5-8hzvt -n media | sed -n '/Events:/,$p'
```

```plaintext
NAME                      READY   STATUS              RESTARTS   AGE   IP            NODE                                         NOMINATED NODE   READINESS GATES
uploads-6f8b9c7d5-2xkqp   1/1     Running             0          41d   10.128.2.17   ip-10-0-52-114.ap-south-1.compute.internal   <none>           <none>
uploads-6f8b9c7d5-q4m7n   1/1     Running             0          6m    10.128.2.44   ip-10-0-52-114.ap-south-1.compute.internal   <none>           <none>
uploads-6f8b9c7d5-8hzvt   0/1     ContainerCreating   0          6m    <none>        ip-10-0-71-9.ap-south-1.compute.internal     <none>           <none>
uploads-6f8b9c7d5-wd2fk   0/1     ContainerCreating   0          6m    <none>        ip-10-0-88-23.ap-south-1.compute.internal    <none>           <none>
Events:
  Type     Reason              Age   From                     Message
  ----     ------              ----  ----                     -------
  Normal   Scheduled           6m    default-scheduler        Successfully assigned media/uploads-6f8b9c7d5-8hzvt to ip-10-0-71-9.ap-south-1.compute.internal
  Warning  FailedAttachVolume  6m    attachdetach-controller  Multi-Attach error for volume "pvc-3f1c2b9e-8a4d-4c1e-9b7a-2d6e5f0a1c34" Volume is already used by pod(s) uploads-6f8b9c7d5-2xkqp, uploads-6f8b9c7d5-q4m7n
```

Notice the pattern. The two running pods share node `ip-10-0-52-114`, exactly as RWO allows. The two stuck pods are on other nodes. The same thing bites single replica Deployments during a rolling update: the new pod lands on another node and waits forever for a disk the old pod still holds. For single replica RWO apps, use `strategy: Recreate` or a StatefulSet.

---

## 7. Pari's Fix, Done Properly

The next morning Pari worked through the problem with the question that should have come first: who writes to this volume? Four upload pods on different nodes all write files. That is a many writer case, so it needs RWX on file storage.

![Decision tree for choosing an access mode. A black header asks who writes to the volume, decided before the claim. Three branches in white: one writer, such as a database with one replica, leads to RWO or RWOP on block storage. Many writers, pods on many nodes, leads to RWX on EFS, CephFS or NFS. Readers only, shared static files, leads to ROX or a readOnly mount without writes. The three answers are yellow.](../images/openshift-access-modes/1796024951437-459728296.png)

*Start from who writes, then pick the mode, then pick storage that supports it.*

1. **Install the AWS EFS CSI Driver Operator** from OperatorHub and create the cluster driver, with the storage admin's help.
2. **Create an EFS file system** in the cluster VPC, with mount targets in each subnet and NFS port 2049 open from the worker nodes.
3. **Create a StorageClass** that uses EFS access points.
4. **Create an RWX claim** and copy the 64 GB of existing uploads into it with a one time job.
5. **Point the Deployment** at the new claim and scale to 4 replicas spread across zones.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: efs-sc
provisioner: efs.csi.aws.com
parameters:
  provisioningMode: efs-ap
  fileSystemId: fs-0b2c4d6e8f1a3c5e7
  directoryPerms: "700"
  basePath: /dynamic_provisioning
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: uploads-shared
  namespace: media
spec:
  accessModes:
    - ReadWriteMany
  storageClassName: efs-sc
  resources:
    requests:
      storage: 100Gi
```

*Each claim gets its own EFS access point. EFS grows on its own, so the size is only there because the field is required.*

```plaintext
NAME             STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
uploads-shared   Bound    pvc-91d0e7a2-5c3b-4f6e-8d1a-7b2c9e4f0a58   100Gi      RWX            efs-sc         <unset>                 12s
```

The order database stayed on `gp3-csi` with `ReadWriteOnce`, inside a single replica StatefulSet, because a database should have one writer and fast block storage.

> 💡 **What changed**
> 
> Pari stopped treating the access mode as a box to fill and started treating it as a design decision. The mode follows from who writes, and the storage class follows from the mode. On exam night two weeks later, 4 upload pods on 3 nodes handled 1.4 lakh uploads with no stuck pods.

---

## 8. Common Myths

**✅ Pros**

- Reality: RWO limits the volume to one node; several pods on that node can share it.
- Reality: the storage decides what is possible; block disks cannot become RWX by editing YAML.
- Reality: RWX lets many writers mount, but the app must still avoid two writers on one file.
- Reality: access modes on a bound claim are fixed; you migrate to a new claim to change them.

**❌ Cons**

- Myth: ReadWriteOnce means only one pod can ever use the volume.
- Myth: any StorageClass gives you RWX if you ask for it in the claim.
- Myth: RWX makes concurrent writes safe automatically.
- Myth: you can edit accessModes on a live PVC when you need to scale.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scaling a Deployment that uses an RWO claim | Pods on other nodes hit Multi-Attach errors | Use RWX file storage or one claim per pod |
| Asking for RWX on gp3-csi or thin-csi | Provisioning fails and the claim stays Pending | Use a file class such as EFS or CephFS |
| RollingUpdate on a single replica RWO app | The new pod waits on a disk the old pod holds | Use strategy Recreate or a StatefulSet |
| Assuming RWO protects data from two pods | Two pods on one node write together | Use RWOP when one pod must be the only writer |
| Restarting pods to fix Multi-Attach | The same error comes back on the next schedule | Read the events and fix the mode or placement |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Name the four access modes. | RWO, ROX, RWX, RWOP with node versus pod scope |
| Can two pods share an RWO volume? | Yes on the same node; on different nodes the attach fails |
| What causes a Multi-Attach error? | An RWO block volume still attached to another node |
| How do you give 4 replicas shared storage? | RWX on a file class like EFS, CephFS or NFS, or object storage |
| When would you use RWOP? | One writer must be guaranteed across the whole cluster, CSI only |

#### A weak answer and a strong one

> ReadWriteOnce means one pod can write and ReadWriteMany means many pods can write.

> Access modes are both a binding rule and a statement about the storage. RWO is per node, so pods on the same node share it, but a pod on another node gets a Multi-Attach error. ROX is read only on many nodes, RWX is read write on many nodes and needs file storage like EFS or CephFS, and RWOP is one pod in the whole cluster for CSI volumes. I once fixed a scale out failure by moving an upload service from an EBS RWO claim to an EFS RWX claim.

---

## 11. Try This Today

Use OpenShift Local or the free Developer Sandbox for Red Hat OpenShift, which gives you projects with persistent storage. It takes about 15 minutes.

- **Check your class:** run `oc get storageclass` and note the provisioner of the default class.
- **Create an RWO claim:** then a Deployment with 2 replicas that mounts it, and run `oc get pods -o wide` to see which nodes they land on.
- **Try RWX:** create a claim with `ReadWriteMany` on the same class and read `oc describe pvc` to see whether it provisions.
- **Write it down:** for each class you can see, note which modes worked.

---

## 12. Key Takeaways

- Access modes are both a matching rule between PVC and PV and a statement of what the storage can do.
- RWO is per node, RWOP is per pod, ROX is read only on many nodes, RWX is read write on many nodes.
- Block storage such as EBS and vSphere disks gives RWO; file storage such as EFS, CephFS and NFS gives RWX.
- A Multi-Attach error means an RWO volume is still attached to another node.
- Choose the mode from who writes, then choose a StorageClass that supports it.
- Next up is **Reclaim policies**, which explains what happens to a PV and its data when the claim is deleted, and when to use Retain or Delete.
