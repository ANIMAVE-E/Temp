# Restore

*OpenShift › Backup & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-restore

Aarav was a DevOps engineer at an edtech company in Hyderabad. On the morning of a national mock test, 38,000 students were due to log in at 11 AM. At 9:20 AM a database migration went wrong and rewrote the `results` table in the production Postgres with bad data. Postgres ran as a StatefulSet in the `exams` namespace on OpenShift, and OADP had taken a backup at 4 AM with the data mover. On paper, recovery was one command.

A teammate ran `velero restore create` against the 4 AM backup. Two minutes later the restore said **Completed**. Everyone relaxed. Then the app showed the same broken results. The restore had skipped every object that still existed, including the Postgres volume, and the only sign was a warning nobody read. By the time anyone noticed, it was 10:10 AM. This lesson follows what Aarav did in the next 50 minutes, and why it worked.

![Map of this topic. A black header node reads Restore and points to six parts. What a restore is, one CR and one backup. The existing object trap, skipped with a warning. How Velero restores, order, remapping and plugins. Volumes and OpenShift, data, routes and hooks. Your first restore, CLI and YAML. And interview questions, what they really ask.](../images/openshift-restore/1796029846986-854946627.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Restore Is

> 💡 **In one line**
> 
> A restore on OpenShift is a Velero Restore object in the openshift-adp namespace that reads one backup from object storage and recreates the selected Kubernetes objects and volume data in the cluster, optionally into different namespaces.

A backup is useless until something reads it back. With OADP, that something is a `Restore` custom resource. It always names exactly one backup, and it can narrow what comes back by namespace, resource type or label, and send it somewhere new with a namespace mapping.

This is different from the etcd restore in the previous lesson. An etcd restore rewinds the entire cluster. An OADP restore brings back chosen objects and volumes and leaves everything else alone. For an application problem like Aarav's, OADP is the right tool.

> Pick the smallest restore that fixes the problem. A namespace beats a cluster, and one database beats a namespace.

---

## 2. How Velero Restores

![Restore flow in two rows. First row, left to right: a Restore CR names one backup. Velero reads manifests and metadata from the bucket. It filters and remaps by namespaces and labels, highlighted in yellow. Second row: objects are created in order, storage and config first. Volume data comes back through a DataDownload or Kopia, highlighted in yellow. Finally the phase is Completed, shown in black, and now you read the warnings.](../images/openshift-restore/1796029848269-798160411.png)

*A restore is the backup flow in reverse, with filtering and remapping in the middle.*

1. **Find the backup** in the BackupStorageLocation and download its manifest tarball.
2. **Apply filters**: included namespaces, resources, label selector, and any namespace mapping.
3. **Run restore plugins**, which adjust objects for the target cluster. The OpenShift plugin handles things like Routes and image references.
4. **Create objects in priority order**: CRDs, namespaces, storage classes, volume snapshot objects, PVs, PVCs, Secrets, ConfigMaps and service accounts come before Pods, so a pod never starts without its storage or config.
5. **Bring back volume data** from a snapshot, the data mover or file system backup.
6. **Set the phase** and record every warning and error.

---

## 3. Your First Restore

Using the same `velero` alias as in the Velero lesson, start by finding the right backup. Backups made by a Schedule carry its name as a label, and the timestamp in the name is in UTC. The output below is from Aarav's cluster; yours will differ.

```bash
alias velero='oc -n openshift-adp exec deployment/velero -c velero -it -- ./velero'
velero backup get --selector velero.io/schedule-name=exams-nightly
```

```plaintext
NAME                           STATUS      ERRORS   WARNINGS   CREATED                         EXPIRES   STORAGE LOCATION   SELECTOR
exams-nightly-20261120223000   Completed   0        0          2026-11-21 04:00:00 +0530 IST   6d        dpa-exams-1        <none>
exams-nightly-20261119223000   Completed   0        0          2026-11-20 04:00:01 +0530 IST   5d        dpa-exams-1        <none>
```

This is the teammate's first attempt, restoring the whole namespace on top of itself:

```bash
velero restore create exams-db-restore-1 --from-backup exams-nightly-20261120223000 --include-namespaces exams
velero restore describe exams-db-restore-1
```

```plaintext
Name:         exams-db-restore-1
Namespace:    openshift-adp

Phase:                       Completed
Total items to be restored:  61
Items restored:              61

Warnings:
  Velero:     <none>
  Cluster:    <none>
  Namespaces:
    exams:  could not restore, PersistentVolumeClaim "data-results-db-0" already exists. Warning: the in-cluster version is different than the backed-up version.
            could not restore, StatefulSet "results-db" already exists. Warning: the in-cluster version is different than the backed-up version.

Backup:  exams-nightly-20261120223000
```

Completed, and nothing useful happened. That brings us to the most important rule of restores.

---

## 4. The Existing Object Trap

By default Velero **never overwrites** an object that already exists. It skips it and writes a warning. That protects you from clobbering live data by accident, and it is exactly what fooled Aarav's team.

![Decision flow for each object in a restore. A black node reads object from the backup. A yellow question asks whether it already exists in the cluster. If no, it is created exactly as backed up. If yes, a second yellow question asks what existingResourcePolicy is set on the Restore. With none, the default, the object is skipped with a warning in describe, shown in grey. With update, Velero tries to patch it, but volume data is untouched.](../images/openshift-restore/1796029849234-202548044.png)

*Restoring over live objects mostly does nothing. Restore into a clean place instead.*

| Situation | What Velero does | What you should do |
|---|---|---|
| Object missing | Creates it from the backup | Nothing extra |
| Object exists, policy none | Skips it with a warning | Delete it first or restore elsewhere |
| Object exists, policy update | Tries to patch it to match the backup | Fine for config; never relies on it for data |
| PVC exists | Keeps the live volume and its data | Restore into a new namespace and copy data |

Even with `existingResourcePolicy: update`, a bound PVC keeps pointing at its current volume. Velero will not swap the data under a running database. To get old data back you need a fresh PVC, which means deleting the old one or restoring into another namespace.

---

## 5. The Restore as YAML

Aarav's second attempt brought back only the Postgres pieces, into a new namespace, so production stayed untouched while the team checked the data.

```yaml
apiVersion: velero.io/v1
kind: Restore
metadata:
  name: exams-db-restore-2
  namespace: openshift-adp
spec:
  backupName: exams-nightly-20261120223000
  includedNamespaces:
    - exams
  namespaceMapping:
    exams: exams-restore
  labelSelector:
    matchLabels:
      app: results-db
  restorePVs: true
  existingResourcePolicy: none
```

- **backupName:** the one backup to read. A restore never mixes backups.
- **namespaceMapping:** creates the objects in `exams-restore` instead of `exams`. Velero creates the new namespace for you.
- **labelSelector:** only objects labelled `app=results-db`. This works because the team labels every Postgres object, including the StatefulSet's volume claim template and its Secret.
- **restorePVs:** brings back volume data, not just the PVC object.
- **existingResourcePolicy:** none is the safe default; the new namespace is empty anyway.

The same restore from the CLI:

```bash
velero restore create exams-db-restore-2 --from-backup exams-nightly-20261120223000 --include-namespaces exams --namespace-mappings exams:exams-restore --selector app=results-db
velero restore get
```

```plaintext
NAME                 BACKUP                         STATUS      STARTED                         COMPLETED                       ERRORS   WARNINGS   CREATED                         SELECTOR
exams-db-restore-2   exams-nightly-20261120223000   Completed   2026-11-21 10:14:05 +0530 IST   2026-11-21 10:26:51 +0530 IST   0        0          2026-11-21 10:14:05 +0530 IST   app=results-db
```

---

## 6. Volumes and OpenShift Details

#### How the data comes back

- **Data mover backups:** Velero creates a new PVC and a `DataDownload` object per volume; node-agent pulls the data from the bucket with Kopia. Watch it with `oc get datadownloads -n openshift-adp`.
- **File system backups:** Velero adds a `restore-wait` init container to the pod, and node-agent writes the files into the volume before the app container starts.
- **Plain CSI snapshots:** a new PVC is created from the VolumeSnapshot, which only works while that snapshot still exists on the storage.

#### OpenShift specific behaviour

- **Routes:** a Route whose host was generated by the cluster gets a fresh host for its new namespace or cluster; a Route with a host you set keeps it, so two Routes can end up claiming the same host.
- **Restore hooks:** annotations such as `post.hook.restore.velero.io/command` run a command in a restored pod, and init hooks can prepare data before the app starts.
- **Order still matters:** if an app needs an operator's CRD, the operator must already be installed on the target cluster or those objects fail.

> **Note**
> 
> Restoring to a different cluster works the same way, as long as the target's OADP points at the same bucket. Set that BackupStorageLocation to read only access mode so the second cluster cannot change the backups.

---

## 7. Aarav's Morning, Done Properly

1. **Stop the damage:** scale the app that ran the migration to zero so it writes nothing more.
2. **Pick the backup:** the 4 AM backup, taken before the migration.
3. **Restore beside production:** `exams-db-restore-2` into `exams-restore`, Postgres objects only.
4. **Verify the data** in the restored database before touching production.
5. **Copy back only what broke:** dump the good `results` table and load it into production.
6. **Clean up** the temporary namespace and write down what happened.

```bash
oc get pods,pvc -n exams-restore
oc exec -n exams-restore results-db-0 -- psql -U postgres -d exams -c "SELECT count(*) FROM results;"
oc exec -n exams-restore results-db-0 -- pg_dump -U postgres -d exams -t results -Fc > results.dump
oc exec -i -n exams results-db-0 -- pg_restore -U postgres -d exams --clean -t results < results.dump
oc delete project exams-restore
```

*Check, copy one table across namespaces with pg_dump and pg_restore, then remove the scratch namespace.*

```plaintext
 count
--------
 412906
(1 row)
```

The good table was back in production at 10:41 AM. The 4 AM to 9:20 AM window held only 212 new registrations, which the team replayed from the app's audit log. The mock test started at 11:05 AM, five minutes late instead of cancelled.

> 💡 **What changed**
> 
> The first restore treated OADP like an undo button on live objects. The second treated it like a time machine that drops a copy beside production. Restoring into a new namespace, checking it, then copying only what broke is slower to type and much faster to finish.

---

## 8. Common Myths

**✅ Pros**

- Reality: Completed only means Velero processed the items; skipped objects show up as warnings.
- Reality: by default Velero never overwrites live objects, including PVCs with bad data.
- Reality: restoring into a new namespace is often the safest and fastest route.
- Reality: a backup you have never restored from is a hope, not a backup.

**❌ Cons**

- Myth: a Completed restore means the app is back as it was.
- Myth: restoring over a namespace replaces whatever is there.
- Myth: you must always restore into the original namespace.
- Myth: a successful backup proves the restore will work.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restoring on top of live objects | Everything is skipped, nothing is fixed | Restore into a new namespace or delete first |
| Not reading restore warnings | Silent skips look like success | Always run describe and read Warnings |
| Restoring the whole namespace for one table | Overwrites good recent changes | Restore the smallest set, copy back only what broke |
| Second cluster with read write BSL | Restore cluster can prune or change backups | Use accessMode ReadOnly on the target |
| Missing operators on the target | Custom resources fail to restore | Install operators before restoring apps |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| OADP restore vs etcd restore? | OADP brings back chosen objects and volumes; etcd rewinds the whole cluster |
| What happens to existing objects? | Skipped with a warning by default; existingResourcePolicy update patches but never swaps PVC data |
| How do you restore safely while prod is live? | namespaceMapping into a new namespace, verify, then copy data back |
| How do volumes come back with the data mover? | New PVC, DataDownload object, node-agent pulls data with Kopia |
| How do you restore to a second cluster? | Same bucket, BSL in ReadOnly mode, operators installed first |

#### A weak answer and a strong one

> We run velero restore create from the latest backup and the namespace comes back.

> I pick a backup from before the problem and restore the smallest set I can, usually into a new namespace with namespaceMapping, because Velero skips existing objects by default and never swaps data under a bound PVC. I verify the data there, copy back only what broke, and read the restore warnings, since Completed can hide skipped items. We fixed a corrupted results table that way in about 30 minutes.

The strong answer knows the existing object rule, keeps production safe while checking and ends with a real outcome.

---

## 11. Try This Today

Use the free kind and MinIO lab from the Velero lesson, or any cluster where you run OADP.

- **Prepare:** deploy a small app with a PVC in a namespace called `demo`, write a file into the volume, and back it up.
- **Hit the trap:** change the file, run a restore over `demo`, and read the warnings in `velero restore describe`.
- **Do it right:** restore with `--namespace-mappings demo:demo-restore` and confirm the old file is in the new volume.
- **Narrow it:** repeat with `--selector` and `--include-resources` and compare what comes back.

---

## 12. Key Takeaways

- A Restore CR reads one backup and recreates chosen objects and volume data.
- Velero skips objects that already exist, so Completed can hide a restore that changed nothing.
- namespaceMapping lets you restore beside production, verify, and copy back only what broke.
- Data mover restores create new PVCs and DataDownload objects; file system restores use a restore-wait init container.
- For a second cluster, point at the same bucket in ReadOnly mode and install operators first.
- Next up is **Backup scheduling**, which covers running these backups on a timetable with the right retention so the right restore point always exists.
