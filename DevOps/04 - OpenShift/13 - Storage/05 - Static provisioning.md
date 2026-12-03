# Static provisioning

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-static-provisioning

Advik worked on the platform team of a general insurance company in Pune. The company ran OpenShift 4.16 on VMware in its own data centre, and Advik's task for the sprint was simple on paper: move the old claims viewer app off two ageing virtual machines and onto OpenShift. The app read scanned claim documents from an NFS share on the storage team's filer. That share held 1.8 TB of PDFs, about 42 lakh files collected over nine years.

Advik wrote a PersistentVolumeClaim asking for 2Ti, deployed the app on a Saturday evening and switched the route. Within ten minutes the claims desk lead called. All 600 agents saw the same message on every claim: *0 documents attached*. Advik rolled back after 25 minutes and checked the cluster. The claim was Bound, but to a brand new, completely empty 2Ti disk that the default storage class had just carved out of the VMware datastore. The 1.8 TB of real documents had never been touched. What Advik needed was not dynamic provisioning at all. It was static provisioning.

![Map of this topic. A black header node reads Static provisioning and points to six parts in a dashed box. The idea, the admin creates volumes first. The class trap, empty string versus default. Static versus dynamic, when each one fits. Existing disks, NFS, EBS and local. How binding works, class, modes, size and name. Interview questions, what they really ask.](../images/openshift-static-provisioning/1796024636091-393540074.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Static Provisioning Actually Is

> 💡 **In one line**
> 
> Static provisioning means a cluster administrator creates PersistentVolume objects by hand, each pointing at storage that already exists, and OpenShift later binds a matching PersistentVolumeClaim to one of them instead of creating a new disk.

In the previous topic you saw dynamic provisioning: a claim names a StorageClass, a CSI driver creates a fresh volume on demand, and a PV object appears automatically. Static provisioning reverses the order. The storage is created first, outside OpenShift or by an earlier process. Then an admin describes it to the cluster with a **PersistentVolume** (PV) object. The PV sits in a pool with status `Available` until a claim that fits comes along.

A PV is cluster scoped, so creating one needs cluster level rights, usually `cluster-admin` or a custom role that allows `create` on `persistentvolumes`. A PVC lives inside a project. That split is deliberate: the platform team decides what storage exists, and application teams only ask for it.

---

## 2. Static or Dynamic: When Each One Fits

Most new workloads should use dynamic provisioning. Static provisioning still wins in a few real cases, and Advik's migration was one.

| Point | Static provisioning | Dynamic provisioning |
|---|---|---|
| Who creates the volume | An admin, before any claim exists | The CSI driver, when a claim arrives |
| Data on day one | Whatever is already on the storage | Empty |
| storageClassName | Usually an empty string, or a label class with no provisioner | A real StorageClass such as thin-csi or gp3-csi |
| Default reclaim policy | Retain for a hand made PV | Taken from the StorageClass, usually Delete |
| Good fit | Existing NFS exports, migrated disks, restored volumes, local disks | New apps, databases created fresh, CI workspaces |
| Main cost | Manual work and tracking for every PV | Less control over where data lands |

Both styles live side by side. Advik's cluster kept `thin-csi` as the default class and used hand made PVs only for legacy shares.

---

## 3. How Binding Works

Binding is done by the PersistentVolume controller inside `kube-controller-manager`. It watches for unbound claims and looks for a PV that satisfies every condition below. When it finds one, it writes the PVC name into the PV's `spec.claimRef` and the PV name into the PVC's `spec.volumeName`. From then on the pair is linked one to one.

![Binding flow in two rows. First row from left to right: the admin creates a PV that points at existing storage, the PV is Available and waits in the pool, and a team creates a PVC asking for size and mode. Second row: the PV controller matches storage class, access modes, size and name, highlighted in yellow. Then the PV and PVC are bound one to one. Finally the pod mounts the claim and the old data is there, shown as the black outcome node.](../images/openshift-static-provisioning/1796024637080-269080558.png)

*A static PV waits in the pool until a claim that fits every rule arrives.*

- **Storage class:** the PVC's `storageClassName` must equal the PV's exactly. An empty string only matches PVs with no class.
- **Access modes:** every mode the claim asks for, such as `ReadWriteMany`, must be listed on the PV.
- **Size:** the PV's capacity must be equal to or larger than the request. Among several fits, the smallest one wins.
- **Volume mode:** `Filesystem` claims bind to `Filesystem` PVs, `Block` to `Block`.
- **Selector and name:** if the claim has a label `selector` or a `volumeName`, the PV must match those too.

One surprise for beginners: if a claim asks for 100Gi and the only fitting PV is 2Ti, the claim binds to the whole 2Ti. A PV is never split between claims, so oversized static PVs waste storage.

---

## 4. Writing a Static NFS PersistentVolume

This is the PV Advik should have created on the first day. It describes the existing NFS export so that OpenShift can mount it.

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: claims-archive-pv
  labels:
    app: claims-archive
spec:
  capacity:
    storage: 2Ti
  volumeMode: Filesystem
  accessModes:
    - ReadWriteMany
  persistentVolumeReclaimPolicy: Retain
  storageClassName: ""
  mountOptions:
    - nfsvers=4.1
    - hard
  nfs:
    server: 10.20.4.15
    path: /exports/claims-archive
```

*A cluster scoped PV that points at an NFS export that already holds 1.8 TB of documents.*

- **capacity.storage:** a label for matching, not a quota. NFS does not enforce it, so set it close to the real export size.
- **accessModes:** `ReadWriteMany` because three app replicas on different nodes read the same files.
- **persistentVolumeReclaimPolicy: Retain:** if the claim is ever deleted, the data on the filer stays untouched.
- **storageClassName: "":** marks this PV as classless so only claims that also say empty string can bind to it.
- **mountOptions:** passed to the mount on the node. `hard` makes reads wait for the server instead of failing during a filer failover.
- **nfs.server and nfs.path:** the filer address and export path. Every worker node must be allowed by the export rules.

```bash
oc create -f claims-archive-pv.yaml
oc get pv claims-archive-pv
```

*Run as a cluster admin. A freshly created static PV starts as Available.*

```plaintext
persistentvolume/claims-archive-pv created
NAME                CAPACITY   ACCESS MODES   RECLAIM POLICY   STATUS      CLAIM   STORAGECLASS   VOLUMEATTRIBUTESCLASS   REASON   AGE
claims-archive-pv   2Ti        RWX            Retain           Available                          <unset>                          6s
```

That output is from an OpenShift 4.16 cluster; the STORAGECLASS column is blank because the class is an empty string.

---

## 5. The Claim That Binds to It

Here is the trap that hit Advik. If a PVC leaves out `storageClassName` entirely, an admission plugin fills in the cluster's default class before the claim is saved. The claim then goes to the CSI driver for a new volume and never even looks at the static PV. You must write the empty string on purpose.

![Decision tree for the storageClassName field on a PVC, from a black header node. If the field is left out, shown in grey, the default class is added and the result is a new empty volume through dynamic provisioning. If it is an empty string, shown in yellow, only PVs with no class are considered, and the claim binds to the static PV with the existing data mounted, also in yellow. If it is a named class, PVs of that class are tried first.](../images/openshift-static-provisioning/1796024637966-169758205.png)

*Leaving the field out and writing an empty string look similar but behave in opposite ways.*

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: claims-archive
  namespace: claims
spec:
  accessModes:
    - ReadWriteMany
  storageClassName: ""
  volumeName: claims-archive-pv
  resources:
    requests:
      storage: 2Ti
```

*The empty class keeps the default class away, and volumeName points the claim at one exact PV.*

`volumeName` pins the claim to that PV. The other half of the pin goes on the PV: a `claimRef` reserves it for one claim, so a different team's claim cannot grab it first.

```yaml
spec:
  claimRef:
    namespace: claims
    name: claims-archive
```

*Added under spec in claims-archive-pv.yaml. Now only the claim named claims-archive in the claims project can bind.*

```bash
oc apply -f claims-archive-pvc.yaml
oc get pvc claims-archive -n claims
```

```plaintext
persistentvolumeclaim/claims-archive created
NAME             STATUS   VOLUME              CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
claims-archive   Bound    claims-archive-pv   2Ti        RWX                           <unset>                 4s
```

If nothing matches, the claim stays `Pending`. `oc describe pvc claims-archive -n claims` then shows an event like this one, which is the first thing to read:

```plaintext
Events:
  Type    Reason         Age               From                         Message
  ----    ------         ----              ----                         -------
  Normal  FailedBinding  9s (x3 over 38s)  persistentvolume-controller  no persistent volumes available for this claim and no storage class is set
```

---

## 6. Existing Cloud Disks and Local Disks

NFS is the classic case, but the same idea works for any storage a CSI driver can mount. Say a team restores a 200 GiB database disk from an EBS snapshot on an OpenShift cluster in AWS Mumbai. A static PV hands that exact disk to the new database pod.

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: ledger-db-pv
spec:
  capacity:
    storage: 200Gi
  volumeMode: Filesystem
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

*A static CSI PV for an existing EBS volume. The node affinity keeps the pod in the zone where the disk lives.*

- **csi.driver:** the CSI driver name, here the AWS EBS driver that OpenShift on AWS installs.
- **csi.volumeHandle:** the ID of the existing volume. The driver attaches exactly this disk.
- **capacity:** should match the real disk size, since nothing resizes it at bind time.
- **nodeAffinity:** an EBS volume lives in one Availability Zone, so pods must run on nodes in that zone.

Local disks are another static case. The **Local Storage Operator** watches a `LocalVolume` resource, finds the listed disks on each node and creates one PV per disk with node affinity. It is still static provisioning, just automated by an operator instead of typed by hand.

---

## 7. Advik's Migration, Done Properly

On Tuesday night Advik tried again with a plan the storage team signed off on. The cut over took 14 minutes and nobody on the claims desk noticed.

1. **Confirm the export:** the storage team allowed every worker node subnet on `/exports/claims-archive` and shared the owning group ID, 5555.
2. **Create the PV:** `claims-archive-pv` with an empty class, `Retain` and a `claimRef` to the claims project.
3. **Create the PVC:** empty class plus `volumeName`, then wait for `Bound`.
4. **Fix group access:** add `supplementalGroups: [5555]` to the pod security context so the app user can read the files. The default `restricted-v2` SCC allows this.
5. **Deploy and check:** count files from inside a pod before switching the route.
6. **Delete the mistake:** remove the empty dynamic claim from Saturday so its 2Ti VMware disk is released.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="claims"
pvc="claims-archive"

oc apply -f claims-archive-pv.yaml
oc apply -f claims-archive-pvc.yaml
oc wait --for=jsonpath='{.status.phase}'=Bound "pvc/${pvc}" -n "${ns}" --timeout=60s
oc rollout status deploy/claims-viewer -n "${ns}" --timeout=180s
oc exec -n "${ns}" deploy/claims-viewer -- sh -c 'find /data -type f | wc -l'
```

*Advik's cut over script. It stops at the first failure because of set -euo pipefail.*

```plaintext
persistentvolume/claims-archive-pv created
persistentvolumeclaim/claims-archive created
persistentvolumeclaim/claims-archive condition met
deployment "claims-viewer" successfully rolled out
4213876
```

> 💡 **What changed**
> 
> Same cluster, same filer, same app. The difference was one line: storageClassName set to an empty string, plus a PV that described storage which already existed. The claim stopped asking OpenShift to make something new and started asking for something specific.

---

## 8. Common Myths

**✅ Pros**

- Reality: static provisioning is still the right way to mount existing NFS exports and restored disks.
- Reality: an empty string and a missing field are different; only the empty string skips the default class.
- Reality: a PV binds to exactly one claim, and the whole PV goes to it.
- Reality: capacity on an NFS PV is only used for matching; the filer enforces real limits.

**❌ Cons**

- Myth: static provisioning is outdated and nobody uses it on OpenShift 4.
- Myth: leaving storageClassName out means no storage class.
- Myth: several small claims can share one big static PV.
- Myth: writing 2Ti on an NFS PV stops the app from writing more.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving storageClassName out of the PVC | The default class makes a new empty volume | Write storageClassName: "" explicitly |
| Access modes that do not overlap | The claim stays Pending forever | List every mode the claim needs on the PV |
| No claimRef on a shared pool | Another project grabs the PV first | Reserve it with claimRef and volumeName |
| Oversized static PVs | A 100Gi request swallows a 2Ti PV | Size PVs close to real needs |
| Delete policy on precious data | Deleting the claim can wipe the storage | Use Retain for hand made PVs |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is static provisioning? | Admin creates PVs for existing storage first, claims bind to them later |
| When would you choose it? | Existing NFS data, migrated or restored disks, local disks, strict placement |
| Why is my PVC bound to an empty disk? | storageClassName missing, so the default class provisioned a new volume |
| How do you bind a claim to one exact PV? | volumeName on the PVC and claimRef on the PV |
| What decides which PV a claim gets? | Class, access modes, size, volume mode, selector; smallest fit wins |

#### A weak answer and a strong one

> Static provisioning is when you create the PV yourself instead of using a storage class.

> Static provisioning is when a cluster admin creates PV objects for storage that already exists, like an NFS export or a restored EBS disk, and claims bind to them by class, access mode and size. The key detail is that the PVC needs storageClassName set to an empty string, because leaving it out lets the default class create a new empty volume. I pin important PVs with claimRef and volumeName and keep them on Retain. I learnt this the hard way when a migrated app came up with zero documents.

---

## 11. Try This Today

Creating PVs needs cluster admin rights, so use OpenShift Local, free with a Red Hat developer account.

- **Create a PV:** write a small `hostPath` PV of 1Gi with `storageClassName: ""` and `ReadWriteOnce`, then `oc get pv` and check it is Available.
- **Create two claims:** one PVC with the empty class and one with the field left out, then compare which one binds to your PV.
- **Read the events:** make a third claim ask for `ReadWriteMany` and read `oc describe pvc` to see why it stays Pending.
- **Release it:** delete the bound claim and watch the PV move to Released with `oc get pv -w`.

---

## 12. Key Takeaways

- Static provisioning means an admin creates PVs for storage that already exists, and claims bind to them later.
- Binding needs a matching class, access modes, volume mode and enough capacity; the smallest fitting PV wins.
- A PVC without storageClassName gets the default class; write an empty string to reach classless static PVs.
- Pin a claim to one PV with volumeName on the PVC and claimRef on the PV.
- Hand made PVs default to Retain, which protects existing data when claims are deleted.
- Next up is **Access modes**, which explains ReadWriteOnce, ReadOnlyMany, ReadWriteMany and ReadWriteOncePod and why a claim stays Pending when they do not match.
