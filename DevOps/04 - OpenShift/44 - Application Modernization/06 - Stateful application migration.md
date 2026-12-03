# Stateful application migration

*OpenShift › Application Modernization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-stateful-application-migration

Kabir was a platform engineer at a general insurance company in Pune. The claims document service ran on two RHEL virtual machines in the company data centre. Agents uploaded claim forms, hospital bills and car photos, about 6,000 files a day, onto an NFS share at `/data/claims`. After eight years the share held 240 GB across a little over 1.8 lakh files. Logged in sessions lived in the memory of each VM.

The modernization plan said: move it to the new OpenShift cluster by the end of the quarter. Kabir built a container image, wrote a Deployment with three replicas and showed it in UAT. Then a routine rollout replaced the pods, and 412 test uploads vanished, because they had been written inside the container file system. Agents also kept getting logged out, since each request could land on a different pod that had never heard of their session. The code was ready. The state was not.

![Map of this topic. At the top is Stateful application migration. Below it are six parts: find the state, meaning files, sessions and logs. Storage, meaning PVCs and access modes. StatefulSets, with stable names and their own disks. Moving data with oc rsync in two passes. Cluster to cluster tools: MTC, OADP and MTV. And interview questions, what they ask.](../images/openshift-stateful-application-migration/1796022633961-1448343.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Stateful Migration Really Means

> 💡 **In one line**
> 
> Stateful application migration is moving an application together with the data it keeps between requests, such as uploaded files, sessions, caches and queues, onto OpenShift so that nothing is lost when pods restart, scale or move to another node.

A pod on OpenShift is disposable. Its container file system is thrown away whenever the pod is replaced, and rollouts, node drains and autoscaling replace pods all the time. A stateful app cannot accept that.

So the migration is really two jobs: give the state a proper home on the cluster, then move the existing data there with a short, planned cutover.

---

## 2. Find Every Piece of State First

Before writing any YAML, Kabir listed everything the app wrote anywhere.

| Kind of state | Example in the claims app | Where it should live on OpenShift |
|---|---|---|
| Uploaded files | 240 GB of PDFs and photos in /data/claims | A ReadWriteMany PVC, or object storage if the code can change |
| User sessions | Logged in agents, kept in VM memory | A shared store such as Redis, so any pod can serve any agent |
| Local cache | Thumbnail cache in /tmp/thumbs | emptyDir; it can be rebuilt, so it does not need to survive |
| Database | PostgreSQL on a separate server | Leave it where it is for now, or move it as its own project |
| Logs | Files in /var/log/claims | Write to stdout; the cluster logging stack collects them |

Only the uploaded files truly need persistent storage. The rest moves out of the pod or becomes throwaway.

---

## 3. Storage on OpenShift: StorageClass, PVC and Access Modes

Pods ask for storage through a **PersistentVolumeClaim** (PVC). The claim names a **StorageClass**, and the class's provisioner creates a **PersistentVolume** (PV) behind it. On Kabir's cluster the storage came from OpenShift Data Foundation, which is built on Ceph. This output is from an OpenShift 4 cluster with ODF; your list will match your own storage.

```bash
oc get storageclass
```

```plaintext
NAME                                    PROVISIONER                             RECLAIMPOLICY   VOLUMEBINDINGMODE   ALLOWVOLUMEEXPANSION   AGE
ocs-storagecluster-ceph-rbd (default)   openshift-storage.rbd.csi.ceph.com      Delete          Immediate           true                   212d
ocs-storagecluster-ceph-rgw             openshift-storage.ceph.rook.io/bucket   Delete          Immediate           false                  212d
ocs-storagecluster-cephfs               openshift-storage.cephfs.csi.ceph.com   Delete          Immediate           true                   212d
openshift-storage.noobaa.io             openshift-storage.noobaa.io/obc         Delete          Immediate           false                  212d
```

The access mode is the most important choice in the claim.

- **ReadWriteOnce (RWO):** the volume is mounted read write by one node at a time. Block storage like Ceph RBD, AWS EBS or Azure Disk works this way.
- **ReadWriteMany (RWX):** many pods on many nodes mount it read write together. File storage like CephFS, NFS, Azure Files or Amazon EFS gives you this.
- **ReadWriteOncePod (RWOP):** only one pod in the whole cluster can mount it.

Three replicas share the uploads, so Kabir asked for RWX on CephFS, with room to grow.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: claims-docs
  namespace: claims
spec:
  accessModes:
    - ReadWriteMany
  storageClassName: ocs-storagecluster-cephfs
  resources:
    requests:
      storage: 400Gi
```

*A shared claim for the uploaded documents. Asking for 400Gi leaves room for about two more years of growth.*

The Deployment then mounts the claim where the app already expects its files, so the code does not change at all.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-docs
  namespace: claims
spec:
  replicas: 3
  selector:
    matchLabels:
      app: claims-docs
  template:
    metadata:
      labels:
        app: claims-docs
    spec:
      containers:
        - name: app
          image: image-registry.openshift-image-registry.svc:5000/claims/claims-docs:2.4.1
          ports:
            - containerPort: 8080
          env:
            - name: SESSION_STORE_URL
              value: redis://redis-0.redis.claims.svc.cluster.local:6379
          volumeMounts:
            - name: docs
              mountPath: /data/claims
            - name: thumbs
              mountPath: /tmp/thumbs
      volumes:
        - name: docs
          persistentVolumeClaim:
            claimName: claims-docs
        - name: thumbs
          emptyDir: {}
```

*The uploads survive on the PVC, the thumbnail cache lives in a throwaway emptyDir, and sessions go to Redis.*

---

## 4. StatefulSets for Things That Need Their Own Disk

A Deployment treats every pod as identical. Redis, which now held the sessions, needs a stable name and its own disk that follows it around. That is what a **StatefulSet** gives you.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: redis
  namespace: claims
spec:
  clusterIP: None
  selector:
    app: redis
  ports:
    - name: redis
      port: 6379
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: redis
  namespace: claims
spec:
  serviceName: redis
  replicas: 1
  selector:
    matchLabels:
      app: redis
  template:
    metadata:
      labels:
        app: redis
    spec:
      containers:
        - name: redis
          image: registry.redhat.io/rhel9/redis-7:latest
          ports:
            - containerPort: 6379
          volumeMounts:
            - name: data
              mountPath: /var/lib/redis/data
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes:
          - ReadWriteOnce
        storageClassName: ocs-storagecluster-ceph-rbd
        resources:
          requests:
            storage: 10Gi
```

*A headless Service plus a StatefulSet. The volumeClaimTemplates section creates one PVC per pod.*

- **Stable identity:** the pod is always called `redis-0` and is reachable at `redis-0.redis.claims.svc.cluster.local`, even after it is rescheduled.
- **Own volume:** the template creates a PVC called `data-redis-0`. If the pod moves to another node, the same volume is attached again.
- **Volumes are kept:** deleting or scaling down the StatefulSet does not delete its PVCs by default, so data is not lost by accident.

![Storage layout of the migrated app from top to bottom. The Deployment claims-docs runs 3 pods of stateless code and mounts the PVC claims-docs, ReadWriteMany, 400Gi, highlighted in yellow. The StatefulSet redis runs pod redis-0 with a stable name and owns the PVC data-redis-0, ReadWriteOnce, 10Gi, also in yellow. The claims-docs PVC is backed by a CephFS volume, a shared file system. The data-redis-0 PVC is backed by a Ceph RBD volume, a block disk used by one node. Both volumes come from OpenShift Data Foundation, which replicates data across nodes.](../images/openshift-stateful-application-migration/1796022634727-719195751.png)

*Shared files go on RWX file storage. A single owner with its own disk goes on RWO block storage.*

```bash
oc get pvc -n claims
```

```plaintext
NAME           STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS                  VOLUMEATTRIBUTESCLASS   AGE
claims-docs    Bound    pvc-3f9c1a52-7d1e-4b8a-9c11-2a6e0d4f7b90   400Gi      RWX            ocs-storagecluster-cephfs     <unset>                 6m
data-redis-0   Bound    pvc-8b27e4d0-51c3-4f6a-a0d2-9e1b7c3f5a14   10Gi       RWO            ocs-storagecluster-ceph-rbd   <unset>                 4m
```

---

## 5. Moving the Existing Data

An empty volume is only half the job. The 240 GB on the NFS share had to reach the new PVC without a long outage. The trick is two passes: a big copy while the old app runs, then a small copy of what changed during a short freeze.

![Cutover flow in two rows. First row: bulk copy of 240 GB while the app is live, then freeze writes with a maintenance page, highlighted in yellow, then a final delta of only the changed files. Second row: verify counts and checksums, then switch traffic by pointing DNS to the route, highlighted in yellow, and finally live, with the old VMs kept read only.](../images/openshift-stateful-application-migration/1796022635499-20984141.png)

*Most of the data moves while users keep working. The freeze only has to cover the last few changes.*

Kabir used `oc rsync`, which copies between a local folder and a folder inside a running pod. It needs `rsync` inside the container to do incremental copies, so the target was a small helper pod built from a UBI image with rsync installed, mounting the same PVC. It ran from an old VM that already mounted the NFS share.

```bash
oc rsync /data/claims/ rsync-helper:/data/claims -n claims --no-perms
oc rsync /data/claims/ rsync-helper:/data/claims -n claims --no-perms --delete
```

*The first line is the bulk pass. The second line, run during the freeze, copies only what changed and removes files deleted since the first pass.*

The summary lines from rsync, from Kabir's run; your numbers will differ:

```plaintext
sent 257,804,211,532 bytes  received 3,688,104 bytes  43,152,906.47 bytes/sec
total size is 257,698,037,760  speedup is 1.00

sent 612,448,390 bytes  received 4,021,118 bytes  6,483,889.56 bytes/sec
total size is 258,301,220,610  speedup is 421.56
```

The bulk pass took about 100 minutes. The final pass moved only 612 MB and finished in under two minutes, which is why the freeze window could be 20 minutes instead of a whole night.

#### Verify before you switch

```bash
find /data/claims -type f | wc -l
oc exec -n claims rsync-helper -- sh -c 'find /data/claims -type f | wc -l'
```

*Count files on both sides. For critical data, also compare sha256sum lists for a sample folder.*

```plaintext
184312
184312
```

#### Watch the file ownership

Under the default `restricted-v2` security context constraint, OpenShift runs pods with a random user ID taken from the namespace's range, not as root. Files copied in are owned by that user. The `--no-perms` flag stops strict modes from the VM, such as 0600 files owned by root, from being copied across and locking the app out.

```bash
oc get namespace claims -o jsonpath='{.metadata.annotations.openshift\.io/sa\.scc\.uid-range}{"\n"}'
```

```plaintext
1000680000/10000
```

> **Note**
> 
> Never fix a permission error by granting the anyuid SCC so the app can run as root. Fix ownership on the volume instead, and keep the app running as a normal user.

---

## 6. Tools for Bigger Moves

Other situations have better tools than `oc rsync`.

| Tool | Best for | How it moves data |
|---|---|---|
| oc rsync | Files from a VM or server into a PVC | rsync over the API server into a running pod |
| Migration Toolkit for Containers (MTC) | Whole namespaces from one OpenShift cluster to another | Copies resources and PV data with direct rsync or through object storage |
| OADP | Backup before cutover, restore into a new cluster | Velero backups with CSI snapshots or Kopia file copies to object storage |
| Migration Toolkit for Virtualization (MTV) | Lifting whole VMs from VMware into OpenShift Virtualization | Copies the VM disks; the app runs unchanged as a VM |

Before the cutover, Kabir backed up the namespace with OADP, the OpenShift API for Data Protection operator, so the team had a clean restore point.

```yaml
apiVersion: velero.io/v1
kind: Backup
metadata:
  name: claims-before-cutover
  namespace: openshift-adp
spec:
  includedNamespaces:
    - claims
  snapshotMoveData: true
  storageLocation: claims-dpa-1
  ttl: 720h0m0s
```

*snapshotMoveData copies the CSI snapshot data out to object storage, so the backup survives even if the cluster storage does not. The backup is kept for 30 days.*

---

## 7. Kabir's Migration, Done Properly

The second attempt was a Sunday morning cutover with a 20 minute freeze.

1. **Inventory:** list every place the app writes, and decide a home for each one.
2. **Move sessions out:** point the app at Redis through `SESSION_STORE_URL` and test logins across all three pods.
3. **Create storage:** apply the RWX PVC and the Redis StatefulSet, and confirm both PVCs show *Bound*.
4. **Bulk copy:** run the first `oc rsync` pass on Friday while agents keep working.
5. **Back up:** create the OADP backup so there is a clean restore point.
6. **Freeze and delta:** show the maintenance page on the VMs, run the second pass with `--delete`, and compare file counts.
7. **Switch:** point DNS at the OpenShift route, watch errors and upload counts for an hour, and keep the VMs read only for two weeks as a fallback.

> 💡 **What changed**
> 
> The container image was the same one that failed in UAT. What changed was treating state as a first class part of the migration: each kind of state got a proper home, and the data moved in two passes with a short freeze and a verified count.

After a full rollout on Monday, all 1,84,312 files were still there and nobody was logged out.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift runs stateful workloads well once the state has a PVC or an external home.
- Reality: an RWO volume can only be used by one node, so three replicas usually need RWX or object storage.
- Reality: a StatefulSet gives identity and per pod volumes; it does not make an app clustered or highly available by itself.

**❌ Cons**

- Myth: containers are only for stateless apps, so stateful ones must stay on VMs.
- Myth: any PVC works for any number of replicas.
- Myth: switching from a Deployment to a StatefulSet makes the app highly available.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing uploads to the container file system | Files vanish on the next rollout or restart | Mount a PVC at the path the app writes to |
| Keeping sessions in pod memory | Users are logged out when requests hit another pod | Move sessions to Redis or another shared store |
| Using RWO storage for several replicas | Pods on other nodes get stuck in ContainerCreating | Use RWX file storage or object storage |
| Copying everything in one pass during downtime | The outage runs for hours | Bulk copy first, then a short delta pass |
| Granting anyuid to fix permission errors | The app runs as root and weakens security | Fix volume ownership and use --no-perms |

---

## 10. Interview Questions on This Topic

This topic shows whether you have done a real migration.

| Question | What a strong answer includes |
|---|---|
| Deployment or StatefulSet, how do you choose? | Stable identity and per pod volumes mean StatefulSet; identical replicas mean Deployment |
| RWO vs RWX? | One node versus many nodes, block versus file storage, examples like Ceph RBD and CephFS |
| How do you move 200 GB with little downtime? | Two pass copy, freeze window, verification, DNS switch, fallback |
| What happens to PVCs when a StatefulSet is deleted? | They are kept by default, so data survives; clean up deliberately |
| How do you migrate between OpenShift clusters? | MTC for namespaces with PV data, OADP for backup and restore |

#### A weak answer and a strong one

> I would just put the app in a StatefulSet and add a volume, then copy the data over during a maintenance window.

> First I would list every kind of state the app keeps. Sessions go to Redis, logs go to stdout and caches become emptyDir. The uploaded files need a PVC, and since three replicas share them it must be RWX, like CephFS. I would copy the data with oc rsync in two passes, bulk first and a small delta during a 20 minute freeze, verify counts, take an OADP backup, then switch DNS and keep the old servers read only as a fallback.

The strong answer separates kinds of state, picks the access mode for a reason and plans a short, reversible cutover.

---

## 11. Try This Today

Prove that pod storage is temporary and PVC storage is not, in about 20 minutes on the free Developer Sandbox for Red Hat OpenShift or OpenShift Local.

- **Create a claim:** apply a 1Gi ReadWriteOnce PVC using the cluster's default storage class, and check it with `oc get pvc`.
- **Run a pod with it:** start a Deployment that mounts the claim at `/data` and also writes a file to `/tmp`.
- **Write two files:** use `oc exec` to create `/data/keep.txt` and `/tmp/lose.txt`.
- **Replace the pod:** run `oc delete pod` on it and wait for the new one.
- **Check:** `/data/keep.txt` is still there and `/tmp/lose.txt` is gone. Then copy a local folder in with `oc rsync` and compare file counts.

---

## 12. Key Takeaways

- Pods are disposable, so any state an app keeps needs a home outside the container file system.
- List every kind of state first: files, sessions, caches, logs, jobs and databases each get their own answer.
- Pick the access mode on purpose: RWO block storage for one owner, RWX file storage for shared folders.
- StatefulSets give stable names and one PVC per pod, and they keep those PVCs when deleted.
- Move data in two passes with oc rsync, verify it, back up with OADP and keep a fallback.
- Next up is **Database migration**, which covers moving the database itself onto OpenShift or a managed service with schema changes and minimal downtime.
