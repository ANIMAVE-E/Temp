# Backup strategy

*OpenShift › Backup & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-backup-strategy

Yuvan was the platform engineer at a lending startup in Hyderabad. The team ran a ROSA cluster on AWS in Mumbai with 14 namespaces, and the loans service kept its PostgreSQL database on a 200 GB persistent volume inside the cluster. Backups were "done": an OADP backup of every namespace ran at 1 AM and showed Completed every morning.

At 4:40 PM on a Thursday, a schema migration job ran against the wrong database and dropped the `loan_applications` table. Yuvan opened the backup bucket and found 30 days of perfect looking backups. Every one held the Kubernetes objects. None held a single byte of the database volume, because nobody had turned on volume backups. The only copy of the data was a pg_dump a DBA ran from a VM at 11 PM. Restoring it took 5 hours, and the operations team spent two days re-entering 2,300 loan applications from the previous 17 hours.

The tool had worked exactly as configured. What was missing was a strategy: a written decision about what must be protected, how much loss is acceptable, and how fast each service must come back. This lesson is about building that decision, and the rest of this module covers each tool in depth.

![Map of this topic. At the top is Backup strategy. Below it are six parts: what a strategy is, decisions and not one tool. Layers to protect, Git, etcd, apps and volumes. RPO and RTO tiers, because not every app is equal. 3-2-1 and immutability, copies that survive attacks. Tools per layer, cluster-backup.sh, OADP and point in time recovery. And interview questions, what they really ask.](../images/openshift-backup-strategy/1796029674719-235048842.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Backup Strategy Actually Is

> 💡 **In one line**
> 
> A backup strategy is a written plan that says, for every layer of the platform and every application, what gets backed up, with which tool, how often, where the copies live, how long they are kept and how quickly you must be able to restore them.

Installing the OADP operator is not a strategy, and neither is a CronJob. A strategy starts from the business side: which services cost money or trust every minute they are down, and how much data the company can afford to lose. Only then do you pick tools and schedules.

On OpenShift this matters more than on a single server, because the platform has several layers that fail in different ways. A deleted namespace, a corrupted etcd, a dropped database table and a ransomware attack on your cloud account each need a different kind of copy.

> Nobody cares about backups. Everybody cares about restores.

---

## 2. The Layers You Must Protect

Think of an OpenShift platform as five layers. Each one has its own source of truth and its own tool.

| Layer | What it holds | Main protection | Typical frequency |
|---|---|---|---|
| Git and pipelines | Manifests, Helm charts, Argo CD apps, cluster config | The Git server itself, mirrored and backed up | Every commit |
| Cluster state | etcd: every API object, secrets, operator config | cluster-backup.sh on one control plane node | Daily and before upgrades |
| Application resources | Namespaces, Deployments, Routes, Secrets, PVC objects | OADP backups of selected namespaces | Hourly to daily by tier |
| Volume data | Bytes inside persistent volumes | OADP with CSI snapshots and the data mover, or file system backup | Hourly to daily by tier |
| Databases | Transactions that must not be lost | Database native backups with point in time recovery | Continuous log archiving |

Images also matter. If you build with BuildConfigs and push to the internal registry, those images live on the registry's storage. Either back up that storage or make sure every image can be rebuilt or pulled from an external registry like Quay.

---

## 3. RPO and RTO Decide Every Setting

Two numbers drive the whole strategy. Both get their own topics at the end of this module, so here is the short version.

- **RPO (Recovery Point Objective):** how much data, measured in time, you can afford to lose. An RPO of 1 hour means backups at least every hour.
- **RTO (Recovery Time Objective):** how long the service may stay down while you restore. An RTO of 1 hour means the restore must be practised and fast.

Not every app needs the same numbers, and treating them all the same either wastes money or leaves critical data exposed. Group workloads into tiers and agree them with the business owners.

| Tier | Example at Yuvan's company | RPO | RTO | How |
|---|---|---|---|---|
| Tier 1 | loans and payments databases | 5 minutes | 1 hour | Database PITR plus hourly OADP with volume data |
| Tier 2 | Customer portal, notification service | 1 hour | 4 hours | Hourly OADP, GitOps rebuild |
| Tier 3 | Internal dashboards, test tools | 24 hours | 2 days | Daily OADP resources, rebuild from Git |

---

## 4. The 3-2-1 Rule and Immutable Copies

The classic rule still holds: keep **3** copies of data, on **2** different kinds of storage, with **1** copy off site. Many teams now add a further rule: at least one copy must be *immutable*, meaning nobody can delete or change it until its retention ends, not even an admin.

- **Copy 1:** the live data on the cluster's storage.
- **Copy 2:** CSI snapshots on the storage system for fast local restores.
- **Copy 3:** the data mover's upload to object storage in another region or another account, with versioning and object lock turned on.

> **Note**
> 
> Snapshots alone are not a backup. On most platforms a volume snapshot lives on the same storage system or in the same cloud account as the volume. If the account is compromised or the storage array dies, the snapshots go with it.

---

## 5. Tools for Each Layer

OpenShift gives you a tool per layer. The two you will use most are the etcd backup script and the **OpenShift API for Data Protection** (OADP) operator, which runs Velero under the hood.

![How a scheduled OADP backup flows. First row: a Schedule custom resource set to hourly for tier 1 creates a Velero Backup through OADP, highlighted in yellow, which saves the YAML of every object to the bucket as resources. Then the second row: a CSI snapshot is taken of each PVC, then the data mover, highlighted in yellow, uses Kopia to upload the blocks, and everything lands in object storage in another region with object lock, shown in black.](../images/openshift-backup-strategy/1796029676103-592623156.png)

*Resources and volume data travel separately but end up in the same off site bucket.*

A tier 1 schedule in OADP looks like this. It backs up two namespaces every hour, moves snapshot data to object storage and keeps each backup for 7 days.

```yaml
apiVersion: velero.io/v1
kind: Schedule
metadata:
  name: tier1-hourly
  namespace: openshift-adp
spec:
  schedule: "0 * * * *"
  template:
    includedNamespaces:
      - loans
      - payments
    storageLocation: dpa-prod-1
    snapshotMoveData: true
    ttl: 168h0m0s

```

*A Velero Schedule managed by OADP. The storage location name comes from the DataProtectionApplication.*

- **schedule:** a cron expression in UTC; here, at minute 0 of every hour.
- **includedNamespaces:** only the namespaces in this tier, so each tier can have its own schedule.
- **snapshotMoveData: true:** takes CSI snapshots and has the data mover copy their contents to object storage, so the volume data survives losing the storage system.
- **ttl:** how long Velero keeps each backup before deleting it, 168 hours here.

For tier 1 databases, OADP alone is not enough. An hourly backup still loses up to an hour of transactions. Use the database's own point in time recovery, such as continuous WAL archiving for PostgreSQL, usually set up through the database operator you already run.

---

## 6. Choosing Protection for Each Workload

Walk every namespace through the same few questions. The answers tell you which tools it needs.

![Decision flow for each workload. First question, highlighted in yellow: can it be rebuilt from Git? If yes, use a GitOps rebuild plus OADP for safety. If no, ask: does it keep data on disk? If no, OADP resources daily is enough. If yes, ask: is it a database with a tight RPO? If no, use OADP with volume data hourly or daily. If yes, use database point in time recovery plus OADP with volumes, shown in black as the strongest protection.](../images/openshift-backup-strategy/1796029678175-397153235.png)

*Stateless apps lean on Git. Stateful apps need their data copied, and databases need more than snapshots.*

Then write the strategy down. Yuvan's team followed these steps after the incident:

1. **List every namespace** and name a business owner for each one.
2. **Agree RPO and RTO** with those owners and assign a tier.
3. **Map each tier to tools**: Git, etcd backup, OADP schedules, volume data, database PITR.
4. **Pick storage**: a bucket in another region and account, with versioning and object lock.
5. **Set retention**: for example 7 daily, 4 weekly and 3 monthly copies.
6. **Add monitoring** so a failed or partial backup pages someone.
7. **Schedule restore drills** every quarter and record the real restore time.

---

## 7. Proving the Backups Work

A backup that shows Completed can still be useless, as Yuvan learnt. Check status every day, and check content regularly.

```bash
oc -n openshift-adp exec deployment/velero -c velero -- ./velero backup get
```

*OADP does not need a local Velero CLI. This runs the binary inside the Velero pod.*

On an OADP install with the hourly schedule above, the output looks like this; names and times will differ.

```plaintext
NAME                          STATUS            ERRORS   WARNINGS   CREATED                         EXPIRES   STORAGE LOCATION   SELECTOR
tier1-hourly-20261128100012   Completed         0        0          2026-11-28 10:00:12 +0000 UTC   6d        dpa-prod-1         <none>
tier1-hourly-20261128090012   PartiallyFailed   1        0          2026-11-28 09:00:12 +0000 UTC   6d        dpa-prod-1         <none>
```

**PartiallyFailed** is the dangerous one. The backup exists, but something inside it, often a volume, is missing. A small script in your monitoring can catch it:

```bash
#!/usr/bin/env bash
set -euo pipefail

PHASE=$(oc get backups.velero.io -n openshift-adp \
  -l velero.io/schedule-name=tier1-hourly \
  --sort-by=.metadata.creationTimestamp \
  -o jsonpath='{.items[-1:].status.phase}')

if [[ "$PHASE" != "Completed" ]]; then
  echo "Latest tier1 backup phase is ${PHASE:-missing}"
  exit 1
fi
echo "Latest tier1 backup completed"

```

*Exits with an error if the newest tier 1 backup is not Completed, so a CI job or monitoring check can alert on it.*

```plaintext
Latest tier1 backup completed
```

> 💡 **Yuvan's first drill**
> 
> Three months after the new strategy went live, Yuvan restored the loans namespace from the 10 AM backup into a test cluster, then replayed PostgreSQL WAL up to 10:55 AM. The service answered with data from five minutes before the chosen point, and the whole drill took 38 minutes, well inside the 1 hour RTO. The 17 hours of lost applications could not happen again.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Completed backup can still miss volume data; only a restore test proves it works.
- Reality: snapshots usually share fate with the storage system or cloud account they live in.
- Reality: GitOps rebuilds the apps, but not the data, the secrets created by hand or etcd.
- Reality: tiering spends money on the data that matters and saves it elsewhere.

**❌ Cons**

- Myth: if the backup says Completed, we are safe.
- Myth: volume snapshots are a full backup.
- Myth: everything is in Git, so we do not need backups.
- Myth: every namespace should get the same hourly backup.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Backing up resources but not volume data | Restore brings back empty databases | Enable volume data backup and test it |
| Keeping backups in the same account and region | One compromise or outage removes both | Use another region or account with object lock |
| One schedule for everything | Critical data has a weak RPO, cheap data costs too much | Tier workloads by RPO and RTO |
| Relying on hourly snapshots for databases | Up to an hour of transactions is lost | Add database native point in time recovery |
| Ignoring PartiallyFailed | Missing volumes are found during an outage | Alert on any phase other than Completed |
| Never running a restore drill | Real RTO is unknown and runbooks are wrong | Drill quarterly and record the time |

---

## 10. Interview Questions on This Topic

Backup strategy questions are common for senior platform and SRE roles, because they show whether you think beyond tools.

| Question | What a strong answer includes |
|---|---|
| How would you design backups for an OpenShift platform? | Layers, tiers by RPO and RTO, tools per layer, off site immutable copies, drills |
| What does OADP back up? | Namespaced resources, plus volume data through CSI snapshots, the data mover or file system backup |
| Is GitOps a backup? | It rebuilds apps, not data, hand made secrets or etcd |
| What is the 3-2-1 rule? | 3 copies, 2 media, 1 off site, plus one immutable copy today |
| How do you know backups work? | Monitor phases, alert on PartiallyFailed, restore drills with measured RTO |

#### A weak answer and a strong one

> We install OADP and back up all namespaces every night to S3.

> I start with the business: each namespace gets an owner, an RPO and an RTO, and lands in a tier. Tier 1 databases get point in time recovery plus hourly OADP backups with volume data moved to a bucket in another region with object lock. Stateless apps rebuild from Git, etcd is backed up daily and before upgrades, and every quarter we restore into a test cluster and record the real restore time.

The strong answer starts with requirements, separates data from configuration and proves recovery with drills. That is what interviewers mean by a strategy.

---

## 11. Try This Today

This exercise is free and takes about 30 minutes using the Red Hat Developer Sandbox, which gives you a free OpenShift project.

- **Deploy:** a sample app with a database from the Developer Catalog, for example PostgreSQL with a persistent volume.
- **Inventory:** run `oc get deployments,statefulsets,pvc,secrets,configmaps,routes -o name` and list what you see.
- **Classify:** for each item, write whether it can be rebuilt from Git, whether it holds data on disk, and which tool would protect it.
- **Decide:** pick an RPO, RTO and tier for the app and write a one page strategy using the tables in this lesson.
- **Stretch goal:** on OpenShift Local, install the OADP operator with a local MinIO bucket and back up the namespace.

---

## 12. Key Takeaways

- A backup strategy is a written plan per layer and per app, not a single tool or schedule.
- Protect Git, etcd, application resources, volume data and databases, each with its own tool.
- RPO and RTO, agreed with business owners, decide frequency, tools and cost through tiers.
- Follow 3-2-1, keep one copy immutable and off site, and never treat snapshots alone as a backup.
- A Completed status proves little; alert on PartiallyFailed and run restore drills every quarter.
- Next up is **etcd backup**, which shows how to back up the cluster's own state with cluster-backup.sh and get it safely off the control plane.
