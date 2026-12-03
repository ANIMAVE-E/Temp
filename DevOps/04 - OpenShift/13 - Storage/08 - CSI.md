# CSI

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-csi

Riya was a platform engineer at a logistics company in Pune that ran its delivery tracking on OpenShift 4.16, installed on AWS in the Mumbai region. The tracking database was a PostgreSQL StatefulSet with a 200 GB gp3 volume. At 11:05 PM on a Thursday, one worker node stopped responding. OpenShift marked it NotReady, and after a few minutes the database pod was recreated on a healthy node. Then it sat there in `ContainerCreating`.

For 38 minutes, delivery updates from about 1,200 riders queued up in the app and the support line filled with calls. Riya deleted the pod twice, which changed nothing. The event said `Multi-Attach error for volume`, and Riya had no idea who was holding the disk or who was supposed to let go. The answer sat in a part of OpenShift Riya had never looked at: the CSI driver, its controller pod and an object called a VolumeAttachment. This lesson walks through that machinery so the next stuck volume takes minutes, not most of an hour.

![Map of this topic. A black header node labelled CSI points to six parts. What CSI is, one plug for all storage. Why not in tree, drivers left the Kubernetes core. Inside a driver, controller, node and sidecars. CSI in OpenShift, operator managed drivers. Riya's stuck disk, a 38 minute Multi-Attach. And interview questions, what they really ask.](../images/openshift-csi/1796024582562-445366983.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CSI Actually Is

> 💡 **In one line**
> 
> The Container Storage Interface (CSI) is a standard gRPC API that lets any storage vendor write one driver which OpenShift and Kubernetes call to create, attach, mount, resize, snapshot and delete volumes, without the storage code living inside Kubernetes itself.

Think of CSI as a universal power socket. OpenShift does not need to know how Amazon EBS, VMware vSphere, NetApp ONTAP or Ceph work inside. It only knows how to ask a CSI driver a fixed set of questions: create a volume of 200 GB, attach it to node X, mount it at this path. Each vendor answers those questions for its own storage.

> You never call a CSI driver yourself. You create a PVC, and Kubernetes components call the driver for you.

---

## 2. Why CSI Replaced the Old In Tree Drivers

Before CSI, storage plugins such as `kubernetes.io/aws-ebs` lived inside the Kubernetes source code. These were called **in tree** drivers. Every bug fix for one cloud's disks had to wait for a full Kubernetes release.

| Point | In tree plugins | CSI drivers |
|---|---|---|
| Where the code lives | Inside Kubernetes itself | In a separate driver image from the vendor |
| How fixes ship | Only with a new Kubernetes release | Driver updates ship on their own schedule |
| Who maintains it | Kubernetes contributors | The storage vendor or cloud provider |
| Features like snapshots and resize | Limited and uneven | Standard RPCs any driver can implement |
| Status today | Migrated to CSI and being removed | The default way to provide storage |

Kubernetes completed **CSI migration** for the major clouds over several releases. Old PVs that still say `kubernetes.io/aws-ebs` keep working, because Kubernetes quietly translates those calls to the matching CSI driver, `ebs.csi.aws.com`.

---

## 3. How a CSI Driver Is Built

A CSI driver is not one process. It is two pieces with a set of small helper containers called **sidecars**, written by the Kubernetes storage community. The sidecars watch the Kubernetes API and turn changes into CSI calls, so the vendor code only has to speak CSI.

![Architecture of a CSI driver in two rows. Top row from left to right: the API server holding PVCs and PVs, then the controller plugin with its sidecars, highlighted in yellow, then the storage backend such as EBS, vSphere or Ceph in black. Bottom row: the API server also leads to the kubelet on every node, which talks to the node plugin, a DaemonSet pod, highlighted in yellow, which produces the mounted volume inside the pod in black.](../images/openshift-csi/1796024583282-409494007.png)

*The controller plugin talks to the storage system. The node plugin talks to the kubelet on each node.*

- **Controller plugin:** usually a Deployment with one or two replicas. It creates and deletes volumes, attaches and detaches them, resizes them and takes snapshots by calling the storage system's API.
- **Node plugin:** a DaemonSet with one pod on every node that can use the storage. It formats and mounts volumes on that node. The kubelet reaches it through a Unix socket such as `/var/lib/kubelet/plugins/ebs.csi.aws.com/csi.sock`.
- **external-provisioner:** a sidecar that watches PVCs and calls `CreateVolume` and `DeleteVolume`.
- **external-attacher:** watches VolumeAttachment objects and calls `ControllerPublishVolume` to attach a disk to a node.
- **external-resizer and external-snapshotter:** call `ControllerExpandVolume` and `CreateSnapshot` when you resize a PVC or take a VolumeSnapshot.
- **node-driver-registrar:** runs in the node pod and registers the driver with the kubelet through `/var/lib/kubelet/plugins_registry`.
- **livenessprobe:** exposes a health endpoint so a hung driver gets restarted.

The CSI specification groups its calls into three services: **Identity** (who are you, are you healthy), **Controller** (create, attach, snapshot, expand) and **Node** (stage, publish, unpublish on this machine).

---

## 4. The Life of a Volume Through CSI

Here is what happens from the moment a developer creates a PVC until the pod writes its first byte.

![Lifecycle of a CSI volume in two rows. Top row: a PVC is created with StorageClass gp3-csi, then the external-provisioner calls CreateVolume, then ControllerPublishVolume attaches the disk through a VolumeAttachment, both highlighted in yellow. Bottom row: NodeStageVolume formats the disk and mounts it at a global path on the node, then NodePublishVolume bind mounts it into the pod, then the pod is running with its data on the volume, shown in black.](../images/openshift-csi/1796024584106-509386014.png)

*Create and attach happen in the controller plugin. Stage and publish happen on the node.*

1. **Provision:** the external-provisioner sees a new PVC for a StorageClass whose `provisioner` is its driver, calls `CreateVolume`, and creates a PV bound to the PVC.
2. **Schedule:** with `volumeBindingMode: WaitForFirstConsumer`, provisioning waits until the pod is scheduled, so the disk is created in the same availability zone as the node.
3. **Attach:** the attach detach controller creates a `VolumeAttachment` object. The external-attacher sees it and calls `ControllerPublishVolume`, which for EBS attaches the disk to the EC2 instance.
4. **Stage:** the kubelet calls `NodeStageVolume`. The node plugin formats the device if it is empty and mounts it at a global path on the node.
5. **Publish:** the kubelet calls `NodePublishVolume`, which bind mounts that path into the pod's directory. The container starts.

Teardown runs the same steps backwards: unpublish, unstage, then detach. A disk that supports only one node at a time cannot be attached to a new node until the old VolumeAttachment is gone. That single rule explains Riya's Multi-Attach error.

---

## 5. CSI Drivers in OpenShift

OpenShift manages the CSI driver for your platform through the **Cluster Storage Operator**. On AWS it installs the AWS EBS CSI driver, on vSphere the vSphere CSI driver, and similar drivers on Azure, GCP and OpenStack. Their pods live in the `openshift-cluster-csi-drivers` namespace. Extra drivers, such as the AWS EFS CSI Driver Operator, come from OperatorHub, and vendors like NetApp and Dell ship their own certified operators.

#### Which drivers are registered?

```bash
oc get csidriver
oc get clustercsidriver
```

*`CSIDriver` is the Kubernetes object every driver registers. `ClusterCSIDriver` is the OpenShift operator config for drivers that OpenShift manages.*

```plaintext
NAME              ATTACHREQUIRED   PODINFOONMOUNT   STORAGECAPACITY   TOKENREQUESTS   REQUIRESREPUBLISH   MODES        AGE
ebs.csi.aws.com   true             false            false             <unset>         false               Persistent   212d

NAME              AGE
ebs.csi.aws.com   212d
```

These outputs are from an OpenShift 4.16 cluster on AWS; your ages and versions will differ. `ATTACHREQUIRED true` means this driver needs the attach step, so VolumeAttachment objects matter for it.

#### Are the driver pods healthy?

```bash
oc get pods -n openshift-cluster-csi-drivers -o wide
```

```plaintext
NAME                                             READY   STATUS    RESTARTS   AGE   NODE
aws-ebs-csi-driver-controller-6d9c7b9f4d-8kq2x   11/11   Running   0          9d    ip-10-0-14-77.ap-south-1.compute.internal
aws-ebs-csi-driver-controller-6d9c7b9f4d-tz5mn   11/11   Running   0          9d    ip-10-0-45-12.ap-south-1.compute.internal
aws-ebs-csi-driver-node-4hx7d                    3/3     Running   0          9d    ip-10-0-61-24.ap-south-1.compute.internal
aws-ebs-csi-driver-node-b9tql                    3/3     Running   0          9d    ip-10-0-14-77.ap-south-1.compute.internal
aws-ebs-csi-driver-operator-7f8b6c5d9-2wm4r      1/1     Running   0          9d    ip-10-0-45-12.ap-south-1.compute.internal
```

The controller pod holds the driver plus its sidecars and their metrics proxies, which is why it shows many containers. Each node pod runs the driver, the registrar and a liveness probe. If a node has no `-node-` pod, CSI volumes there fail to mount with a driver not found error.

#### A StorageClass that points at the driver

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-encrypted
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  encrypted: "true"
  iops: "4000"
  throughput: "250"
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
```

*`provisioner` must match the CSIDriver name exactly. The `parameters` are passed straight to the driver, so each driver documents its own keys.*

#### Tuning an OpenShift managed driver

```yaml
apiVersion: operator.openshift.io/v1
kind: ClusterCSIDriver
metadata:
  name: ebs.csi.aws.com
spec:
  managementState: Managed
  logLevel: Debug
  operatorLogLevel: Normal
```

*Raise `logLevel` to `Debug` while you investigate a storage problem, then set it back to `Normal`. Do not edit the driver Deployment directly; the operator will undo your change.*

#### Who holds which disk?

```bash
oc get volumeattachment
oc get csinode ip-10-0-61-24.ap-south-1.compute.internal -o yaml
```

```plaintext
NAME                                                                   ATTACHER          PV                                         NODE                                         ATTACHED   AGE
csi-4b0e2f3a8c71d9e65f4a2b1c0d9e8f7a6b5c4d3e2f1a0b9c8d7e6f5a4b3c2d1e   ebs.csi.aws.com   pvc-7d1c5e2a-3b4f-4c6d-9e8f-0a1b2c3d4e5f   ip-10-0-61-24.ap-south-1.compute.internal   true       14d
```

`CSINode` shows which drivers are registered on a node, the node ID the driver uses (for EBS, the EC2 instance ID) and how many volumes the node can still attach. `VolumeAttachment` shows exactly which disk is attached to which node.

---

## 6. Riya's Incident, Replayed Properly

Here is the same 11 PM failure once Riya understands the attach step. The node had lost power at the EC2 level, so it could not tell anyone it had unmounted the disk. OpenShift, quite correctly, refused to attach a single writer disk to a second node while the first one might still be writing to it.

1. **Read the event:** `oc describe pod tracking-db-0` shows `Multi-Attach error for volume "pvc-7d1c..." Volume is already exclusively attached to one node and can't be attached to another`.
2. **Find the holder:** `oc get volumeattachment | grep pvc-7d1c` shows the attachment still on the dead node `ip-10-0-61-24`.
3. **Confirm the node is really down:** check the EC2 console or `oc get node ip-10-0-61-24.ap-south-1.compute.internal`. Never skip this step, because two writers on one disk can corrupt the database.
4. **Tell Kubernetes it is safe:** add the out of service taint to the dead node. Pods on it are force deleted and their volumes are detached.
5. **Watch the attach:** the VolumeAttachment moves to the new node and the pod starts within about two minutes.
6. **Clean up:** once the node is repaired or replaced, remove the taint.

```bash
oc adm taint nodes ip-10-0-61-24.ap-south-1.compute.internal node.kubernetes.io/out-of-service=nodeshutdown:NoExecute
oc get volumeattachment -w
```

*The out of service taint is the Kubernetes non graceful node shutdown feature, generally available since Kubernetes 1.28 and so present in OpenShift 4.15 and later.*

```plaintext
NAME                                                                   ATTACHER          PV                                         NODE                                         ATTACHED   AGE
csi-4b0e2f3a8c71d9e65f4a2b1c0d9e8f7a6b5c4d3e2f1a0b9c8d7e6f5a4b3c2d1e   ebs.csi.aws.com   pvc-7d1c5e2a-3b4f-4c6d-9e8f-0a1b2c3d4e5f   ip-10-0-61-24.ap-south-1.compute.internal   true       14d
csi-9a8b7c6d5e4f3a2b1c0d9e8f7a6b5c4d3e2f1a0b9c8d7e6f5a4b3c2d1e0f9a8b   ebs.csi.aws.com   pvc-7d1c5e2a-3b4f-4c6d-9e8f-0a1b2c3d4e5f   ip-10-0-45-12.ap-south-1.compute.internal   true       21s
```

> 💡 **What changed**
> 
> Riya did not need a new tool. Knowing that attach is a separate, tracked step with its own object turned a mystery into a checklist: read the event, find the VolumeAttachment, confirm the old node is truly dead, then release the disk safely. The next node failure took six minutes end to end.

---

## 7. Common Myths

**✅ Pros**

- Reality: CSI is just a contract; the vendor's driver decides what features you actually get.
- Reality: old in tree PVs keep working because Kubernetes translates them to the CSI driver.
- Reality: OpenShift installs and upgrades the platform driver for you through an operator.
- Reality: a Multi-Attach error is a safety check protecting your data, not a driver bug.

**❌ Cons**

- Myth: every CSI driver supports snapshots, cloning and resize.
- Myth: you must recreate every old PV after moving to CSI.
- Myth: you have to install the AWS or vSphere CSI driver by hand on OpenShift.
- Myth: Multi-Attach means the CSI driver is broken and needs a restart.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Typo in the StorageClass provisioner | PVCs stay Pending forever with no driver acting on them | Copy the name from `oc get csidriver` |
| Editing the driver Deployment directly | The operator reverts the change within minutes | Change the ClusterCSIDriver resource instead |
| Deleting the pod again and again on Multi-Attach | Nothing changes because the old attachment is still there | Check VolumeAttachment and the old node's real state |
| Force deleting a VolumeAttachment on a live node | Two nodes can write the same disk and corrupt data | Confirm the node is powered off before releasing the disk |
| Custom node taints without checking the node DaemonSet | No node plugin on those nodes, so mounts fail | Check that a `-node-` driver pod runs on every node that needs volumes |

---

## 9. Interview Questions on This Topic

Storage questions separate people who have run stateful apps on OpenShift from those who have only read about them.

| Question | What a strong answer includes |
|---|---|
| What is CSI and why does it exist? | Standard gRPC API, vendor drivers outside Kubernetes, independent release cycles |
| What are the parts of a CSI driver? | Controller plugin, node plugin DaemonSet, sidecars like provisioner and attacher |
| What is a VolumeAttachment? | Object recording that a volume is attached to a node, acted on by the external-attacher |
| NodeStageVolume vs NodePublishVolume? | Stage mounts once per node at a global path, publish bind mounts into each pod |
| How does OpenShift manage CSI drivers? | Cluster Storage Operator, ClusterCSIDriver, openshift-cluster-csi-drivers namespace, OperatorHub for extras |

#### A weak answer and a strong one

> CSI is the storage plugin in Kubernetes. It gives pods their volumes.

> CSI is a standard gRPC interface so storage vendors ship drivers outside Kubernetes. A driver has a controller plugin with sidecars like the external-provisioner and external-attacher, and a node plugin DaemonSet the kubelet calls to stage and publish volumes. In OpenShift the Cluster Storage Operator manages the platform driver. I once traced a Multi-Attach error to a VolumeAttachment stuck on a powered off node and released it safely with the out of service taint.

The strong answer names the moving parts, shows where OpenShift differs and ends with a real incident.

---

## 10. Try This Today

You can explore a real CSI driver for free in about 30 minutes.

- **Get a cluster:** install OpenShift Local (formerly CodeReady Containers) on a laptop with at least 16 GB of RAM using `crc setup` and `crc start`. It ships with a hostpath CSI provisioner.
- **Look at the driver:** run `oc get csidriver`, `oc get sc` and `oc get csinode`, and note the provisioner name in the default StorageClass.
- **Watch provisioning:** create a 1 GiB PVC and a pod that mounts it, then run `oc get pv,pvc` and `oc describe pvc` to see the provisioner's events.
- **Trace the node side:** run `oc debug node/<name>`, then `chroot /host` and `ls /var/lib/kubelet/plugins_registry` to see the registration socket.

---

## 11. Key Takeaways

- CSI is a standard gRPC API that lets storage vendors ship drivers outside Kubernetes.
- A driver has a controller plugin with sidecars and a node plugin DaemonSet on every node.
- Volumes move through create, attach, stage and publish, and teardown runs in reverse.
- OpenShift manages platform drivers through the Cluster Storage Operator and ClusterCSIDriver.
- VolumeAttachment tells you which node holds a disk, which is the key to Multi-Attach errors.
- Next up is **Block storage**, which shows how raw disks like EBS and vSphere volumes reach your pods and when a database needs them.
