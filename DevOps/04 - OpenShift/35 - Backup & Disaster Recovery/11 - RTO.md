# RTO

*OpenShift › Backup & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-rto

Aadhya was a site reliability engineer at a digital lending company in Mumbai. Its loan disbursal API ran on OpenShift in the AWS Mumbai region and moved about ₹40 crore a day to borrowers through two partner banks. One clause in the partner contract said the API must be back within **2 hours** of any disaster. Everyone called it "our RTO". Nobody had ever checked it.

Then a partner bank's auditor asked for evidence: a recorded disaster recovery drill. Aadhya ran one on a Sunday with a stopwatch app. Alerts went only to email, so it took 25 minutes to notice. Nobody was sure who could declare a disaster, so 45 more went on phone calls. The standby cluster had no OADP operator. One 900 GB restore took two and a half hours, certificates were missing and the DNS record had a one hour TTL. The API came back after **6 hours 40 minutes**, more than three times the promise. The auditor's note was polite and very clear.

![Map of this topic. A black header node reads RTO and points to six parts. What RTO means, the maximum time to recover, in yellow. Measuring a drill with timestamps and a script, in yellow. Where minutes go, detect, decide and recover. Aadhya's second drill, from 6 hours 40 minutes down to 68 minutes. RTO per app tier and the pattern it needs. Interview questions, what they really ask, in grey.](../images/openshift-rto/1796029786332-618067300.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RTO Actually Means

> 💡 **In one line**
> 
> RTO, the Recovery Time Objective, is the longest time a service is allowed to stay down after a disaster before the business impact becomes unacceptable, measured from the moment it breaks to the moment users are served again.

RTO is a **target** the business sets, not a number engineers discover. The engineering job is to build a recovery that reliably finishes inside it and then prove that with drills. The time a drill actually takes is sometimes called the recovery time actual.

RTO is about *time*. Its partner, RPO, is about *data*: how much recent data you can afford to lose. They are set together but solved with different tools, and RPO is the next topic.

| Term | Question it answers | Example |
|---|---|---|
| RTO | How long may this be down after a disaster? | Disbursal API back within 2 hours |
| Recovery time actual | How long did recovery really take? | Drill took 6 hours 40 minutes |
| MTTR | On average, how long do incidents take to fix? | 38 minutes across last year's incidents |
| Availability SLA | How much downtime is allowed in a period? | 99.9% a month is about 43 minutes |
| MTPD | After how long does the business itself suffer serious harm? | 6 hours; RTO must be shorter |

> If you have never timed your recovery, your RTO is a hope written in a contract.

---

## 2. Where the Minutes Go

The RTO clock starts when users are hurt, not when an engineer opens a laptop. It stops when users are served again, not when a restore says Completed.

![Timeline in two rows. Top row: a black node for the disaster at 02:00 with the cluster unreachable, then Detect, an alert pages on call, then Decide, declare a failover. Bottom row: a yellow Recover node for platform, apps and data, then Validate, smoke tests pass, then a black Switch traffic node where the RTO clock stops.](../images/openshift-rto/1796029798586-742328252.png)

*Restoring data is only one of six phases. In most first drills it is not even the slowest.*

Here is how Aadhya's first drill split across those phases.

| Phase | First drill | What ate the time |
|---|---|---|
| Detect | 25 min | Alerts went to an email inbox at night |
| Decide | 45 min | No written rule for who declares a disaster |
| Prepare platform | 80 min | Installing OADP and operators on the standby |
| Restore apps and data | 150 min | One 900 GB restore of everything |
| Validate and fix | 40 min | TLS certificates and two secrets missing |
| Switch traffic | 60 min | DNS record with a TTL of 3600 seconds |
| Total | 400 min (6h 40m) | Target was 120 min |

More than half the time had nothing to do with Velero. That is normal. The fastest wins usually come from paging, a clear decision rule, a standby that is already prepared and a short DNS TTL.

---

## 3. Setting RTO per Application

One RTO for the whole company is either too expensive or too weak. Ask the business what an hour of downtime costs for each service, then group services into tiers.

| Tier | Example services | RTO | Cost of an hour down |
|---|---|---|---|
| Tier 0 | Payments, loan disbursal API | 15 min to 2 hours | Lakhs of rupees plus contract penalties |
| Tier 1 | Customer app login, KYC checks | 4 hours | Lost sign ups and support calls |
| Tier 2 | Internal dashboards, reporting | 8 to 24 hours | Staff slowed down |
| Tier 3 | Batch analytics, test environments | 2 to 3 days | Very little |

Each step down in RTO costs real money: more standby capacity, replicated storage, more licences and more drills. Write the agreed RTO for each app in its namespace annotations or service catalogue, so the number lives somewhere people actually look.

---

## 4. Which OpenShift DR Pattern Fits Which RTO

Once a tier has an RTO, the recovery design follows from it.

![Decision diagram. A black node, the RTO the business needs, branches three ways. In yellow, under 15 minutes needs active active, two live clusters. Under 2 hours fits a warm standby with Regional-DR. Under 8 hours fits a pilot light cluster with an OADP restore.](../images/openshift-rto/1796029799845-670660918.png)

*Shorter RTO means more of the recovery is already running before the disaster happens.*

| Pattern | What is ready before the disaster | Realistic RTO |
|---|---|---|
| Cold rebuild | Only backups in a bucket; a new cluster must be installed | 1 to 3 days |
| Pilot light | A small standby cluster with OADP and operators installed | 2 to 8 hours |
| Warm standby | Standby cluster with apps from GitOps; data mirrored by ODF Regional-DR through ACM | 15 minutes to 2 hours |
| Active active | Two clusters serving traffic behind a global load balancer | Seconds to minutes |

> **Note**
> 
> Installing a new OpenShift cluster alone often takes 40 minutes or more, before any app is restored. If your RTO is shorter than a few hours, the target cluster must already exist.

---

## 5. Measuring Recovery Time in a Drill

Velero records when each restore started and finished. That gives you the recover phase precisely.

```bash
oc get restores.velero.io loans-drill-202611291040 -n openshift-adp \
  -o jsonpath='{.status.phase} {.status.startTimestamp} {.status.completionTimestamp}{"\n"}'
```

```plaintext
Completed 2026-11-29T05:10:03Z 2026-11-29T05:49:41Z
```

That restore took 39 minutes 38 seconds. But RTO covers every phase, so Aadhya wrote a small script that stamps the time at each step of the recover and validate phases and leaves a log the auditor can read.

```bash
#!/bin/bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "usage: rto-drill.sh BACKUP_NAME" >&2
  exit 1
fi

BACKUP=$1
NS=openshift-adp
RESTORE=loans-drill-$(date +%Y%m%d%H%M)
START=$(date +%s)

mark() {
  printf '%s  %4d min  %s\n' "$(date +%H:%M:%S)" $(( ($(date +%s) - START) / 60 )) "$1"
}

mark "drill started, restoring from $BACKUP"
oc create -f - <<EOF
apiVersion: velero.io/v1
kind: Restore
metadata:
  name: $RESTORE
  namespace: $NS
spec:
  backupName: $BACKUP
  includedNamespaces:
    - loans
  restorePVs: true
EOF
oc wait --for=jsonpath='{.status.phase}'=Completed "restores.velero.io/$RESTORE" -n "$NS" --timeout=3h
mark "restore completed"
oc rollout status deployment/loans-api -n loans --timeout=20m
mark "loans-api rolled out"
until curl -fsS https://loans-api.apps.ocp-dr.example.com/healthz >/dev/null; do
  sleep 10
done
mark "health check passing"
```

*set -euo pipefail stops on the first error. oc wait blocks until the Restore phase is Completed, and the curl loop waits for a real health check.*

Run it with the backup name as the only argument. On the standby cluster during the second drill the output looked like this; the timestamps are in IST on the engineer's laptop.

```plaintext
10:40:02     0 min  drill started, restoring from daily-loans-20261128213000
restore.velero.io/loans-drill-202611291040 created
restore.velero.io/loans-drill-202611291040 condition met
11:19:41    39 min  restore completed
deployment "loans-api" successfully rolled out
11:23:18    43 min  loans-api rolled out
11:24:32    44 min  health check passing
```

Detect, decide and switch traffic happen outside the script, so a second person keeps a written timeline with a clock time for each. The drill report is that timeline plus this log.

---

## 6. Aadhya's Second Drill

Aadhya took the phase table to the head of engineering and fixed the slowest phases first.

1. **Page, do not email:** disaster alerts now page the on call phone. Detect fell from 25 to 6 minutes.
2. **Write the trigger:** if the API is down for 10 minutes and the region shows errors, the on call lead declares a disaster without waiting for approval. Decide fell to 5 minutes.
3. **Keep the standby ready:** OADP, operators, certificates and secrets are synced to the standby by Argo CD every day.
4. **Move the database to Regional-DR:** ODF mirrors the database volumes every 5 minutes, so only the document store needs an OADP restore.
5. **Shorten DNS:** the API record now has a 60 second TTL and a health checked failover record.
6. **Rehearse every quarter:** with the script above and a written timeline.

The second drill took **68 minutes** from the declared disaster to the first real loan disbursed from the standby cluster: 6 to detect, 5 to decide, 44 to recover, 8 to validate and 5 to switch traffic. That is inside the 2 hour RTO with almost an hour of margin, and the auditor closed the finding.

> 💡 **The margin matters**
> 
> A drill on a calm Sunday is the best case. A real disaster happens at 2 AM with tired people and half working tools. If your drill only just meets the RTO, the real event will not. Aim for drills that finish in about half the RTO.

---

## 7. Common Myths

**✅ Pros**

- Reality: the business sets RTO from the cost of downtime; engineers prove it.
- Reality: the clock runs from user impact until users are served again.
- Reality: only a timed drill shows whether you meet the RTO.
- Reality: different apps deserve different RTOs and designs.

**❌ Cons**

- Myth: RTO is whatever the restore tool can manage.
- Myth: RTO ends when the Velero restore shows Completed.
- Myth: having backups means you meet your RTO.
- Myth: every service needs the same 15 minute RTO.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Timing only the restore | Detect, decide and DNS are ignored | Time every phase from user impact |
| No written disaster trigger | Teams wait for approval while down | Agree in advance who declares and when |
| Standby missing operators or secrets | Hours spent installing during the outage | Sync the standby with GitOps daily |
| Long DNS TTL | Users keep hitting the dead cluster | Use a short TTL for failover records |
| Drill once, trust forever | Changes since the drill break recovery | Drill every quarter and after big changes |
| RTO equal to drill time | No room for a real 2 AM event | Keep drills near half the RTO |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is RTO? | Maximum acceptable downtime after a disaster, set by the business |
| RTO versus RPO? | Time to recover versus how much data may be lost |
| RTO versus MTTR? | Target for disasters versus average fix time across incidents |
| How do you prove an RTO on OpenShift? | Timed drills, Velero restore timestamps, a phase timeline |
| How do you reduce RTO? | Paging, a disaster trigger, warm standby, Regional-DR, short DNS TTL |

#### A weak answer and a strong one

> RTO is the time it takes to restore a backup. Ours is about 40 minutes because that is how long Velero takes.

> RTO is the longest downtime the business accepts after a disaster, measured from user impact to users served again. For our disbursal API it is 2 hours. We split recovery into detect, decide, recover, validate and switch traffic, and time each in quarterly drills with Velero restore timestamps and a script. Our last drill took 68 minutes, so we have margin. Paging, a written trigger, a warm standby and a 60 second DNS TTL cut it from 6 hours 40.

The strong answer treats RTO as a business target, measures all of it and shows how it was improved with a real number.

---

## 10. Try This Today

Measure a real recovery time for free in about 45 minutes.

- **Set up:** a kind cluster with Velero and MinIO, or the two cluster lab from the previous topic.
- **Deploy:** a small app with a PVC holding about 1 GB of data in a namespace called `demo`, and back it up with `velero backup create demo-1 --include-namespaces demo`.
- **Break it:** delete the namespace and start a stopwatch the moment you do.
- **Recover:** run a version of the drill script above against your backup, with your own deployment and health URL.
- **Write it down:** the time for each phase, then pick one change that would cut the slowest phase and run the drill again.

---

## 11. Key Takeaways

- RTO is the maximum downtime the business accepts after a disaster, set per service from the cost of an outage.
- The clock runs from user impact to users served again, across detect, decide, recover, validate and switch traffic.
- Shorter RTOs need more of the recovery running in advance: pilot light, warm standby or active active.
- Prove RTO with timed drills using Velero timestamps, a script and a written timeline, and keep drills near half the target.
- Next up is **RPO**, which covers the other half of the promise: how much recent data you are allowed to lose.
