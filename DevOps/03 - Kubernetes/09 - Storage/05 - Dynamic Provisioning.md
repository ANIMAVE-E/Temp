# Dynamic Provisioning

*Kubernetes › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-dynamic-provisioning

Advik was the only platform engineer at a logistics startup in Pune that ran everything on Amazon EKS in the Mumbai region. Every time a team needed storage for Postgres, Redis or Kafka, they raised a Jira ticket. Advik then opened the AWS console, created an EBS volume, copied the volume ID into a PersistentVolume YAML file and applied it. About 35 such tickets arrived every month, and each one waited one to two days for Advik to get to it.

One Friday the new analytics service sat in Pending for six hours. The volume Advik had created lived in `ap-south-1a`, but every node with free capacity was in `ap-south-1b`, and an EBS volume cannot cross zones. A week later a cost review found 48 unattached volumes, 4.2 TB in total, costing about ₹32,000 a month. Nobody remembered who had asked for them. Advik decided the ticket queue had to go, and dynamic provisioning is how it went.

![Map of this topic. A black header node reads Dynamic Provisioning and points to six parts. The StorageClass, a recipe for disks. Binding modes, Immediate or wait. Static vs dynamic, tickets versus self service. Hands on with EKS, gp3 volumes on demand. Request flow, PVC to real disk. Interview questions, what they really ask.](../images/kubernetes-dynamic-provisioning/1796028681072-932783782.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Dynamic Provisioning Means

> 💡 **In one line**
> 
> Dynamic provisioning is the Kubernetes feature that creates a real disk and its PersistentVolume automatically the moment a PersistentVolumeClaim asks for storage, using the rules written in a StorageClass.

Without it, storage works like a shop counter. An admin creates disks in advance, wraps each one in a **PersistentVolume** (PV) object, and users claim them with a **PersistentVolumeClaim** (PVC). With dynamic provisioning, the shelf is never stocked in advance. A developer writes a PVC that says "20 GiB of gp3, please", and Kubernetes talks to the storage system through a driver to create exactly that disk on demand.

The piece that makes this possible is the **StorageClass**. It names a provisioner (the driver that knows how to create disks) and the parameters to use. Today almost all provisioners are **CSI drivers**, plugins that follow the Container Storage Interface standard, such as `ebs.csi.aws.com` on AWS or `disk.csi.azure.com` on Azure.

---

## 2. Static vs Dynamic: Why the Ticket Queue Hurt

Here is the kind of file Advik used to write by hand for every request. It points at an existing EBS volume by ID.

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: pg-orders-pv
spec:
  capacity:
    storage: 50Gi
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: ""
  csi:
    driver: ebs.csi.aws.com
    volumeHandle: vol-0a1b2c3d4e5f67890
    fsType: ext4
  nodeAffinity:
    required:
      nodeSelectorTerms:
        - matchExpressions:
            - key: topology.kubernetes.io/zone
              operator: In
              values:
                - ap-south-1a
```

*A statically provisioned PV. The disk must already exist, and the zone is fixed by hand.*

|  | Static provisioning | Dynamic provisioning |
|---|---|---|
| Who creates the disk | An admin, before anyone asks | The CSI driver, when a PVC appears |
| Who writes the PV | An admin, by hand | Kubernetes, automatically |
| Waiting time | Hours or days for a ticket | Usually seconds |
| Zone placement | Guessed in advance | Follows the pod with WaitForFirstConsumer |
| Orphan disks | Common, nobody tracks them | Rare, Delete policy cleans up |
| Good fit | Importing an existing disk with data | Almost every new workload |

---

## 3. The StorageClass: A Recipe for Disks

This is the StorageClass Advik ended up with. Read it top to bottom; every line matters.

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
  csi.storage.k8s.io/fstype: ext4
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
```

*gp3.yaml, a StorageClass for encrypted gp3 EBS volumes.*

- **provisioner:** the driver that creates disks. `ebs.csi.aws.com` is the Amazon EBS CSI driver, installed on EKS as the `aws-ebs-csi-driver` add-on.
- **parameters:** passed straight to the driver, so each driver has its own keys. Here: volume type gp3, encryption on, and an ext4 file system.
- **reclaimPolicy:** what happens to the disk when the PVC is deleted. `Delete` is the default for dynamic volumes; `Retain` keeps the disk.
- **volumeBindingMode:** `Immediate` (the default) creates the disk as soon as the PVC exists. `WaitForFirstConsumer` waits until a pod using it is scheduled.
- **allowVolumeExpansion:** lets users grow a PVC later by raising its size request.
- **is-default-class annotation:** makes this class the one used when a PVC does not name any class.

> **Note**
> 
> StorageClass objects are cluster scoped and most of their fields cannot be changed after creation. To change parameters, create a new class and move workloads to it.

---

## 4. What Happens After You Create a PVC

Dynamic provisioning is a chain of controllers, each doing one small job. Knowing the chain is what lets you debug a PVC that is stuck in Pending.

![Dynamic provisioning flow in two rows. Top row: PVC created with storageClassName gp3, then the external-provisioner sidecar that watches PVCs, then the CSI CreateVolume call to the driver, highlighted in yellow. Bottom row: the cloud creates the disk, an EBS gp3 volume of 20 GiB, then a PV object is created with a name like pvc-uuid, then the PVC is Bound and the pod can mount it, shown in black.](../images/kubernetes-dynamic-provisioning/1796028681955-522990297.png)

*From a few lines of YAML to a real cloud disk, with no human in the loop.*

1. The PV controller inside kube-controller-manager sees a new PVC with no matching PV and a class whose provisioner is a CSI driver.
2. The **external-provisioner** sidecar, running next to the CSI controller pod, notices the PVC and calls the driver's `CreateVolume`.
3. The driver calls the cloud API, for example EC2 CreateVolume, using the IAM role given to the driver.
4. The provisioner creates a PV named `pvc-` followed by the PVC's UID, filled in with the new volume ID, zone and reclaim policy.
5. The PV controller binds the PVC to that PV. Attaching and mounting happen later, when a pod on a node actually uses it.

---

## 5. Binding Modes and the Zone Trap

Advik's six hour Pending pod is the classic zone trap. EBS, Azure Disk and GCP Persistent Disk volumes are zonal. With `Immediate` binding, the disk is created in some zone before the scheduler has picked a node. If the only nodes with room are in another zone, the pod fails with a *volume node affinity conflict*.

![WaitForFirstConsumer flow from top to bottom. A pod is created that uses PVC pg-data. The scheduler picks a node, in ap-south-1b. The PVC is annotated with the selected node, highlighted in yellow. The disk is created in ap-south-1b only, also yellow. Finally the volume is attached and mounted and the pod is Running in the same zone as the node, shown in black.](../images/kubernetes-dynamic-provisioning/1796028682799-511783111.png)

*WaitForFirstConsumer lets the scheduler decide first, so the disk follows the pod.*

With `WaitForFirstConsumer`, the scheduler first picks a node that fits CPU, memory, affinity and taints. It writes the chosen node into the PVC annotation `volume.kubernetes.io/selected-node`, and only then does the provisioner create the disk in that node's zone. For zonal block storage this should be your default.

---

## 6. Hands On: A Volume on Demand in EKS

With the gp3 class in place, a developer needs only a PVC and a pod. No ticket, no volume ID.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: pg-data
  namespace: orders
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: gp3
  resources:
    requests:
      storage: 20Gi
---
apiVersion: v1
kind: Pod
metadata:
  name: orders-db
  namespace: orders
spec:
  containers:
    - name: postgres
      image: postgres:16.4
      env:
        - name: POSTGRES_PASSWORD
          valueFrom:
            secretKeyRef:
              name: orders-db-secret
              key: password
        - name: PGDATA
          value: /var/lib/postgresql/data/pgdata
      volumeMounts:
        - name: data
          mountPath: /var/lib/postgresql/data
  volumes:
    - name: data
      persistentVolumeClaim:
        claimName: pg-data
```

*orders-db.yaml, a PVC and the pod that uses it.*

```bash
kubectl get storageclass
kubectl apply -f orders-db.yaml
kubectl get pvc -n orders
kubectl describe pvc pg-data -n orders | sed -n '/Events/,$p'
```

On an EKS 1.31 cluster in ap-south-1 the output looks like this; names, ages and IDs will differ on yours. The first `get pvc` ran a few seconds after apply, before the pod was scheduled.

```plaintext
NAME            PROVISIONER             RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp2             kubernetes.io/aws-ebs   Delete          WaitForFirstConsumer   false                  214d
gp3 (default)   ebs.csi.aws.com         Delete          WaitForFirstConsumer   true                   3d

persistentvolumeclaim/pg-data created
pod/orders-db created

NAME      STATUS    VOLUME   CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
pg-data   Pending                                      gp3            <unset>                 4s

Events:
  Type    Reason                 Age   From                         Message
  ----    ------                 ----  ----                         -------
  Normal  WaitForFirstConsumer   14s   persistentvolume-controller  waiting for first consumer to be created before binding
  Normal  Provisioning           11s   ebs.csi.aws.com_ebs-csi-controller-6c8f9d7b5d-q7xkp_3f2a  External provisioner is provisioning volume for claim "orders/pg-data"
  Normal  ProvisioningSucceeded  8s    ebs.csi.aws.com_ebs-csi-controller-6c8f9d7b5d-q7xkp_3f2a  Successfully provisioned volume pvc-6f1c2a9e-3b7d-4c55-9a0e-2d8f41b7c913
```

```bash
kubectl get pvc pg-data -n orders
kubectl get pv pvc-6f1c2a9e-3b7d-4c55-9a0e-2d8f41b7c913 -o jsonpath='{.spec.csi.volumeHandle}{"\n"}'
```

```plaintext
NAME      STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
pg-data   Bound    pvc-6f1c2a9e-3b7d-4c55-9a0e-2d8f41b7c913   20Gi       RWO            gp3            <unset>                 41s
vol-0c9e1f2a3b4d5e6f7
```

The last line is the real EBS volume ID. You can find the same ID in the EC2 console, tagged by the driver with the PVC name and namespace.

---

## 7. Default Classes, Opting Out and Growing Volumes

Three everyday tasks come up again and again once dynamic provisioning is running.

#### Switching the default class

```bash
kubectl patch storageclass gp2 -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
kubectl get storageclass
```

*Keep exactly one default. A PVC with no storageClassName gets the default class.*

#### Opting out on purpose

A PVC with `storageClassName: ""` (an empty string) never triggers dynamic provisioning. It only binds to a pre created PV with no class, which is how you attach an existing disk that already holds data.

#### Growing a volume

```bash
kubectl patch pvc pg-data -n orders -p '{"spec":{"resources":{"requests":{"storage":"40Gi"}}}}'
kubectl get pvc pg-data -n orders -w
```

*Works only when the class has allowVolumeExpansion: true. Sizes can grow but never shrink.*

| Platform | Provisioner | Typical default class |
|---|---|---|
| Amazon EKS | ebs.csi.aws.com | Your own gp3 class (EKS also ships a gp2 class) |
| Azure AKS | disk.csi.azure.com | default or managed-csi |
| Google GKE | pd.csi.storage.gke.io | standard-rwo |
| OpenShift on AWS | ebs.csi.aws.com | gp3-csi |
| kind (local) | rancher.io/local-path | standard |
| Shared files on AWS | efs.csi.aws.com | None, you create one |

---

## 8. Advik's Cluster, Fixed Properly

Here is how Advik replaced the ticket queue in one afternoon.

1. **Install the driver:** enable the `aws-ebs-csi-driver` EKS add-on and give it an IAM role with the AmazonEBSCSIDriverPolicy managed policy through EKS Pod Identity.
2. **Create the class:** apply the gp3 StorageClass with encryption, Delete, WaitForFirstConsumer and expansion turned on.
3. **Fix the default:** remove the default annotation from gp2 so only gp3 is the default.
4. **Tell teams:** update the internal wiki: write a PVC, no ticket needed.
5. **Clean up:** snapshot and delete the 48 orphan volumes after checking with each team.
6. **Guard the budget:** add a ResourceQuota per namespace on `requests.storage` so nobody claims 5 TB by mistake.

> 💡 **What changed**
> 
> Advik stopped being the person who creates disks and became the person who writes the rules for disks. The StorageClass holds the rules, the CSI driver does the work, and storage requests that once took two days now finish in under a minute.

Three months later the storage ticket count was zero, the Pending zone errors were gone, and the monthly bill for idle volumes had dropped from ₹32,000 to under ₹2,000.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the StorageClass sets type, encryption and expansion, so admins keep control.
- Reality: the default Delete policy removes the disk when the PVC goes, so cleanup is automatic.
- Reality: static PVs are still the right tool for importing a disk that already has data.
- Reality: dynamic provisioning works on kind, minikube and on prem storage too, not only in the cloud.

**❌ Cons**

- Myth: letting developers create disks means losing control of storage.
- Myth: dynamic volumes pile up forever and need manual cleanup.
- Myth: static PVs are obsolete and should never be used.
- Myth: dynamic provisioning is a cloud only feature.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using Immediate binding for zonal disks | Disk lands in the wrong zone, pod stays Pending | Use WaitForFirstConsumer |
| CSI driver missing or without IAM permissions | PVC sits in Pending with ExternalProvisioning events | Install the driver and check its controller logs |
| Two classes marked default | PVCs land on the class you did not expect | Keep exactly one default annotation |
| Typo in storageClassName | PVC waits forever for a class that does not exist | Run kubectl get storageclass and copy the name |
| Delete policy on precious data | Deleting the PVC destroys the disk | Use a Retain class for data you cannot lose |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is dynamic provisioning? | PVC triggers disk creation through a StorageClass and CSI driver, PV made automatically |
| What does a StorageClass contain? | provisioner, parameters, reclaimPolicy, volumeBindingMode, allowVolumeExpansion |
| Why use WaitForFirstConsumer? | Zonal disks get created in the zone of the node the scheduler picked |
| A PVC is stuck in Pending. How do you debug? | describe pvc events, check class exists, driver pods, provisioner logs, IAM |
| How do you stop a PVC using dynamic provisioning? | Set storageClassName to an empty string and bind to a static PV |

#### A weak answer and a strong one

> Dynamic provisioning means Kubernetes creates storage automatically when you need it.

> A PVC names a StorageClass, the class names a CSI provisioner like ebs.csi.aws.com, and the external-provisioner sidecar calls CreateVolume, then creates and binds a PV. For EBS I always use WaitForFirstConsumer so the disk lands in the node's zone. When a PVC sticks in Pending, I read its events first and then the driver's controller logs, which is how I found a missing IAM permission last quarter.

The strong answer names each moving part, shows a real design choice and ends with a debugging story the interviewer can dig into.

---

## 11. Try This Today

You can see dynamic provisioning on your laptop for free in about 15 minutes, using kind, which ships with a local path provisioner.

- **Create a cluster:** install kind and run `kind create cluster --name storage-lab`.
- **Look at the class:** run `kubectl get storageclass` and note the `standard (default)` class and its WaitForFirstConsumer mode.
- **Claim storage:** apply a 1Gi PVC with no storageClassName and confirm it stays Pending.
- **Add a consumer:** apply a busybox pod that mounts the PVC and writes a file, then watch the PVC turn Bound and a `pvc-` PV appear in `kubectl get pv`.
- **Clean up:** delete the pod and the PVC, then run `kubectl get pv` again and see the PV vanish because of the Delete policy.

---

## 12. Key Takeaways

- Dynamic provisioning creates the disk and the PV automatically when a PVC asks for storage.
- The StorageClass is the recipe: provisioner, parameters, reclaim policy, binding mode and expansion.
- CSI drivers do the real work, and the external-provisioner sidecar calls CreateVolume for each new PVC.
- Use WaitForFirstConsumer for zonal block storage so the disk follows the pod's node.
- Keep exactly one default class, and use an empty storageClassName to opt out on purpose.
- Next up is **Access Modes**, which explains ReadWriteOnce, ReadOnlyMany, ReadWriteMany and ReadWriteOncePod, and which storage supports each.
