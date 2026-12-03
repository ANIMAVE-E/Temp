# RPO

*OpenShift › Backup & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-rpo

Yuvan ran the OpenShift platform for a general insurance company in Pune. The claims team had about 40 microservices on one production cluster, and the backup story looked fine on paper: an OADP schedule took a full backup of the `claims` namespace at 1 AM every night and shipped it to object storage. Every morning the backup showed *Completed*. Nobody worried.

Then on a Thursday at 6:10 PM the storage array behind the claims database failed badly, and the persistent volume could not be recovered. Yuvan restored from the 1 AM backup in 35 minutes, which everyone praised at first. The praise stopped when the claims head asked where the day's work had gone. More than 17 hours of data was missing: 4,200 claim documents uploaded by customers, 900 surveyor reports and a pile of approved payouts worth about ₹2.3 crore that now had to be rebuilt by hand from emails.

In the review meeting the business said something Yuvan had never been told: losing more than 15 minutes of claims data was not acceptable. The restore had been fast. The problem was that the restore point was 17 hours old. That gap has a name, the **Recovery Point Objective**, and this lesson is about setting it, building for it and proving you meet it on OpenShift.

![Map of this topic. A black header node reads RPO and points to six parts in a dashed box. Top row: what RPO means, how much data you lose, in yellow, and setting the interval with OADP Schedule and DRPolicy, in yellow. Middle row: RPO versus RTO, data loss versus downtime, and measuring real RPO, last good backup age. Bottom row: RPO tiers, hours, minutes and zero, and interview questions, what they really ask, in grey.](../images/openshift-rpo/1796029340387-789461498.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RPO Actually Means

> 💡 **In one line**
> 
> RPO, the Recovery Point Objective, is the maximum amount of data, measured in time, that the business agrees it can lose in a disaster, and it decides how often you must back up or replicate.

If your RPO is 15 minutes, then after any disaster you must be able to restore to a point no more than 15 minutes before the failure. Everything written after that point is gone, and the business has already agreed to live with that loss.

RPO is a business decision expressed in minutes. The platform team does not pick it. The application owner and the business pick it, and the platform team builds backups, snapshots or replication that can honour it. Yuvan's mistake was common: the backup schedule was chosen first and nobody checked whether it matched what the business needed.

> RPO answers one question: when we come back, how far back in time will our data be?

---

## 2. RPO and RTO Are Different Numbers

The previous topic covered RTO. People mix up the two all the time, and interviewers know it.

|  | RPO | RTO |
|---|---|---|
| Full name | Recovery Point Objective | Recovery Time Objective |
| Question it answers | How much data can we lose? | How long can we be down? |
| Direction on a timeline | Looks back from the disaster | Looks forward from the disaster |
| What drives it | Backup or replication frequency | Restore speed, automation, runbooks |
| Yuvan's incident | 17 hours (target was 15 minutes) | 35 minutes (target was 1 hour) |
| OpenShift tools | OADP Schedule, ODF Regional or Metro DR, database log shipping | Restore automation, ACM failover, warm standby clusters |

Yuvan met the RTO easily and missed the RPO by a factor of almost 70. A fast restore of old data is still a failed recovery if the business needed recent data.

---

## 3. How Data Loss Actually Happens

Picture an hourly OADP schedule. Velero captures the cluster objects and starts volume snapshots when the backup begins. Anything written after that moment is not in this backup. If the disaster arrives just before the next backup finishes, you lose almost the whole interval plus the time the backup takes.

![Timeline of data loss in two rows. Top row from left to right: 09:00 backup starts and the restore point is captured, in yellow. 09:12 backup done and marked Completed. Writes keep coming, new claims and payments. Bottom row: 09:58 storage fails and the next backup has not run, in grey. Restore to 09:00, 58 minutes of data lost, in black.](../images/openshift-rpo/1796029341192-607316973.png)

*The restore point is the moment the backup started, not the moment it finished.*

A useful rule: **worst case data loss is roughly the interval plus the time a backup takes to complete**. If the 10:00 backup also fails, add another full interval. So an hourly backup that takes 12 minutes gives a worst case of about 72 minutes, not 60, and a single failed run pushes it past two hours.

> **Note**
> 
> An RPO target is about the worst case, not the average. If the business says 60 minutes and your hourly backup takes 15 minutes to finish, you are already outside the target on a bad day.

---

## 4. Setting the Interval With an OADP Schedule

On OpenShift, the OADP operator installs Velero in the `openshift-adp` namespace. A Velero `Schedule` resource creates backups on a cron expression. This is what Yuvan changed first for the less critical parts of the claims namespace, the config, secrets and document volumes.

```yaml
apiVersion: velero.io/v1
kind: Schedule
metadata:
  name: claims-hourly
  namespace: openshift-adp
spec:
  schedule: "0 * * * *"
  template:
    includedNamespaces:
      - claims
    snapshotVolumes: true
    storageLocation: claims-dpa-1
    ttl: 72h0m0s
```

*A Schedule that backs up the claims namespace at the start of every hour and keeps each backup for 72 hours.*

- **schedule:** a standard five field cron expression in UTC. `0 * * * *` means minute zero of every hour.
- **includedNamespaces:** which namespaces go into each backup.
- **snapshotVolumes:** take volume snapshots of persistent volumes through CSI, so data and not only YAML is captured.
- **storageLocation:** the BackupStorageLocation created by your DataProtectionApplication. OADP names it after the DPA with a number suffix.
- **ttl:** how long Velero keeps each backup before deleting it. Retention is a separate question from RPO.

Apply it and list the backups it creates. Velero labels every scheduled backup with the schedule name, which makes filtering easy.

```bash
oc apply -f claims-hourly.yaml
oc get backups.velero.io -n openshift-adp \
  -l velero.io/schedule-name=claims-hourly \
  -o custom-columns=NAME:.metadata.name,PHASE:.status.phase,DONE:.status.completionTimestamp
```

On an OpenShift 4.18 cluster with OADP the output looks like this a few hours later; your names and times will differ.

```plaintext
schedule.velero.io/claims-hourly created
NAME                           PHASE       DONE
claims-hourly-20261130070012   Completed   2026-11-30T07:09:41Z
claims-hourly-20261130080012   Completed   2026-11-30T08:11:05Z
claims-hourly-20261130090012   Completed   2026-11-30T09:12:20Z
```

An hourly Velero backup is good for a one hour RPO. It cannot give 15 minutes for a busy database, because snapshotting a large volume every few minutes is slow and expensive. For that, you need replication.

---

## 5. Minutes and Zero: Storage Replication

OpenShift Data Foundation offers two disaster recovery modes that are managed from a Red Hat Advanced Cluster Management hub. They trade RPO against distance.

- **Regional DR:** asynchronous Ceph RBD mirroring between two clusters that can be far apart, for example Mumbai and Hyderabad. Snapshots are mirrored on a `schedulingInterval`, so the RPO is roughly that interval.
- **Metro DR:** synchronous replication to a stretched external Red Hat Ceph Storage cluster across two nearby data centres with low latency between them. A write is acknowledged only after both sites have it, so the RPO is zero.

For Regional DR, the RPO lives in one field of a `DRPolicy` created on the hub cluster.

```yaml
apiVersion: ramendr.openshift.io/v1alpha1
kind: DRPolicy
metadata:
  name: odr-policy-5m
spec:
  drClusters:
    - mumbai-prod
    - hyderabad-dr
  schedulingInterval: 5m
```

*A DRPolicy that mirrors protected volumes from mumbai-prod to hyderabad-dr every 5 minutes.*

Applications are then protected by a `DRPlacementControl` that points at this policy. Databases often add their own layer on top: PostgreSQL write ahead log archiving or MySQL binary log shipping can bring the RPO down to seconds without touching storage at all.

![Decision tree for picking an RPO tier. A black node at the top asks the business question, how much loss is acceptable. It splits into three answers: zero loss for a payments ledger, in yellow; a few minutes for claims and orders; and a few hours for reports and internal tools. Zero loss leads to Metro DR, synchronous with RPO zero, in yellow. A few minutes leads to Regional DR, asynchronous every 5 minutes. A few hours leads to an OADP Schedule with a Velero backup every hour.](../images/openshift-rpo/1796029341899-626215808.png)

*Start from the business answer, then pick the mechanism that can honour it.*

---

## 6. RPO Tiers Compared

| Mechanism | Typical RPO | Cost and effort | Good fit |
|---|---|---|---|
| Nightly OADP Schedule | Up to about 24 hours | Low: object storage only | Dev, test, reporting tools |
| Hourly OADP Schedule | About 1 hour or a bit more | Low to medium | Config heavy apps, document stores |
| Database log shipping | Seconds to a few minutes | Medium: needs DB expertise | PostgreSQL or MySQL on the cluster |
| ODF Regional DR | Roughly the scheduling interval | High: two clusters plus ACM hub | Claims, orders, most business data |
| ODF Metro DR | Zero | Highest: stretched Ceph, low latency sites | Payments, ledgers, trading |
| etcd backup | Whatever its frequency is | Low | Cluster state, not application data |

Notice the last row. An etcd backup made with `cluster-backup.sh` protects the cluster's own state, such as nodes, operators and resources. It does not protect the data inside your persistent volumes, so it never counts towards an application RPO.

---

## 7. Measuring the RPO You Really Have

A schedule only tells you what you hoped for. The real RPO at any moment is the age of the last backup that actually completed. Yuvan wrote a small script that runs from a bastion host and fails loudly when that age crosses the target.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="openshift-adp"
schedule="${1:-claims-hourly}"
target_minutes="${2:-75}"

last=$(oc get backups.velero.io -n "$ns" -l "velero.io/schedule-name=${schedule}" \
  -o jsonpath='{range .items[?(@.status.phase=="Completed")]}{.status.completionTimestamp}{"\n"}{end}' | sort | tail -n 1)

if [[ -z "$last" ]]; then
  echo "No completed backup found for ${schedule}"
  exit 2
fi

age_minutes=$(( ( $(date -u +%s) - $(date -u -d "$last" +%s) ) / 60 ))
echo "Last completed backup: ${last} (${age_minutes} minutes ago)"

if (( age_minutes > target_minutes )); then
  echo "RPO BREACH: ${age_minutes} minutes of data at risk, target is ${target_minutes}"
  exit 1
fi
echo "Within the RPO target of ${target_minutes} minutes"
```

*check-rpo.sh: finds the newest Completed backup for a schedule and compares its age with the target. It uses GNU date, so run it on a Linux host.*

Run on a RHEL 9 bastion at 10:20 UTC with the backups listed earlier, the output looks like this:

```plaintext
$ ./check-rpo.sh claims-hourly 75
Last completed backup: 2026-11-30T09:12:20Z (67 minutes ago)
Within the RPO target of 75 minutes
```

A script is fine for a start, but an alert is better. Velero exposes a `velero_backup_last_successful_timestamp` metric per schedule. Once user workload monitoring is enabled and a ServiceMonitor scrapes Velero, as the OADP documentation describes, a PrometheusRule can page someone before the RPO is breached.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: backup-rpo
  namespace: openshift-adp
spec:
  groups:
    - name: backup-rpo
      rules:
        - alert: ClaimsBackupRPOAtRisk
          expr: time() - velero_backup_last_successful_timestamp{schedule="claims-hourly"} > 4500
          for: 10m
          labels:
            severity: critical
          annotations:
            summary: Last good claims backup is older than 75 minutes
```

*4500 seconds is 75 minutes: the hourly interval plus the time a backup normally takes.*

> 💡 **The quiet failure**
> 
> Most RPO breaches are not caused by disasters. They are caused by backups that silently stopped working weeks earlier: an expired object storage key, a full bucket, a snapshot class that was renamed. The disaster only reveals the gap. Alerting on the age of the last good backup catches it while there is still time.

---

## 8. Yuvan's Fix, Step by Step

Three weeks after the incident, the claims platform had a written RPO per workload and the tooling to meet it.

1. **Ask the business:** claims database 15 minutes, uploaded documents 1 hour, internal reporting 24 hours. Written down and signed off.
2. **Database:** moved the claims PostgreSQL volume under ODF Regional DR with a 5 minute `DRPolicy` to the Hyderabad cluster, managed from the ACM hub.
3. **Documents and config:** replaced the nightly schedule with `claims-hourly`, which finishes in about 12 minutes.
4. **Reporting:** kept a nightly OADP schedule, which is enough for a 24 hour RPO.
5. **Alerting:** added the PrometheusRule and a DR dashboard showing the age of the last sync and the last backup for every tier.
6. **Proof:** ran a failover drill on a Saturday. The database came back with 3 minutes of data missing, inside the 15 minute target.

The storage that failed in Pune was replaced, but the bigger change was in the conversation. When the claims head now asks how much data is at risk, Yuvan opens the dashboard and says a number in minutes.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: RPO is set by the business per application, then engineering builds for it.
- Reality: worst case loss is the interval plus backup duration, and more if a run fails.
- Reality: a Completed backup only counts if a test restore of it works.
- Reality: zero RPO needs synchronous replication, which limits distance and adds write latency.

**❌ Cons**

- Myth: RPO is whatever the backup schedule happens to be.
- Myth: an hourly backup always means at most one hour of loss.
- Myth: a green backup status means the RPO is safe.
- Myth: every application should have zero RPO.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One RPO for the whole cluster | Cheap apps cost too much, critical apps get too little | Set RPO per workload and group them into tiers |
| Counting etcd backups as data protection | PV data is lost even though etcd is restorable | Protect volumes with OADP, ODF DR or DB log shipping |
| Measuring from backup finish time | Real data loss is bigger than reported | Measure from when the backup started capturing |
| No alert on stale backups | Backups fail silently for weeks | Alert on age of the last successful backup |
| Promising zero RPO across distant regions | Synchronous writes become too slow | Use Metro DR for nearby sites, Regional DR for far ones |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is RPO? | Maximum acceptable data loss measured in time, set by the business |
| RPO vs RTO? | Data loss looking back vs downtime looking forward, different tools for each |
| How do you get a 5 minute RPO on OpenShift? | ODF Regional DR with a 5m DRPolicy, or database log shipping; Velero alone is not enough |
| Is your hourly backup really a 1 hour RPO? | No, interval plus backup duration, and failed runs extend it |
| How do you know you meet your RPO? | Alert on last successful backup age, run restore and failover drills |

#### A weak answer and a strong one

> RPO is recovery point objective. We take backups every day so our RPO is one day.

> RPO is how much data, in time, the business can afford to lose, and it is set per application. On OpenShift we used hourly OADP schedules for document volumes, ODF Regional DR with a 5 minute DRPolicy for the claims database, and we alerted on the age of the last successful Velero backup. In our last drill the database came back with 3 minutes of loss against a 15 minute target.

The strong answer treats RPO as a business number, matches tools to tiers, and shows the candidate measured it instead of assuming it.

---

## 11. Try This Today

You can practise this for free on OpenShift Local (formerly CodeReady Containers) on a laptop with enough RAM, or on any Kubernetes cluster where you install Velero yourself with MinIO as the object store.

- **Create a schedule:** apply a Schedule with `*/10 * * * *` for a test namespace and wait 30 minutes.
- **List backups:** use the custom columns command from section 4 and note the start and completion times.
- **Measure:** run `check-rpo.sh` with a target of 15 and watch it pass, then pause the schedule with `oc patch schedule.velero.io` and `spec.paused: true` and watch it fail.
- **Compute worst case:** write down the interval plus the longest backup duration you saw. That is your honest RPO.

---

## 12. Key Takeaways

- RPO is the maximum data loss, in time, that the business accepts. It is a business decision, not a backup setting.
- RPO looks back from the disaster; RTO looks forward. A fast restore of old data can still fail the RPO.
- Worst case loss is about the backup interval plus the backup duration, more if a run fails.
- OADP schedules fit RPOs of hours, ODF Regional DR fits minutes, and Metro DR gives zero over short distances.
- Alert on the age of the last successful backup, and prove the RPO with restore drills.
- Next up is **Red Hat Advanced Cluster Management**, which introduces the hub that manages many OpenShift clusters, including the DR policies you saw here.
