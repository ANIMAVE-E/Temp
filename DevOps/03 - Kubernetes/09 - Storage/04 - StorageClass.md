# StorageClass

*Kubernetes › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-storageclass

Saanvi was an SRE at a B2B SaaS company in Hyderabad that sold HR software to about 600 Indian companies. Their EKS cluster in Mumbai ran on six nodes spread across three availability zones, and every team that needed a disk wrote a PVC against a class called `ebs-standard`, set up by an engineer who had since left. Nobody had read that class in a year.

Two problems arrived in the same week. On Tuesday the analytics team's new database Pod sat in Pending for 41 minutes during a customer demo, and the scheduler kept repeating *volume node affinity conflict*. On Thursday finance asked why the EBS bill had crossed ₹1.4 lakh a month for about 14 TB of disks, many of them old gp2 volumes. Both problems traced back to the same six lines of YAML.

Those six lines were a **StorageClass**, and this topic is about writing that file properly.

![Map of this topic. At the top is a black header node, StorageClass, pointing to a dashed box with six parts: what a class is, a menu of disk types. Binding mode, when the disk is made. The fields, provisioner and parameters. Default class, Saanvi's gp3 switch. Across clouds, EBS, Azure and GCP. And interview questions, what they really ask.](../images/kubernetes-storageclass/1796029005258-44551778.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a StorageClass Actually Is

> 💡 **In one line**
> 
> A StorageClass is a cluster wide Kubernetes object that describes one kind of storage, naming the provisioner that creates it, the parameters such as disk type and encryption, the reclaim policy and the binding mode, so that a PVC can ask for that kind by name and get a new volume automatically.

Think of it as a menu card. The platform team writes items like "fast encrypted SSD", "cheap shared files" or "SSD that is kept after deletion". App teams order by name in their PVC, and a driver cooks the actual disk. Nobody has to create PVs by hand or know volume IDs.

A StorageClass is cluster scoped and has no `spec` section. Its fields sit at the top level, which surprises people the first time they write one.

---

## 2. Why Hand Made PVs Do Not Scale

|  | Hand made PVs | StorageClass |
|---|---|---|
| Who creates disks | An admin, one ticket at a time | The CSI driver, on demand |
| Waiting time for a team | Hours or days | Seconds to a minute |
| Disk settings | Whatever the admin chose that day | Same type, encryption and policy every time |
| Zone placement | Fixed when the disk is made | Can follow the Pod with WaitForFirstConsumer |
| Typical use | Existing disks, NFS shares, migrations | Almost every new volume in the cloud |

Static PVs still have a place, for example when you must reuse an existing disk. For everything new, a class is the normal way.

---

## 3. The Fields of a StorageClass

This is the class Saanvi wrote to replace `ebs-standard`. The cluster has the Amazon EBS CSI driver installed as an EKS add on.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-encrypted
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
  iops: "4000"
  throughput: "250"
  encrypted: "true"
  csi.storage.k8s.io/fstype: ext4
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
```

*An encrypted gp3 class that is also the cluster default.*

- **provisioner:** the CSI driver that creates volumes. `ebs.csi.aws.com` is the EBS driver.
- **parameters:** passed straight to the driver, so each driver has its own keys. For EBS: `type`, `iops`, `throughput`, `encrypted` and optionally `kmsKeyId`. Values are always strings, hence the quotes.
- **reclaimPolicy:** copied to every PV the class creates. `Delete` is the default; `Retain` keeps the disk.
- **volumeBindingMode:** `Immediate` (the default) creates the disk as soon as the claim exists. `WaitForFirstConsumer` waits until a Pod using the claim is scheduled.
- **allowVolumeExpansion:** lets teams grow a claim by editing its size.
- **mountOptions and allowedTopologies:** optional. Mount flags for every volume, and a list of zones where disks may be created.

A gp3 volume gets a baseline of 3,000 IOPS and 125 MiB/s whatever its size, and you can pay for more, as this class does. A gp2 volume ties performance to size, so small gp2 disks are slow.

> **Note**
> 
> The provisioner, parameters, reclaim policy and binding mode cannot be edited after the class is created. To change them, create a new class and point new claims at it. Existing PVs keep the settings they were born with.

---

## 4. How a Class Turns a Claim Into a Disk

![Two rows. Top row from left to right: a PVC that names gp3-encrypted. Then the StorageClass, the recipe, highlighted in yellow. Then the CSI sidecar that sees the claim. An arrow goes down to the second row: CreateVolume, where AWS makes a disk. Then a new PV with the class settings. Then Bound, shown in black, ready for the Pod.](../images/kubernetes-storageclass/1796029006201-491678309.png)

*The class is the recipe. The CSI driver does the actual work.*

The CSI controller Pods run a sidecar called external-provisioner. It watches for claims whose class names its driver, calls the driver's `CreateVolume` with the class parameters, and creates a PV pointing at the new disk. The next topic, dynamic provisioning, walks through this flow in detail.

#### Classes on other platforms

| Platform | Provisioner | Typical parameters or built in class |
|---|---|---|
| Amazon EKS, block | ebs.csi.aws.com | type: gp3 or io2, encrypted |
| Amazon EKS, shared files | efs.csi.aws.com | provisioningMode: efs-ap, fileSystemId |
| Azure AKS, block | disk.csi.azure.com | skuName: Premium_LRS; built in class managed-csi |
| Azure AKS, shared files | file.csi.azure.com | built in class azurefile-csi |
| Google GKE, block | pd.csi.storage.gke.io | type: pd-balanced; built in class standard-rwo |
| Local disks on nodes | kubernetes.io/no-provisioner | PVs created by hand, WaitForFirstConsumer |
| kind on a laptop | rancher.io/local-path | built in class standard |

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: efs-shared
provisioner: efs.csi.aws.com
parameters:
  provisioningMode: efs-ap
  fileSystemId: fs-0123456789abcdef0
  directoryPerms: "700"
```

*A shared RWX class on Amazon EFS. Each claim gets its own access point and folder.*

---

## 5. Binding Mode: Why Saanvi's Pod Was Stuck

EBS volumes live in one availability zone. With `Immediate`, the old class created the analytics disk the moment the claim appeared, and the driver picked `ap-south-1c`. Both nodes in that zone were nearly full, so the Pod could not run there, and it could not run anywhere else because the disk could not follow it.

```bash
kubectl describe pod events-db-6f8d9c7b54-qx7lm -n analytics | tail -3
```

```plaintext
  Type     Reason            Age                From               Message
  ----     ------            ----               ----               -------
  Warning  FailedScheduling  3m (x9 over 41m)   default-scheduler  0/6 nodes are available: 2 Insufficient cpu, 4 node(s) had volume node affinity conflict. preemption: 0/6 nodes are available: 2 No preemption victims found for incoming pod, 4 Preemption is not helpful for scheduling.
```

`WaitForFirstConsumer` flips the order. The claim waits, the scheduler first picks a node that has room, and only then does the driver create the disk in that node's zone.

![Two rows. Top row from left to right: PVC created, Pending with no disk yet. Then Pod created, which uses the claim. Then the scheduler picks a node in ap-south-1b, highlighted in yellow. An arrow goes down to the second row: the provisioner creates the disk in 1b, highlighted in yellow. Then attach and mount in the same zone as the node. Then Pod Running, shown in black, with no zone conflict.](../images/kubernetes-storageclass/1796029007566-802687017.png)

*With WaitForFirstConsumer the Pod's placement decides the disk's zone, not the other way round.*

While it waits, `kubectl describe pvc` shows a normal event, *waiting for first consumer to be created before binding*. That is expected, not an error.

---

## 6. The Default Class and Choosing a Class

A claim that leaves out `storageClassName` gets the default class, marked with the `storageclass.kubernetes.io/is-default-class` annotation. Here is what Saanvi saw first; your ages will differ.

```bash
kubectl get storageclass
```

```plaintext
NAME                     PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE   ALLOWVOLUMEEXPANSION   AGE
ebs-standard (default)   ebs.csi.aws.com   Delete          Immediate           false                  412d
```

Keep exactly one default. If two classes carry the annotation, Kubernetes uses the most recently created one, which is rarely what anyone expects. Saanvi removed the flag from the old class after creating the new one.

```bash
kubectl apply -f gp3-encrypted.yaml
kubectl patch storageclass ebs-standard -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
kubectl get storageclass
```

```plaintext
storageclass.storage.k8s.io/gp3-encrypted created
storageclass.storage.k8s.io/ebs-standard patched
NAME                      PROVISIONER       RECLAIMPOLICY   VOLUMEBINDINGMODE      ALLOWVOLUMEEXPANSION   AGE
gp3-encrypted (default)   ebs.csi.aws.com   Delete          WaitForFirstConsumer   true                   4s
ebs-standard              ebs.csi.aws.com   Delete          Immediate              false                  412d
```

Databases should not depend on the default. Saanvi added a second class with `Retain`, and the analytics team named it explicitly.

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

*Same disk type, but deleting the claim keeps the disk.*

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: events-db
  namespace: analytics
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: gp3-retain
  resources:
    requests:
      storage: 200Gi
```

*The analytics claim names its class instead of trusting the default.*

---

## 7. Saanvi's Fix, Step by Step

1. **Read what exists:** `kubectl get storageclass -o yaml` showed gp2, no encryption and Immediate binding.
2. **Create the new classes:** `gp3-encrypted` as the default and `gp3-retain` for databases, both with WaitForFirstConsumer.
3. **Move the default flag:** patch the old class so only one default remains.
4. **Fix the stuck Pod:** the analytics team recreated its claim on `gp3-retain`, and the Pod scheduled in a zone with free CPU within a minute.
5. **Convert old disks:** existing gp2 volumes were switched to gp3 in place with EBS Elastic Volumes, with no downtime.
6. **Write it down:** a one page guide telling teams which class to use for what.

> 💡 **What changed**
> 
> No new tool and no new cluster. One careful StorageClass turned zone placement over to the scheduler and moved every new disk to encrypted gp3, which costs about 20 percent less per GB than gp2. The next month's EBS bill dropped by close to ₹28,000, and there have been no zone conflicts since.

---

## 8. Common Myths

**✅ Pros**

- Reality: editing a class does not change existing PVs; they keep the settings they were created with.
- Reality: a class only describes storage; the CSI driver must be installed for anything to happen.
- Reality: Pending with waiting for first consumer is normal until a Pod uses the claim.
- Reality: parameters are driver specific, so EBS keys mean nothing to the Azure Disk driver.

**❌ Cons**

- Myth: changing the class to gp3 upgrades all old volumes.
- Myth: creating a StorageClass is enough to get disks.
- Myth: a claim Pending under WaitForFirstConsumer is broken.
- Myth: the same parameters work on every cloud.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Immediate binding with zonal disks | Disk lands in a zone the Pod cannot use | Use WaitForFirstConsumer |
| Two default classes | New claims get an unexpected class | Keep exactly one default annotation |
| Default class with Delete for databases | Deleting a namespace deletes the disks | Give databases an explicit Retain class |
| Trying to edit parameters in place | The API rejects the update | Create a new class and migrate claims |
| Forgetting allowVolumeExpansion | Teams cannot grow full disks | Enable it when the driver supports expansion |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a StorageClass? | Cluster scoped, provisioner, parameters, policy, binding mode |
| Immediate versus WaitForFirstConsumer? | Zonal disks, scheduler picks node first, conflict avoided |
| How is the default class chosen? | is-default-class annotation, one default, missing field uses it |
| Can you change a class after creation? | Core fields immutable, create a new class, old PVs unchanged |
| Which class for a database? | Retain, encryption, expansion, explicit name in the claim |

#### A weak answer and a strong one

> A StorageClass is used to create storage in Kubernetes. You set it in the PVC.

> A StorageClass is a cluster scoped recipe for volumes: a CSI provisioner, driver parameters such as gp3 and encryption, a reclaim policy and a binding mode. For zonal disks I use WaitForFirstConsumer so the scheduler picks the node before the disk is created. We once had a Pod stuck 41 minutes on a volume node affinity conflict because of Immediate binding, and switching the class fixed it.

The strong answer names every important field, explains why binding mode matters, and backs it with a real incident.

---

## 11. Try This Today

A kind cluster is free and already has a class, so you can explore in about 15 minutes.

- **Look at the built in class:** `kind create cluster --name sc-lab`, then `kubectl get storageclass standard -o yaml`. Note its provisioner and binding mode.
- **Watch it wait:** create a 1Gi claim with no class, see it Pending with the first consumer event, then add a Pod and watch it bind.
- **Make your own class:** copy `standard` as `lab-retain` with `reclaimPolicy: Retain`, create a claim on it, delete the claim and confirm the PV stays Released.
- **Swap the default:** move the default annotation to `lab-retain` and check which class a new claim gets.

---

## 12. Key Takeaways

- A StorageClass is a cluster scoped recipe: provisioner, parameters, reclaim policy and binding mode.
- Parameters belong to the driver, so each cloud has its own keys and built in classes.
- Use WaitForFirstConsumer for zonal disks so the Pod's node decides the disk's zone.
- Keep exactly one default class, and give databases an explicit Retain class.
- Core fields cannot be edited; create a new class, and remember old PVs keep their settings.
- Next up is **Dynamic Provisioning**, which follows a claim step by step from the moment it is created until a brand new disk is attached to the Pod.
