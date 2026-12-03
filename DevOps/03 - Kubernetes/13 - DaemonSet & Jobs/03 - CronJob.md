# CronJob

*Kubernetes › DaemonSet & Jobs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-cronjob

Samar worked as a platform engineer at a lending startup in Pune that served about 1.2 lakh borrowers. For three years one EC2 machine called `ops-01` had run the nightly ledger report from a crontab line: `30 1 * * *`. At 1:30 AM it read the day's repayments, locked two Postgres tables for around 20 minutes and emailed a PDF to the finance team. Nobody thought about it. It just worked.

In October the company moved everything to Amazon EKS and retired `ops-01`. Samar copied the same schedule into a Kubernetes CronJob, saw the first test run succeed and moved on. The next morning at 7:00 AM, right when borrowers opened the app to pay their EMIs, the report started, the tables locked, and payment screens hung for 25 minutes. Support logged 640 complaints. A week later a slow night made two reports run on top of each other, and the finance team got two different totals for the same day.

The YAML was not wrong. Samar simply did not yet know how a CronJob thinks about time, overlaps and missed runs. This lesson covers exactly that.

![Map of this topic. A black header node says CronJob and points to six parts. Schedule syntax, five fields and macros. Time zones, timeZone set to Asia/Kolkata. The controller loop, a new Job every tick. Overlaps and misses, concurrency and deadlines. Samar's 7 AM report, which ran 5.5 hours late. And interview questions, what they really ask.](../images/kubernetes-cronjob/1796028848802-856569895.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CronJob Is

> 💡 **In one line**
> 
> A CronJob is a Kubernetes object that creates a fresh Job on a repeating schedule written in cron syntax, so a task like a backup or a report runs to completion at fixed times without anyone applying it by hand.

You already know the Job: it runs Pods until a task finishes successfully, then stops. A CronJob adds a clock on top. It holds a `schedule` and a `jobTemplate`, and each time the schedule fires, Kubernetes stamps out a brand new Job from that template.

CronJob lives in the `batch/v1` API group and has been stable since Kubernetes 1.21. Think of it as the crontab on `ops-01`, except it survives the loss of any machine and gives you real controls for overlaps and late starts.

---

## 2. How the CronJob Controller Works

The CronJob controller runs inside `kube-controller-manager` on the control plane. It does not keep a process sleeping until 1:30 AM. It keeps checking each CronJob, works out the most recent time the schedule should have fired, and decides whether a Job needs to be created for it.

![How a CronJob turns into Pods, top to bottom. The CronJob object, in black, holds the schedule, timeZone and jobTemplate. The CronJob controller runs inside kube-controller-manager. At each tick it creates a new Job, highlighted in yellow, named after the CronJob plus the scheduled minute. The Job controller then creates Pods and retries failures. Finally history cleanup keeps 3 successful and 1 failed Job by default.](../images/kubernetes-cronjob/1796028849699-737241362.png)

*The CronJob only creates Jobs. The Job controller does the real work of running and retrying Pods.*

- **One Job per scheduled time:** the Job name is the CronJob name plus the scheduled time in minutes since the Unix epoch, for example `loan-ledger-report-29933040`. That fixed suffix is why the CronJob name itself must stay at 52 characters or fewer.
- **Pods come from the Job:** the CronJob never touches Pods directly. Failed Pods are retried by the Job according to its `backoffLimit`.
- **History is trimmed:** finished Jobs are kept for inspection, then deleted. The defaults are `successfulJobsHistoryLimit: 3` and `failedJobsHistoryLimit: 1`.

> **Note**
> 
> The Kubernetes docs say a CronJob creates a Job approximately once per scheduled time. In rare cases, such as controller restarts or clock trouble, two Jobs or no Job can be created for one time. Write your task so that running it twice is safe.

---

## 3. Reading the Schedule Field

The `schedule` uses the same five fields as Linux cron: minute, hour, day of month, month and day of week. Day of week runs from 0 to 6, with 0 meaning Sunday.

```plaintext
# ┌───── minute (0 to 59)
# │ ┌───── hour (0 to 23)
# │ │ ┌───── day of month (1 to 31)
# │ │ │ ┌───── month (1 to 12)
# │ │ │ │ ┌───── day of week (0 to 6, Sunday is 0)
# │ │ │ │ │
  30 1 * * *
```

*The five fields of a cron expression. This one means 1:30 every day.*

| Expression | Meaning | Typical use |
|---|---|---|
| `30 1 * * *` | Every day at 1:30 | Nightly report or backup |
| `*/15 * * * *` | Every 15 minutes | Sync or cleanup task |
| `0 9 * * 1-5` | 9:00 on weekdays | Business hours reminder |
| `0 0 1 * *` | Midnight on the 1st of each month | Monthly invoices |
| `@hourly` | Same as `0 * * * *` | Cache warm up |
| `@daily` or `@midnight` | Same as `0 0 * * *` | Log compaction |
| `@weekly` | Same as `0 0 * * 0` | Weekly cost report |

---

## 4. A Production Ready CronJob

Here is the manifest Samar ended up with. Every field below the schedule exists because of something that went wrong in the first month.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: loan-ledger-report
  namespace: finance
spec:
  schedule: "30 1 * * *"
  timeZone: "Asia/Kolkata"
  concurrencyPolicy: Forbid
  startingDeadlineSeconds: 600
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 3
  jobTemplate:
    spec:
      backoffLimit: 2
      activeDeadlineSeconds: 3600
      template:
        spec:
          restartPolicy: OnFailure
          containers:
            - name: report
              image: registry.example.com/finance/ledger-report:2.4.1
              args: ["--date", "yesterday"]
              envFrom:
                - secretRef:
                    name: ledger-db
              resources:
                requests:
                  cpu: 500m
                  memory: 512Mi
                limits:
                  memory: 1Gi

```

*cronjob-ledger-report.yaml*

- **schedule and timeZone:** run at 1:30 AM India time, whatever time zone the cluster nodes use.
- **concurrencyPolicy: Forbid:** if last night's report is still running, skip tonight's start instead of running two.
- **startingDeadlineSeconds: 600:** if the controller could not start the run within 10 minutes of 1:30, skip it rather than lock tables at 7 AM.
- **failedJobsHistoryLimit: 3:** keep the last three failed runs so their Pods and logs are still there in the morning.
- **backoffLimit and activeDeadlineSeconds:** Job level guards: at most 2 retries, and no run may last longer than an hour.
- **restartPolicy: OnFailure:** a Job Pod must use OnFailure or Never. Always is rejected.

```bash
kubectl apply -f cronjob-ledger-report.yaml
kubectl get cronjob -n finance
```

*Apply the CronJob and list it.*

```plaintext
cronjob.batch/loan-ledger-report created
NAME                 SCHEDULE     TIMEZONE       SUSPEND   ACTIVE   LAST SCHEDULE   AGE
loan-ledger-report   30 1 * * *   Asia/Kolkata   False     0        <none>          8s
```

This output is from kubectl 1.33 against an EKS cluster; older kubectl versions do not print the TIMEZONE column. `ACTIVE` counts running Jobs and `LAST SCHEDULE` stays `<none>` until the first run.

---

## 5. Time Zones: Why the Report Ran at 7 AM

On `ops-01` the crontab used the machine's local time, which was set to IST. A CronJob without `timeZone` uses the time zone of the kube-controller-manager process. On EKS, GKE, AKS and most managed clusters, that is UTC. So `30 1 * * *` meant 1:30 UTC, which is 7:00 AM in India, five and a half hours late.

The `spec.timeZone` field, stable since Kubernetes 1.27, fixes this. It takes an IANA time zone name such as `Asia/Kolkata`, `Europe/London` or `Etc/UTC`. India has no daylight saving, so an IST schedule never shifts.

| Approach | What happens | Verdict |
|---|---|---|
| No timeZone, schedule in IST hours | Runs in UTC, 5.5 hours late | The bug Samar hit |
| No timeZone, schedule converted to UTC | Works, but readers must do the maths | Acceptable, easy to get wrong |
| `timeZone: "Asia/Kolkata"` | Runs at the IST time written | Clear and recommended |
| `CRON_TZ=` inside the schedule | Rejected by the API server since 1.29 | Never supported, do not use |

---

## 6. Overlaps and Missed Runs

Two questions decide what happens each time a scheduled time arrives: is it too late to start, and is the previous run still going?

![Decision flow when a scheduled time arrives, shown in black at the top. First check: are we still inside the deadline set by startingDeadlineSeconds? If no, the run is skipped and counted as missed, in grey. If yes, the next check, in yellow, is whether the previous Job is still running. If no, the new Job is created, in black. If yes, concurrencyPolicy decides, also in yellow, with three outcomes: Allow, both Jobs run together. Forbid, this run is skipped. Replace, the old Job is deleted and the new one starts.](../images/kubernetes-cronjob/1796028850538-738128883.png)

*Deadline first, then the overlap rule.*

| concurrencyPolicy | If the previous Job is still running | Good for |
|---|---|---|
| `Allow` (default) | Starts another Job alongside it | Independent tasks, such as sending separate batches |
| `Forbid` | Skips this run completely | Reports, backups, anything that locks or writes shared data |
| `Replace` | Deletes the running Job and starts the new one | Only the latest result matters, such as refreshing a cache |

Samar's double report came from the default `Allow`. `Forbid` would have skipped the second run.

#### startingDeadlineSeconds and catching up

If the control plane is down, or `suspend` is on, scheduled times pass with no Job. When the controller looks again, it does not replay every missed run. It considers only the most recent missed time and starts that one if it is still within `startingDeadlineSeconds`. Without a deadline, a long outage can trigger a surprise run hours later. Kubernetes also gives up and logs an error when it counts more than 100 missed schedules, which is another reason to set a deadline. Keep the value at 10 seconds or more, because the controller does not check every second.

---

## 7. Running and Operating CronJobs With kubectl

#### See past runs and their status

```bash
kubectl get jobs -n finance
kubectl logs job/loan-ledger-report-29933040 -n finance --tail=3
```

```plaintext
NAME                          STATUS     COMPLETIONS   DURATION   AGE
loan-ledger-report-29930160   Complete   1/1           14m        2d5h
loan-ledger-report-29931600   Complete   1/1           12m        29h
loan-ledger-report-29933040   Complete   1/1           13m        5h12m
report date 2026-11-29: 18,412 repayments, Rs 9.6 crore
pdf written to /tmp/ledger-2026-11-29.pdf
email sent to finance-team, exit 0
```

These are sample outputs from Samar's cluster; your names and numbers will differ. The STATUS column appears in kubectl 1.30 and later.

#### Read what the controller decided

```bash
kubectl describe cronjob loan-ledger-report -n finance | tail -5
```

```plaintext
  Type    Reason            Age    From                Message
  ----    ------            ----   ----                -------
  Normal  SuccessfulCreate  5h12m  cronjob-controller  Created job loan-ledger-report-29933040
  Normal  SawCompletedJob   4h59m  cronjob-controller  Saw completed job: loan-ledger-report-29933040, status: Complete
  Normal  SuccessfulDelete  4h59m  cronjob-controller  Deleted job loan-ledger-report-29928720
```

#### Trigger a run now, without waiting for the schedule

```bash
kubectl create job ledger-manual-1130 --from=cronjob/loan-ledger-report -n finance
```

*Creates a one off Job from the CronJob's jobTemplate. Perfect for testing or rerunning a failed night.*

```plaintext
job.batch/ledger-manual-1130 created
```

#### Pause and resume during maintenance

```bash
kubectl patch cronjob loan-ledger-report -n finance -p '{"spec":{"suspend":true}}'
kubectl patch cronjob loan-ledger-report -n finance -p '{"spec":{"suspend":false}}'
```

*suspend stops new Jobs from being created. A Job that is already running keeps running.*

```plaintext
cronjob.batch/loan-ledger-report patched
cronjob.batch/loan-ledger-report patched
```

---

## 8. Samar's Report, Fixed Properly

Two weeks after the 7 AM incident, Samar rolled out the new manifest with a short checklist the team now uses for every CronJob.

1. **Write the schedule in the business time zone:** `timeZone: "Asia/Kolkata"` with `30 1 * * *`.
2. **Pick the overlap rule on purpose:** `Forbid`, because two reports must never write together.
3. **Set a late start limit:** `startingDeadlineSeconds: 600`, so a delayed run never lands in business hours.
4. **Bound each run:** `activeDeadlineSeconds: 3600` and `backoffLimit: 2`.
5. **Keep evidence:** `failedJobsHistoryLimit: 3`, and an alert on failed Jobs in the finance namespace.
6. **Test without waiting:** `kubectl create job --from=cronjob/...` in staging before every change.

The report has run at 1:30 AM IST for 40 nights in a row since then. Payment screens have not frozen once, and the finance team gets one PDF a day with one total.

> 💡 **What changed**
> 
> Nothing about the report code. Samar stopped treating a CronJob as a crontab line and started answering three questions for every schedule: in which time zone, what if the last run is still going, and how late is too late.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: without timeZone, the schedule follows the controller's zone, usually UTC on managed clusters.
- Reality: the default Allow lets runs overlap, so choose Forbid when runs share data.
- Reality: after downtime only the latest missed run may start, never all of them.
- Reality: suspend stops new runs, but a Job already running carries on.

**❌ Cons**

- Myth: a CronJob runs in the time zone of my laptop or my country.
- Myth: Kubernetes never starts a run while the last one is still going.
- Myth: after an outage, every missed run is replayed one by one.
- Myth: suspending a CronJob kills the Job that is running right now.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying a crontab line without timeZone | Runs hours early or late | Set timeZone to an IANA name |
| Leaving concurrencyPolicy at Allow for backups | Two runs write the same data | Use Forbid for shared state |
| No startingDeadlineSeconds | A delayed run starts at a bad hour | Set a deadline that matches the task |
| failedJobsHistoryLimit: 0 | Failed Pods and logs vanish before anyone looks | Keep at least 1 to 3 failed Jobs |
| Short ttlSecondsAfterFinished in jobTemplate | Jobs are deleted before history limits matter | Use history limits, or a TTL of hours |
| Using restartPolicy: Always | The API server rejects the Job template | Use OnFailure or Never |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a CronJob relate to a Job? | It creates a new Job from jobTemplate at each scheduled time; the Job runs and retries Pods |
| Your CronJob runs at the wrong hour. Why? | Controller time zone is usually UTC; fix with spec.timeZone |
| What are the concurrencyPolicy options? | Allow, Forbid, Replace, and when each one fits |
| What does startingDeadlineSeconds do? | Limits how late a run may start; missed runs are not all replayed |
| How do you run a CronJob right now? | kubectl create job name --from=cronjob/name |
| Why should CronJob tasks be idempotent? | Kubernetes may rarely create two Jobs or none for one schedule |

#### A weak answer and a strong one

> A CronJob is like cron in Linux. You give it a schedule and it runs your container at that time.

> A CronJob creates a new Job from its jobTemplate each time the schedule fires, and the Job handles Pods and retries. In production I always set timeZone, because managed clusters run the controller in UTC, plus concurrencyPolicy Forbid for anything that writes shared data and a startingDeadlineSeconds so a late run does not hit business hours. We once had a report lock payment tables at 7 AM IST for exactly that reason. I keep the task idempotent and test with kubectl create job --from.

---

## 11. Try This Today

Use a free local cluster such as kind, minikube or the Kubernetes playgrounds on Killercoda. The whole exercise takes about 15 minutes.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: hello-every-minute
spec:
  schedule: "*/1 * * * *"
  timeZone: "Asia/Kolkata"
  concurrencyPolicy: Forbid
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: Never
          containers:
            - name: hello
              image: busybox:1.36
              command: ["sh", "-c", "date; echo hello from a CronJob"]

```

*hello-cron.yaml*

- **Apply it:** `kubectl apply -f hello-cron.yaml`, then run `kubectl get jobs --watch` and see a new Job appear each minute.
- **Read a run:** `kubectl logs job/<one of the job names>` and check the printed date is in IST.
- **Trigger by hand:** `kubectl create job hello-now --from=cronjob/hello-every-minute`.
- **Watch history trimming:** after five minutes, count the Jobs. Only three successful ones should remain.
- **Pause it:** patch `suspend` to true and confirm no new Jobs appear, then delete the CronJob.

---

## 12. Key Takeaways

- A CronJob creates a fresh Job from its jobTemplate at every scheduled time; the Job does the running and retrying.
- Always set `timeZone`; managed clusters usually evaluate schedules in UTC.
- Choose `concurrencyPolicy` deliberately: Allow overlaps, Forbid skips, Replace swaps.
- `startingDeadlineSeconds` stops late runs, and missed runs are never all replayed.
- Keep tasks idempotent, keep some failed history, and test with `kubectl create job --from`.
- Next up is **Use Cases**, which shows when to reach for a DaemonSet, a Job or a CronJob, and how real teams combine them.
