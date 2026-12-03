# Backup scheduling

*OpenShift › Backup & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-backup-scheduling

Saanvi was the only platform engineer at a health insurance startup in Pune. The company ran an OpenShift 4.18 cluster on AWS with 23 application namespaces, and the claims team had a habit of saying "Saanvi will have a backup". Saanvi did have backups, in a way. Every Friday evening, before logging off, Saanvi opened a terminal and created a Velero backup by hand through OADP.

Then came Diwali week. Saanvi was on leave for nine days, nobody else knew the Friday ritual, and on the following Tuesday a developer ran a cleanup script against the wrong context and deleted the `claims` namespace. The newest backup was 12 days old. Restoring it brought back the deployments, but 47 config changes, two new routes and a 30 GB PersistentVolume of uploaded documents from those 12 days were gone. Agents in three cities spent two days re-uploading 11,000 scanned forms. The fix Saanvi wanted was simple to say: backups that happen whether or not any human remembers them.

![Map of this topic. A black header node reads Backup scheduling and points to six parts. Schedule CR, cron plus a backup template, in yellow. etcd on a timer, a CronJob on the control plane, in yellow. Cron in UTC, 3 AM IST is 21:30 UTC. Alerts on failures, Saanvi's silent nine days. Tiered retention, hourly, daily and weekly. Interview questions, what they really ask, in grey.](../images/openshift-backup-scheduling/1796029424568-29500394.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Backup Scheduling Means

> 💡 **In one line**
> 
> Backup scheduling is telling the cluster to take backups on a fixed timetable, keep each one for a set time and delete it afterwards, so protection never depends on someone remembering to run a command.

On OpenShift, application backups are handled by **OADP**, the OpenShift API for Data Protection operator, which installs and manages **Velero**. Velero has a custom resource called `Schedule`. A Schedule holds two things: a cron expression that says *when*, and a backup template that says *what*. Every time the cron time arrives, Velero creates a normal `Backup` from that template.

A good schedule answers three questions at once: how often (which decides how much data you can lose), how long to keep each copy (which decides how far back you can go and how big the bill is), and who gets told when a run fails.

> A backup you have to remember is a backup you will eventually forget.

---

## 2. How a Velero Schedule Works

The Schedule itself never copies any data. It is a timer that produces Backup objects, and those do the real work.

![Flow from top to bottom. A yellow Schedule CR named daily-apps with cron 30 21 * * *. The Velero schedule controller sees the cron time is due. It creates a Backup CR named daily-apps-20261129213000. The backup runs, collecting objects, taking CSI snapshots and uploading data with Kopia. The data lands in an S3 bucket in Mumbai, outside the cluster, shown in black. Finally a grey GC controller deletes the backup after its ttl.](../images/openshift-backup-scheduling/1796029425372-643891303.png)

*The Schedule is only a timer. Each run becomes an ordinary Backup with its own name, status and expiry.*

- **Schedule controller:** inside the Velero pod in `openshift-adp`. It compares the cron expression with the time of the last backup and creates a new Backup when one is due.
- **Backup name:** the schedule name plus a UTC timestamp, such as `daily-apps-20261129213000`. Each one also gets the label `velero.io/schedule-name=daily-apps`.
- **ttl:** how long the backup lives. When it passes, the garbage collection controller deletes the backup, its data in the bucket and its snapshots.
- **Backup storage location:** the bucket the data goes to. OADP names it after the DataProtectionApplication, for example `dpa-prod-1`.

---

## 3. Writing Your First Schedule

This is the nightly schedule Saanvi wrote for the three most important namespaces. It runs at 3:00 AM IST, keeps each backup for 7 days and uses the Data Mover so volume data is copied to the bucket instead of living only as a snapshot inside the cluster.

```yaml
apiVersion: velero.io/v1
kind: Schedule
metadata:
  name: daily-apps
  namespace: openshift-adp
spec:
  schedule: 30 21 * * *
  useOwnerReferencesInBackup: false
  template:
    includedNamespaces:
      - shop
      - payments
      - orders
    snapshotMoveData: true
    storageLocation: dpa-prod-1
    ttl: 168h0m0s
```

*snapshotMoveData true copies the CSI snapshot data to S3. ttl 168h keeps each nightly backup for 7 days.*

The Velero pod runs in UTC, so a cron of `30 21 * * *` means 21:30 UTC, which is 3:00 AM IST the next morning. Apply it and check that Velero accepted it.

```bash
oc apply -f daily-apps.yaml
oc get schedules.velero.io -n openshift-adp
```

*The STATUS column must say Enabled. FailedValidation usually means a bad cron string or a storage location that does not exist.*

On an OpenShift 4.18 cluster with OADP 1.5 the output looks like this; your names and ages will differ.

```plaintext
NAME            STATUS    SCHEDULE      LASTBACKUP   AGE   PAUSED
daily-apps      Enabled   30 21 * * *   9h           3d
hourly-config   Enabled   15 * * * *    22m          3d
weekly-full     Enabled   0 20 * * 6    2d           3d
```

#### Cron times you will actually use

| Cron (UTC) | What it means in IST | Typical use |
|---|---|---|
| 15 * * * * | Every hour at 45 minutes past the hour | Config only backups of busy namespaces |
| 30 21 * * * | Every day at 3:00 AM | Nightly backup with volume data |
| 0 20 * * 6 | Every Sunday at 1:30 AM | Weekly backup kept for a month |
| 0 19 1 * * | 12:30 AM on the 2nd of every month | Monthly copy kept for a year |
| @every 6h | Every six hours from the last run | Simple interval when exact time does not matter |

You can also run a schedule on demand. The Velero CLI lives inside the Velero pod, so nothing needs installing on your laptop.

```bash
oc -n openshift-adp exec deployment/velero -c velero -- ./velero backup create claims-before-upgrade --from-schedule daily-apps
```

*Creates a one off backup using the daily-apps template. Handy right before an upgrade or a risky change.*

---

## 4. Tiered Schedules and Retention

One schedule rarely fits everything. Kubernetes objects are small and change often, while volume data is big and slow to copy, so most teams run a few schedules side by side.

| Tier | Cron (UTC) | What it includes | ttl | Copies kept |
|---|---|---|---|---|
| Hourly config | 15 * * * * | Objects only, no volume data | 48h | 48 |
| Nightly | 30 21 * * * | Objects plus volume data via Data Mover | 168h (7 days) | 7 |
| Weekly | 0 20 * * 6 | Objects plus volume data | 720h (30 days) | 4 or 5 |
| Monthly | 0 19 1 * * | Objects plus volume data | 8760h (365 days) | 12 |

The hourly tier is cheap because it skips volumes. If someone deletes a ConfigMap at 4:10 PM, the 3:45 PM backup has it. That alone would have saved Saanvi's 47 lost config changes.

```yaml
apiVersion: velero.io/v1
kind: Schedule
metadata:
  name: hourly-config
  namespace: openshift-adp
spec:
  schedule: 15 * * * *
  template:
    includedNamespaces:
      - shop
      - payments
      - orders
    snapshotVolumes: false
    defaultVolumesToFsBackup: false
    storageLocation: dpa-prod-1
    ttl: 48h0m0s
```

*snapshotVolumes false and defaultVolumesToFsBackup false keep this backup to Kubernetes objects only, so it finishes in seconds.*

```yaml
apiVersion: velero.io/v1
kind: Schedule
metadata:
  name: weekly-full
  namespace: openshift-adp
spec:
  schedule: 0 20 * * 6
  template:
    includedNamespaces:
      - shop
      - payments
      - orders
    snapshotMoveData: true
    storageLocation: dpa-prod-1
    ttl: 720h0m0s
```

*The weekly copy lives for 30 days, so a problem noticed three weeks late still has a clean restore point.*

> **Note**
> 
> Stagger your schedules. Velero works through backups largely one at a time, so a weekly run and a nightly run set for the same minute simply queue, and the second one starts late.

---

## 5. Scheduling etcd Backups Too

Velero backups protect applications. They do not protect the cluster itself. For that, OpenShift ships a script on every control plane node, `/usr/local/bin/cluster-backup.sh`, which saves an etcd snapshot and the static pod resources. Running it by hand has the same problem as Saanvi's Friday ritual.

OpenShift has an automated etcd backup feature using a `Backup` resource in `config.openshift.io/v1alpha1`, but it is a Technology Preview that needs the `TechPreviewNoUpgrade` feature set, which blocks cluster upgrades permanently. Most production teams therefore use a plain Kubernetes CronJob that runs the script on a control plane node.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: etcd-backup
  namespace: ocp-etcd-backup
spec:
  schedule: 0 2 * * *
  timeZone: Asia/Kolkata
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 3
  jobTemplate:
    spec:
      backoffLimit: 0
      template:
        spec:
          serviceAccountName: etcd-backup
          restartPolicy: Never
          hostNetwork: true
          nodeSelector:
            node-role.kubernetes.io/master: ""
          tolerations:
            - key: node-role.kubernetes.io/master
              operator: Exists
              effect: NoSchedule
          containers:
            - name: backup
              image: registry.access.redhat.com/ubi9/ubi:9.5
              command:
                - /bin/bash
                - -c
                - chroot /host /usr/local/bin/cluster-backup.sh /home/core/backup && chroot /host find /home/core/backup -type f -mtime +7 -delete
              securityContext:
                privileged: true
              volumeMounts:
                - name: host
                  mountPath: /host
          volumes:
            - name: host
              hostPath:
                path: /
                type: Directory
```

*timeZone Asia/Kolkata lets this CronJob use IST directly. concurrencyPolicy Forbid stops two runs overlapping, and the find command keeps only 7 days of files on the node.*

```bash
oc new-project ocp-etcd-backup
oc create serviceaccount etcd-backup -n ocp-etcd-backup
oc adm policy add-scc-to-user privileged -z etcd-backup -n ocp-etcd-backup
oc apply -f etcd-backup-cronjob.yaml
oc create job etcd-backup-test --from=cronjob/etcd-backup -n ocp-etcd-backup
```

*The service account needs the privileged SCC because the job reads the node's file system. The last line runs it once right away as a test.*

```plaintext
snapshot db and kube resources are successfully saved to /home/core/backup
```

That line comes from `oc logs job/etcd-backup-test -n ocp-etcd-backup`. The files sit on one control plane node's disk, so copy them off the cluster too. A snapshot that dies with the node is not a backup.

---

## 6. Watching Schedules So Failures Get Noticed

A schedule that fails every night looks exactly like one that works, unless someone is watching. Velero exposes Prometheus metrics, and two of them matter most: `velero_backup_last_successful_timestamp` and `velero_backup_failure_total`, both labelled with the schedule name.

![Flow in two rows. Top row: the schedule fires at 21:30 UTC every night, the backup fails because the bucket credentials expired, and the yellow metric last successful timestamp goes stale. Bottom row: a yellow PrometheusRule notices there has been no success in 26 hours, and Alertmanager pages the on call engineer, shown in black.](../images/openshift-backup-scheduling/1796029426312-752198384.png)

*Alert on the absence of success, not only on failures. That also catches a schedule that silently stopped running.*

With user workload monitoring enabled and a ServiceMonitor pointing at the Velero metrics service on port 8085, this rule turns a silent failure into a page.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: velero-schedule-alerts
  namespace: openshift-adp
spec:
  groups:
    - name: velero-schedules
      rules:
        - alert: VeleroDailyBackupStale
          expr: time() - velero_backup_last_successful_timestamp{schedule="daily-apps"} > 93600
          for: 15m
          labels:
            severity: critical
          annotations:
            summary: No successful daily-apps backup in the last 26 hours
        - alert: VeleroScheduledBackupFailed
          expr: increase(velero_backup_failure_total{schedule!=""}[2h]) > 0
          labels:
            severity: warning
          annotations:
            summary: A scheduled Velero backup failed in the last 2 hours
```

*93600 seconds is 26 hours: one nightly cycle plus two hours of slack before anyone is woken up.*

> 💡 **Why 26 hours and not 24**
> 
> A nightly backup that takes 90 minutes on a busy night still finishes inside 26 hours. Alerting at exactly 24 hours would page someone for a backup that is simply running late. Use the interval plus the longest normal run.

To see what a schedule has produced, list its backups by label.

```bash
oc get backups.velero.io -n openshift-adp -l velero.io/schedule-name=daily-apps \
  -o custom-columns=NAME:.metadata.name,PHASE:.status.phase,EXPIRES:.status.expiration
```

```plaintext
NAME                         PHASE             EXPIRES
daily-apps-20261126213000    Completed         2026-12-03T21:30:00Z
daily-apps-20261127213000    Completed         2026-12-04T21:30:00Z
daily-apps-20261128213000    PartiallyFailed   2026-12-05T21:30:00Z
daily-apps-20261129213000    Completed         2026-12-06T21:30:00Z
```

`PartiallyFailed` means some items were skipped. Treat it as a failure until you have read `velero backup logs` for that run.

---

## 7. Saanvi's Schedules, Built Properly

After the Diwali incident Saanvi spent one afternoon turning the Friday ritual into a system.

1. **List what matters:** 23 namespaces sorted into three groups by how much data loss each team could accept.
2. **Create the tiers:** an hourly config schedule, a nightly schedule with Data Mover and a weekly schedule kept for 30 days.
3. **Convert every time to UTC:** and write the IST time in the schedule's annotation so nobody has to do the maths again.
4. **Schedule etcd:** the CronJob above, plus a copy of each snapshot to the S3 bucket.
5. **Add alerts:** the PrometheusRule for stale schedules, routed to the on call channel.
6. **Test a restore every month:** pick a random backup from a schedule and restore it into a scratch namespace.

Three months later a developer deleted a Secret in `claims` at 12:20 PM. Saanvi restored it from the 11:45 AM hourly backup in four minutes. The worst case data loss had gone from up to a week to under an hour, and the storage bill went up by about ₹2,800 a month.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Schedule only creates Backups; every run can still fail and needs an alert.
- Reality: ttl deletes old backups automatically, so retention is planned, not manual cleanup.
- Reality: Velero schedules follow UTC; convert IST times before writing the cron.
- Reality: etcd needs its own schedule because Velero does not back up the cluster state.

**❌ Cons**

- Myth: once a Schedule exists, backups are guaranteed.
- Myth: old backups must be deleted by hand or the bucket fills up forever.
- Myth: 0 3 * * * runs at 3 AM in India because the cluster is in Mumbai.
- Myth: an OADP schedule of every namespace also covers etcd.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing cron in IST | Backups run at 8:30 AM during peak traffic | Convert to UTC and note the IST time |
| No ttl on the template | The default of 30 days applies to every tier | Set ttl per schedule to match the tier |
| Everything in one schedule | Hourly runs copy huge volumes and overlap | Split config only and volume schedules |
| No alert on missed runs | Failures go unnoticed for days | Alert when the last success is too old |
| Same minute for every schedule | Runs queue and finish late | Stagger start times |
| Never restoring a scheduled backup | Backups turn out unusable when needed | Run a restore drill every month |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you schedule backups on OpenShift? | OADP installs Velero; a Schedule CR holds cron plus a Backup template |
| How is retention handled? | ttl on each backup; GC deletes the backup, its data and snapshots |
| What time zone does the cron use? | UTC in the Velero pod; convert local times |
| How do you know a schedule is healthy? | Alert on velero_backup_last_successful_timestamp age, not only on failures |
| Does OADP back up etcd? | No; schedule cluster-backup.sh separately and copy snapshots off the node |

#### A weak answer and a strong one

> I would create a Velero schedule that runs every night so we always have a backup.

> I would use OADP Schedules in tiers: an hourly config only schedule kept 48 hours, a nightly one with Data Mover kept 7 days and a weekly one kept 30 days, all with cron converted to UTC and staggered. A PrometheusRule pages us if the last successful backup is older than 26 hours. etcd gets its own CronJob running cluster-backup.sh, and we restore one scheduled backup into a scratch namespace every month.

The strong answer covers frequency, retention, monitoring, cluster state and testing.

---

## 11. Try This Today

You can practise Velero schedules for free on your laptop in about 40 minutes.

- **Make a cluster:** create a local cluster with `kind create cluster`, or use OpenShift Local if your laptop has 16 GB of RAM or more.
- **Add storage:** run MinIO in the cluster as a free S3 compatible bucket, following the Velero quick start.
- **Install Velero:** with `velero install --provider aws`, the AWS plugin and the MinIO URL as `s3Url`.
- **Schedule it:** `velero schedule create demo --schedule="*/5 * * * *" --include-namespaces demo --ttl 30m`.
- **Watch it:** run `velero backup get` every few minutes and watch backups appear and expire.

---

## 12. Key Takeaways

- A Velero Schedule is a cron timer plus a Backup template; each run is an ordinary Backup.
- Write cron in UTC, set a ttl for every tier and stagger start times.
- Split cheap hourly config backups from heavier nightly and weekly backups with volume data.
- etcd needs its own schedule through cluster-backup.sh, with copies sent off the node.
- Alert when the last successful backup is too old, and test restores from schedules regularly.
- Next up is **Multi-cluster recovery**, which shows how to bring workloads back on a second cluster when the first one is gone.
