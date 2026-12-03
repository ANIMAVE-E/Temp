# CronJobs

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cronjobs

Pihu works as a platform engineer at a health insurance company in Pune. For six years the nightly policy renewal report ran from a crontab line on an old CentOS VM: `0 0 * * *`, every midnight, about 40 minutes of work, then an email with a CSV to the renewals team and reminder mails to roughly 18,000 policyholders. When the VM was finally retired, Pihu moved the script into a container and created an OpenShift CronJob with the exact same schedule line.

The first morning, the renewals head called at 9 AM. The report had landed at 5:30 AM, not midnight. A week later, at month end, the data was three times bigger and the run took 70 minutes. Pihu had also moved the hourly reminder sync over with `0 * * * *`, and on that busy day two copies of it ran at once. 4,200 customers got the same reminder twice, and the database connection pool of 50 ran dry for 20 minutes. Same script, same schedule, very different behaviour. The cause was not the script. It was the CronJob settings Pihu had never looked at.

![Map of this topic. A black header node named CronJobs points to six parts. What a CronJob is, Jobs on a clock. CronJob, Job, Pod, who creates what. Schedule and time zone, cron syntax and Asia/Kolkata. Safety settings, concurrency, deadlines and history. Pihu's fix, the midnight report. And interview questions, what they really ask.](../images/openshift-cronjobs/1796026520482-972352252.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CronJob Is

> 💡 **In one line**
> 
> A CronJob is a Kubernetes object, fully supported in OpenShift, that creates a new Job on a repeating schedule written in cron syntax, so batch work like reports, backups and cleanups runs on time without a server crontab.

A **Job** runs a pod until the work finishes successfully, then stops. A **CronJob** sits one level above and says *when* to create those Jobs. It uses the stable `batch/v1` API, the same one plain Kubernetes uses, so any CronJob YAML you have written for Kubernetes works in an OpenShift project.

Typical uses are nightly reports, database dumps to object storage, cache warmers, certificate checks, clearing old files and sending scheduled emails. Anything that a Linux crontab used to do on a single VM can become a CronJob, with the big gain that the cluster picks a healthy node for each run, keeps logs and restarts failed attempts.

> A crontab line belongs to one machine. A CronJob belongs to the cluster.

---

## 2. How CronJob, Job and Pod Fit Together

Three objects work as a chain. Knowing this chain is what makes debugging easy, because each level has its own status and events.

![Flow from top to bottom. A black node, the CronJob object, holds the schedule plus a Job template. It feeds the CronJob controller, highlighted in yellow, which sees a scheduled time arrive. The controller creates a Job named policy-report-29932950. The Job creates a Pod that runs the container once. Finally the result is kept as Complete or Failed in the history.](../images/openshift-cronjobs/1796026521642-531868342.png)

*The CronJob never runs containers itself. It only creates Jobs, and Jobs create pods.*

- **CronJob:** holds the schedule, the policies and a `jobTemplate`. It does no work on its own.
- **CronJob controller:** part of the controller manager on the control plane. When a scheduled time arrives it creates a Job from the template.
- **Job:** named after the CronJob plus a number, the scheduled time in minutes since the Unix epoch. That is why CronJob names must be 52 characters or fewer.
- **Pod:** the Job creates one or more pods and retries failures up to `backoffLimit`.

---

## 3. Schedule Syntax and Time Zones

The `schedule` field uses the standard five field cron format: minute, hour, day of month, month, day of week.

| Schedule | Meaning | Typical use |
|---|---|---|
| 0 0 * * * | Every day at 00:00 | Nightly report |
| */15 * * * * | Every 15 minutes | Sync or cache refresh |
| 30 2 * * 1-5 | 02:30 on Monday to Friday | Weekday database dump |
| 0 9 1 * * | 09:00 on the 1st of each month | Monthly invoice run |
| @hourly | Same as 0 * * * * | Short macro form |
| @daily | Same as 0 0 * * * | Short macro form |

Here is the trap that caught Pihu. Without a time zone, the schedule is read in the time zone of the controller manager. On OpenShift the control plane clock is UTC, so `0 0 * * *` means midnight UTC, which is 5:30 AM in India. The fix is the `timeZone` field, which takes an IANA name such as `Asia/Kolkata`. It has been stable since Kubernetes 1.27, which means OpenShift 4.14 and later.

> **Note**
> 
> Do not put CRON_TZ= or TZ= inside the schedule string. That form is not supported in Kubernetes. Use the separate timeZone field.

---

## 4. Your First CronJob YAML

This is the corrected version of Pihu's report CronJob. Every field earns its place.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: policy-report
  namespace: claims-reports
spec:
  schedule: "0 0 * * *"
  timeZone: "Asia/Kolkata"
  concurrencyPolicy: Forbid
  startingDeadlineSeconds: 600
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 2
  jobTemplate:
    spec:
      backoffLimit: 2
      activeDeadlineSeconds: 3000
      template:
        spec:
          restartPolicy: Never
          containers:
            - name: report
              image: image-registry.openshift-image-registry.svc:5000/claims-reports/policy-report:1.4
              args: ["--date", "yesterday", "--send-email"]
              envFrom:
                - secretRef:
                    name: report-db
              resources:
                requests:
                  cpu: 250m
                  memory: 512Mi
                limits:
                  memory: 1Gi
              securityContext:
                allowPrivilegeEscalation: false
                runAsNonRoot: true
                capabilities:
                  drop: ["ALL"]
                seccompProfile:
                  type: RuntimeDefault
```

*policy-report-cronjob.yaml: runs at midnight India time, never overlaps, gives up after 50 minutes.*

- **restartPolicy:** must be `Never` or `OnFailure` for pods made by Jobs. `Always` is rejected.
- **image:** points to the OpenShift internal registry service on port 5000, where Pihu's build pushed the image.
- **envFrom secretRef:** loads database credentials from a Secret instead of baking them into the image.
- **securityContext:** matches what the default `restricted-v2` SCC expects. OpenShift runs the container with a random UID from the project's range, so the image must not need root.

```bash
oc apply -f policy-report-cronjob.yaml
oc get cronjob policy-report
```

*Create the CronJob in the current project and list it.*

On an OpenShift 4.18 cluster the output looks like this; your ages will differ.

```plaintext
cronjob.batch/policy-report created
NAME            SCHEDULE    TIMEZONE       SUSPEND   ACTIVE   LAST SCHEDULE   AGE
policy-report   0 0 * * *   Asia/Kolkata   False     0        <none>          8s
```

You can also create a simple CronJob without YAML, which is handy for quick tests.

```bash
oc create cronjob hello --image=registry.access.redhat.com/ubi9/ubi-minimal --schedule='*/5 * * * *' -- date
```

---

## 5. The Settings That Keep Runs Safe

Most CronJob incidents come from leaving these fields at their defaults. This table is worth keeping open while you write any CronJob.

| Field | Default | What it controls |
|---|---|---|
| concurrencyPolicy | Allow | What happens if the previous Job is still running when the next time arrives |
| startingDeadlineSeconds | not set | How late a missed run may still start; older runs are skipped |
| successfulJobsHistoryLimit | 3 | How many finished Jobs and their pods are kept for logs |
| failedJobsHistoryLimit | 1 | How many failed Jobs are kept for debugging |
| suspend | false | Pauses new runs without deleting the CronJob |
| backoffLimit (Job) | 6 | How many pod retries before the Job is marked Failed |
| activeDeadlineSeconds (Job) | not set | Hard time limit for the whole Job, retries included |

![Decision flow. A black node says the scheduled time arrives, 0 0 * * * in Asia/Kolkata. A yellow question node asks whether the last Job is still running. If no, start a new Job, a normal run. If yes, a node says concurrencyPolicy decides, and it leads to three outcomes side by side: Allow, start another so both run. Forbid, highlighted in yellow, skip this run. Replace, stop the old Job and start a new one.](../images/openshift-cronjobs/1796026523023-558314680.png)

*concurrencyPolicy only matters when a run is still going at the next scheduled time.*

For anything that sends emails, charges money or writes to a shared table, `Forbid` is the safe choice. `Replace` suits work where only the newest result matters, like refreshing a cache. `Allow` is fine only for short, independent tasks.

One more detail. If `startingDeadlineSeconds` is not set and the controller finds more than 100 missed start times, for example after a long control plane outage or a suspended CronJob, it stops scheduling and logs an error. Setting a deadline such as 600 seconds avoids this, because only the last 10 minutes are checked.

---

## 6. Everyday oc Commands

#### Run it now without waiting for the schedule

```bash
oc create job policy-report-manual-1 --from=cronjob/policy-report
oc get jobs -w
```

*Creates a one off Job from the CronJob's template. This is the best way to test a new CronJob.*

```plaintext
job.batch/policy-report-manual-1 created
NAME                     STATUS    COMPLETIONS   DURATION   AGE
policy-report-manual-1   Running   0/1           12s        12s
policy-report-manual-1   Complete  1/1           38m        38m
```

#### Read the logs and events

```bash
oc logs job/policy-report-29932950
oc describe cronjob policy-report | tail -6
```

```plaintext
Events:
  Type    Reason            Age   From                Message
  ----    ------            ----  ----                -------
  Normal  SuccessfulCreate  9h    cronjob-controller  Created job policy-report-29932950
  Normal  SawCompletedJob   8h    cronjob-controller  Saw completed job: policy-report-29932950, condition: Complete
  Normal  SuccessfulDelete  8h    cronjob-controller  Deleted job policy-report-29928630
```

The `SuccessfulDelete` event is the history limit at work: the oldest finished Job was removed so only three remain.

#### Pause and resume

```bash
oc patch cronjob policy-report -p '{"spec":{"suspend":true}}'
oc patch cronjob policy-report -p '{"spec":{"suspend":false}}'
```

*Suspend during a database migration, then resume. Running Jobs are not stopped by suspend.*

In the OpenShift web console the same objects appear under **Workloads** then **CronJobs** and **Jobs**, with logs one click away on each pod.

---

## 7. Pihu's Fix, Step by Step

With the chain and the settings clear, Pihu fixed both jobs in one afternoon.

1. **Fix the clock:** add `timeZone: "Asia/Kolkata"` to both CronJobs, keeping `0 0 * * *` for the report.
2. **Stop overlaps:** set `concurrencyPolicy: Forbid` on the hourly reminder sync, so a slow month end run makes the next hour skip instead of doubling up.
3. **Cap the run time:** `activeDeadlineSeconds: 3000` ends a stuck report after 50 minutes, and `backoffLimit: 2` limits retries.
4. **Make reminders idempotent:** the script now records each sent reminder in a table and skips anyone already mailed that day.
5. **Test on demand:** `oc create job --from=cronjob/policy-report` proved the run took 38 minutes and finished cleanly.
6. **Watch failures:** an alert fires when a Job owned by these CronJobs ends in Failed.

The next month end, the report arrived at 12:38 AM, the reminder sync skipped one hour cleanly when a run took 70 minutes, and not a single customer got a duplicate mail.

> 💡 **What changed**
> 
> The script stayed the same. Pihu stopped treating a CronJob like a crontab line and set the time zone, the overlap rule and the time limit on purpose.

---

## 8. Common Myths

**✅ Pros**

- Reality: without timeZone, the schedule follows the control plane clock, which is UTC on OpenShift.
- Reality: the default concurrencyPolicy is Allow, so overlapping runs are possible.
- Reality: Kubernetes only promises about one Job per scheduled time, so code must handle a rare double or missed run.
- Reality: oc create job --from=cronjob lets you test a CronJob right now.

**❌ Cons**

- Myth: a CronJob runs in the same time zone as your laptop.
- Myth: a CronJob never starts a run while the last one is still going.
- Myth: CronJobs guarantee exactly one run per schedule.
- Myth: you have to wait for the schedule to see if a CronJob works.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No timeZone field | Runs 5:30 hours early or late for India | Set timeZone: Asia/Kolkata |
| Leaving concurrencyPolicy at Allow | Slow runs overlap and repeat work | Use Forbid or Replace for real jobs |
| restartPolicy: Always | The API rejects the CronJob | Use Never or OnFailure |
| No activeDeadlineSeconds | A hung run blocks every later run under Forbid | Set a hard time limit |
| Image that needs root | Pod fails under the restricted-v2 SCC | Build images that run as any UID |
| History limits set to 0 | No logs left to debug a failure | Keep at least 1 failed Job |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a CronJob run work? | CronJob controller creates a Job, the Job creates pods, results kept in history |
| What are the concurrencyPolicy options? | Allow, Forbid, Replace, and when to use each |
| Why did a job run at the wrong hour? | Schedule read in controller time zone, UTC; fix with timeZone |
| What does startingDeadlineSeconds do? | Skips runs that are too late and avoids the 100 missed schedules stop |
| How do you test a CronJob? | oc create job --from=cronjob/name, then logs and describe |

#### A weak answer and a strong one

> A CronJob is like Linux cron. You give it a schedule and it runs your container.

> A CronJob creates a Job from its template at each scheduled time, and the Job runs pods until success or the backoff limit. I always set timeZone, because OpenShift reads schedules in UTC by default, and concurrencyPolicy Forbid with activeDeadlineSeconds for anything that sends mail. When a midnight report of ours ran at 5:30 AM, the timeZone field fixed it, and I test every change with oc create job --from.

The strong answer explains the chain, names the risky defaults and ends with a real fix the candidate made.

---

## 11. Try This Today

This takes about 20 minutes on the free Developer Sandbox for Red Hat OpenShift or on OpenShift Local on your laptop.

- **Create:** `oc create cronjob hello --image=registry.access.redhat.com/ubi9/ubi-minimal --schedule='*/2 * * * *' -- date`
- **Watch:** `oc get jobs -w` and see a new Job appear every two minutes.
- **Add a time zone:** `oc edit cronjob hello`, set `timeZone: Asia/Kolkata` and check the TIMEZONE column.
- **Force an overlap:** change the command to `sleep 200`, set `concurrencyPolicy: Forbid` and see runs being skipped.
- **Clean up:** `oc delete cronjob hello`, which also removes its Jobs and pods.

---

## 12. Key Takeaways

- A CronJob creates Jobs on a cron schedule, and Jobs create the pods that do the work.
- Without timeZone, schedules use UTC on OpenShift; set timeZone: Asia/Kolkata for Indian times.
- concurrencyPolicy defaults to Allow; use Forbid or Replace for anything that must not overlap.
- startingDeadlineSeconds, activeDeadlineSeconds, backoffLimit and history limits keep runs safe and debuggable.
- oc create job --from=cronjob/name is the quickest way to test a CronJob.
- Next up is **ReplicationControllers**, which shows the original way Kubernetes and OpenShift kept a fixed number of pods running and why newer objects replaced it.
