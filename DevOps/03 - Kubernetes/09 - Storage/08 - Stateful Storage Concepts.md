# Stateful Storage Concepts

*Kubernetes › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-stateful-storage-concepts

Esha was a platform engineer at a logistics startup in Pune that ran a rider app for about 2,400 delivery riders. Everything lived on one Amazon EKS cluster in the Mumbai region, six worker nodes spread across three Availability Zones. The order tracking database was a single PostgreSQL Pod, created months ago from a Deployment with one 50 GB PersistentVolumeClaim, because a blog post had shown it that way.

One Tuesday night Esha started a routine node group upgrade. The two nodes in `ap-south-1a` were drained one after the other. The Postgres Pod was evicted, and its replacement sat in *Pending* for 41 minutes with an event saying `volume node affinity conflict`. Riders could not mark orders as delivered, and support got more than 600 tickets. The disk was fine. It was just stuck in a zone where no node was free. That night Esha realised that running a database on Kubernetes means understanding where data actually lives.

![Map of this topic. A black header node reads Stateful Storage Concepts and points to six parts. Stateless vs stateful, who owns the data. Hands on, PVCs, zones and snapshots. The storage chain, Pod, PVC, PV and disk. Storage at work, Esha's upgrade night. StatefulSets, stable names and their own disks. Interview questions, what they really ask.](../images/kubernetes-stateful-storage-concepts/1796028685987-147097283.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Stateful Storage Means

> 💡 **In one line**
> 
> Stateful storage is data that belongs to one specific replica of an app and must survive restarts, rescheduling and upgrades, so Kubernetes has to keep that replica and its disk paired forever.

Everything in this module so far, volumes, PersistentVolumes, PersistentVolumeClaims, StorageClasses, access modes and reclaim policies, was a building block. This topic puts them together. The question is simple: when a Pod dies and comes back, does it need its old data, and does it need *its own* data rather than any copy?

For a web API the answer is no. For PostgreSQL, Kafka, Elasticsearch, Redis with persistence or etcd, the answer is yes. Those are **stateful workloads**, and they change how you think about Pods, nodes and even zones.

#### Stateless and stateful side by side

| Question | Stateless app (order API) | Stateful app (PostgreSQL) |
|---|---|---|
| Are replicas interchangeable? | Yes, any replica can serve any request | No, each replica owns its own data |
| What happens to local data on restart? | Nothing important is lost | Data must come back exactly as it was |
| Usual controller | Deployment | StatefulSet or an operator |
| Pod names | Random, like order-api-7c9f6-x2kqp | Stable, like postgres-0 and postgres-1 |
| Storage | None, or a shared read only volume | One PVC per replica, usually ReadWriteOnce |
| Can it move to any node? | Yes | Only to nodes that can reach its disk |
| Scaling | Add replicas freely | Replication and failover are the app's job |

The last two rows are the ones that bite people. A block disk such as Amazon EBS, Azure Disk or a Google Compute Engine persistent disk lives in one zone. A Pod that uses it can only run in that zone. Kubernetes respects that rule strictly, which is exactly what kept Esha's Pod in Pending.

---

## 2. The Storage Chain Under a Stateful Pod

Every stateful Pod sits on top of the same chain of objects. Knowing each link tells you where to look when something breaks.

![The storage chain from top to bottom. Pod postgres-0 mounts a volume called data. It uses PVC data-postgres-0, which asks for 50Gi with ReadWriteOnce. The PVC is bound to a PersistentVolume, highlighted in yellow, which is pinned to one zone. The PersistentVolume was created by the StorageClass and the CSI driver ebs.csi.aws.com, which makes disks. At the bottom is the real disk, an EBS gp3 volume in ap-south-1a.](../images/kubernetes-stateful-storage-concepts/1796028686670-889366881.png)

*The Pod only knows its claim. The claim knows its volume. The volume knows the real disk and its zone.*

- **PersistentVolumeClaim (PVC):** the request: size, access mode and StorageClass. It lives in a namespace, like the Pod.
- **PersistentVolume (PV):** the cluster wide object that represents one real disk. Once bound, a PV belongs to exactly one PVC.
- **StorageClass:** the recipe that tells a CSI driver what kind of disk to create, and when.
- **CSI driver:** the plugin that talks to the storage system. On EKS it is the Amazon EBS CSI driver, `ebs.csi.aws.com`.
- **Node affinity on the PV:** a rule the driver writes into the PV saying which zone the disk is in. The scheduler must obey it.

---

## 3. StatefulSets: Stable Names and a Disk Each

A Deployment treats Pods as cattle. A **StatefulSet** gives each Pod a fixed identity: a name with an ordinal (`postgres-0`), a stable DNS name through a headless Service, and its own PVC created from `volumeClaimTemplates`. Here is the manifest Esha moved to.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: postgres
  namespace: logistics
spec:
  clusterIP: None
  selector:
    app: postgres
  ports:
    - name: pg
      port: 5432
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: postgres
  namespace: logistics
spec:
  serviceName: postgres
  replicas: 1
  selector:
    matchLabels:
      app: postgres
  persistentVolumeClaimRetentionPolicy:
    whenDeleted: Retain
    whenScaled: Retain
  template:
    metadata:
      labels:
        app: postgres
    spec:
      terminationGracePeriodSeconds: 60
      containers:
        - name: postgres
          image: postgres:17
          ports:
            - containerPort: 5432
              name: pg
          env:
            - name: PGDATA
              value: /var/lib/postgresql/data/pgdata
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: postgres-auth
                  key: password
          volumeMounts:
            - name: data
              mountPath: /var/lib/postgresql/data
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes:
          - ReadWriteOnce
        storageClassName: gp3-retain
        resources:
          requests:
            storage: 50Gi
```

*A headless Service plus a StatefulSet. `volumeClaimTemplates` creates one PVC per replica, named `data-postgres-0`, `data-postgres-1` and so on.*

- **clusterIP: None:** makes the Service headless, so each Pod gets a DNS name like `postgres-0.postgres.logistics.svc.cluster.local`.
- **volumeClaimTemplates:** the PVC name is template name, StatefulSet name and ordinal joined with dashes.
- **persistentVolumeClaimRetentionPolicy:** GA since Kubernetes 1.32. `Retain` keeps PVCs when the StatefulSet is deleted or scaled down. `Delete` removes them.
- **PGDATA subfolder:** a fresh ext4 disk has a `lost+found` folder at its root, and the postgres:17 image refuses to initialise a non empty directory, so data goes one level down.

A StatefulSet also never runs two Pods with the same identity at once. It deletes `postgres-0` before it creates the new `postgres-0`, which avoids the Multi-Attach errors a Deployment with surge settings can hit on a ReadWriteOnce disk.

---

## 4. Zones, Topology and WaitForFirstConsumer

The StorageClass decides when and where a disk gets created. This is the one Esha uses now.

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

*A gp3 StorageClass for the Amazon EBS CSI driver that keeps disks after release and waits for the Pod before choosing a zone.*

- **volumeBindingMode: WaitForFirstConsumer:** the disk is created only after the scheduler has picked a node, so it lands in the same zone as the Pod. With `Immediate`, the disk can be created in a zone where the Pod later cannot fit.
- **reclaimPolicy: Retain:** when a PVC is deleted, the PV and the real disk stay. Someone has to clean them up, but nobody loses a database by deleting the wrong claim.
- **allowVolumeExpansion: true:** lets you grow a PVC later by raising `spec.resources.requests.storage`. You can grow, never shrink.

WaitForFirstConsumer fixes where a *new* disk is born. It cannot move an existing disk. Once a PV exists in `ap-south-1a`, its Pod can only run on nodes in `ap-south-1a`, so that zone must always have room.

---

## 5. Seeing It on a Real Cluster

The outputs below are from an EKS 1.33 cluster in the Mumbai region; your names and ages will differ.

#### Which claims exist and what are they bound to?

```bash
kubectl get pvc -n logistics
kubectl get pv
```

```plaintext
NAME              STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
data-postgres-0   Bound    pvc-3f1c9a2e-8b7d-4e51-9c0a-6d2f1e7b4a10   50Gi       RWO            gp3-retain     <unset>                 12d

NAME                                       CAPACITY   ACCESS MODES   RECLAIM POLICY   STATUS   CLAIM                       STORAGECLASS   VOLUMEATTRIBUTESCLASS   REASON   AGE
pvc-3f1c9a2e-8b7d-4e51-9c0a-6d2f1e7b4a10   50Gi       RWO            Retain           Bound    logistics/data-postgres-0   gp3-retain     <unset>                          12d
```

#### Which zone is the disk pinned to?

```bash
kubectl get pv pvc-3f1c9a2e-8b7d-4e51-9c0a-6d2f1e7b4a10 -o jsonpath='{.spec.nodeAffinity.required.nodeSelectorTerms[0].matchExpressions[0].values[0]}{"\n"}'
kubectl get nodes -L topology.kubernetes.io/zone
```

```plaintext
ap-south-1a
NAME                                         STATUS   ROLES    AGE   VERSION               ZONE
ip-10-0-11-42.ap-south-1.compute.internal    Ready    <none>   3d    v1.33.4-eks-a737599   ap-south-1a
ip-10-0-12-87.ap-south-1.compute.internal    Ready    <none>   3d    v1.33.4-eks-a737599   ap-south-1a
ip-10-0-21-15.ap-south-1.compute.internal    Ready    <none>   3d    v1.33.4-eks-a737599   ap-south-1b
ip-10-0-22-63.ap-south-1.compute.internal    Ready    <none>   3d    v1.33.4-eks-a737599   ap-south-1b
ip-10-0-31-9.ap-south-1.compute.internal     Ready    <none>   3d    v1.33.4-eks-a737599   ap-south-1c
ip-10-0-32-140.ap-south-1.compute.internal   Ready    <none>   3d    v1.33.4-eks-a737599   ap-south-1c
```

#### What Esha saw on the bad night

```bash
kubectl get events -n logistics --field-selector reason=FailedScheduling
```

```plaintext
LAST SEEN   TYPE      REASON             OBJECT                         MESSAGE
38m         Warning   FailedScheduling   pod/postgres-6d8b9c7f5-k2wqz   0/6 nodes are available: 2 node(s) were unschedulable, 4 node(s) had volume node affinity conflict. preemption: 0/6 nodes are available: 6 Preemption is not helpful for scheduling.
```

Read it slowly: two nodes were cordoned for the upgrade, and the other four were in the wrong zones. The Pod had nowhere legal to go. When a Pod moves the normal way, the StatefulSet flow looks like this.

![Flow in two rows. Top row: the node is drained and postgres-0 is evicted, the StatefulSet recreates postgres-0, and the same PVC data-postgres-0 is reused, highlighted in yellow. Bottom row: the scheduler considers only nodes in that zone, the zone of the disk, highlighted in yellow, then the CSI driver attaches and mounts the disk and the old data is back.](../images/kubernetes-stateful-storage-concepts/1796028687351-981097249.png)

*The Pod changes. The claim, the disk and the zone do not.*

---

## 6. Protecting the Data: Disruptions and Snapshots

A disk that survives restarts is not a backup. If someone runs `DROP TABLE`, the disk faithfully keeps the damage. Esha added two more pieces.

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: postgres
  namespace: logistics
spec:
  minAvailable: 1
  selector:
    matchLabels:
      app: postgres
```

*A PodDisruptionBudget. With one replica and minAvailable 1, kubectl drain stops and waits instead of evicting the database without warning.*

```yaml
apiVersion: snapshot.storage.k8s.io/v1
kind: VolumeSnapshot
metadata:
  name: postgres-0-nightly
  namespace: logistics
spec:
  volumeSnapshotClassName: ebs-snapclass
  source:
    persistentVolumeClaimName: data-postgres-0
```

*A VolumeSnapshot of the claim. It needs the external snapshot controller, its CRDs and a VolumeSnapshotClass for the EBS CSI driver installed in the cluster.*

> **Note**
> 
> Disk snapshots are crash consistent, like pulling the power cable. For databases, also take logical backups such as pg_dump, or use an operator like CloudNativePG that streams WAL to object storage, and test a restore at least once a month.

---

## 7. Esha's Upgrade, Done Properly

Three weeks later the same node group upgrade took one planned minute of downtime, announced in advance.

1. **Move to a StatefulSet:** take a pg_dump, create the StatefulSet with the `gp3-retain` class, restore, and switch the app's connection string to `postgres-0.postgres.logistics.svc.cluster.local`.
2. **Keep capacity per zone:** one managed node group per Availability Zone, so upgrading `ap-south-1a` always adds a new 1a node before removing an old one.
3. **Let the PDB stop the drain:** the drain pauses on the database node, and Esha moves the Pod in a quiet window with `kubectl delete pod postgres-0`.
4. **Check the reattach:** `kubectl get pod postgres-0 -o wide` shows Running on a new 1a node within about 50 seconds.
5. **Snapshot before and after:** a VolumeSnapshot plus a pg_dump to Amazon S3 every night.

> 💡 **What changed**
> 
> The disk was never the problem. Esha stopped treating the database like a stateless Pod and started planning around the three facts of stateful storage: the replica has a fixed identity, its disk is pinned to a zone, and a live disk is not a backup.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes runs databases well when you plan identity, zones and backups.
- Reality: a PV keeps data across restarts, but deletes and corruption need real backups.
- Reality: a StatefulSet gives identity and storage; replication still comes from the database or an operator.
- Reality: ReadWriteOnce means one node, and ReadWriteOncePod means exactly one Pod.

**❌ Cons**

- Myth: never run anything stateful on Kubernetes.
- Myth: a PersistentVolume is the same as a backup.
- Myth: setting replicas: 3 on a Postgres StatefulSet gives you a replicated cluster.
- Myth: ReadWriteOnce means only one Pod can ever use the volume.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a database as a Deployment | Surge rollouts hit Multi-Attach errors and identity is lost | Use a StatefulSet or a database operator |
| StorageClass with Immediate binding | Disk lands in a zone where the Pod cannot fit | Use WaitForFirstConsumer for zonal disks |
| Reclaim policy Delete on production data | Deleting the PVC deletes the real disk | Use Retain for databases and clean up by hand |
| Only one zone with spare nodes | Pod stays Pending with volume node affinity conflict | Keep capacity in every zone that holds disks |
| Treating snapshots as the only backup | Restores fail or miss recent writes | Add logical backups and test restores |
| Mounting PGDATA at the disk root | Postgres refuses the folder because of lost+found | Point PGDATA at a subfolder |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Stateless vs stateful workload? | Interchangeable replicas vs replicas that own data and identity |
| What does a StatefulSet add over a Deployment? | Ordinal names, headless Service DNS, volumeClaimTemplates, ordered rollout, at most one Pod per identity |
| Why is a Pod Pending with volume node affinity conflict? | Zonal disk, no schedulable node in that zone, fix capacity or topology |
| What does WaitForFirstConsumer do? | Delays disk creation until a node is chosen, so the zone matches |
| Is a PersistentVolume a backup? | No, add snapshots plus app level backups and restore tests |

#### A weak answer and a strong one

> A StatefulSet is used for databases because it keeps the data safe.

> A StatefulSet gives each replica a fixed name like postgres-0, a stable DNS entry through a headless Service and its own PVC from volumeClaimTemplates, so the same data follows the same replica. The disk is usually zonal, so I use WaitForFirstConsumer and keep node capacity in each zone. It does not replicate data or back it up. I once fixed a Postgres Pod stuck on volume node affinity conflict during an EKS upgrade by adding a node group per zone and a PDB.

The strong answer explains what the StatefulSet does and does not do, names the zone trap, and ends with a real incident.

---

## 11. Try This Today

Use a free local cluster. kind ships a default StorageClass called `standard` that uses the local path provisioner with WaitForFirstConsumer.

- **Create a cluster:** `kind create cluster --name storage-lab`, then `kubectl get storageclass`.
- **Deploy the StatefulSet:** copy the manifest above, change `storageClassName` to `standard` and the size to 1Gi, create the `logistics` namespace and the `postgres-auth` Secret, then apply it.
- **Write data:** `kubectl exec -it postgres-0 -n logistics -- psql -U postgres -c "CREATE TABLE t(id int); INSERT INTO t VALUES (1);"`
- **Kill the Pod:** `kubectl delete pod postgres-0 -n logistics`, wait for Running, and query the table again. The row is still there.
- **Scale down and up:** scale to 0 and back to 1, then check that `data-postgres-0` was kept and reused.

---

## 12. Key Takeaways

- Stateful storage belongs to one replica and must follow it through restarts and moves.
- The chain is Pod, PVC, PV, StorageClass with a CSI driver, and the real disk.
- StatefulSets give stable names, stable DNS and one PVC per replica, and keep PVCs by default.
- Zonal disks pin Pods to a zone, so use WaitForFirstConsumer and keep capacity in every zone.
- A live disk is not a backup; combine snapshots, logical backups and tested restores.
- Next up is **Namespaces**, which shows how to split one cluster into separate spaces for teams, apps and environments.
