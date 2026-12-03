# Cloud Scheduler

*Google Cloud › Messaging & Event-Driven Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-scheduler

Ved was the only DevOps engineer at a B2B ordering platform in Pune that served about 1,800 kirana distributors. Every night at 2 AM a Python script generated GST invoices for the previous day, and at 6 AM another one emailed summaries to every distributor. Both lived in the crontab of a single `e2-medium` VM called `cron-box`. The VM cost around ₹2,600 a month and did almost nothing for 23 hours a day.

In November the platform team moved all VMs to a managed instance group with a fresh image. Nobody copied the crontab, because nobody remembered it was there. For three nights no invoices were generated. The finance team noticed on the fourth morning, when 140 distributors called to ask why their invoices were missing. Ved also found a second surprise while digging: the crontab had been written in UTC, so the "2 AM" job had actually been running at 7:30 AM IST, right in the middle of morning orders.

Ved wanted scheduled work that could not vanish with a VM, that understood Indian time, that retried on failure and that showed up in logs and alerts. That is exactly what Cloud Scheduler is for.

![Map of this topic. At the top is Cloud Scheduler. Below it, in a dashed box, are six parts: managed cron with no VM to babysit. Schedules and time zones, unix cron and Asia/Kolkata. Three target types, HTTP, Pub/Sub and App Engine. Auth and retries, OIDC, OAuth and backoff. gcloud and Terraform, to create, run and pause jobs. And interview questions, what they really ask.](../images/gcp-cloud-scheduler/1796027051142-37699181.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Scheduler Actually Is

> 💡 **In one line**
> 
> Cloud Scheduler is Google Cloud's fully managed cron service: you define a job with a schedule and a time zone, and at each scheduled time Google sends an HTTP request, publishes a Pub/Sub message or calls an App Engine handler for you, with retries and logs built in.

A scheduler job does not run your code. It only **triggers** something that runs your code, such as a Cloud Run service, a Cloud Run job, a Cloud Run function, a GKE service behind a load balancer or any public HTTPS endpoint. This is the most important idea in the topic. Cloud Scheduler is the alarm clock, not the worker.

Each job lives in a region, such as `asia-south1` (Mumbai) or `asia-south2` (Delhi). Google runs the scheduling infrastructure, so there is no VM to patch, no crontab to lose and no single machine whose reboot silently stops your jobs.

> Cron on a VM tells the machine what to do. Cloud Scheduler tells the cloud what to trigger.

#### Compared with other options

|  | crontab on a VM | Cloud Scheduler | Cloud Tasks |
|---|---|---|---|
| What starts work | A fixed schedule on one machine | A fixed schedule, run by Google | Your code adds a task to a queue |
| Servers to manage | The VM, its OS and its crontab | None | None |
| Retries | Write them yourself | Built in, up to 5 per run | Built in, per task |
| Time zones | The VM's system clock | Set per job | Not schedule based |
| Visibility | Local log files, if any | Cloud Logging and job status | Queue metrics and logs |
| Cost | The VM runs all month | $0.10 per job per month, 3 jobs free per billing account | Per million operations, with a free tier |
| Best for | Work that must run on that exact VM | Time based triggers | Work created by events or users |

Ved needed only two jobs, which fit inside the free tier of 3 jobs per billing account, and Cloud Scheduler bills per job, not per run, so even an every minute job costs the same as a daily one.

---

## 2. Schedules and Time Zones

Schedules use the same five field unix cron format you already know from Linux: minute, hour, day of month, month and day of week.

| Schedule | Meaning | Typical use |
|---|---|---|
| `0 2 * * *` | Every day at 2:00 AM | Nightly invoices or reports |
| `*/15 * * * *` | Every 15 minutes | Syncing stock from a partner API |
| `30 9 * * 1-5` | 9:30 AM, Monday to Friday | Morning summary emails |
| `0 0 1 * *` | Midnight on the 1st of every month | Monthly billing run |
| `0 */6 * * *` | Every 6 hours, on the hour | Cleaning up expired sessions |

Every job also has a **time zone**, set with `--time-zone` using names from the tz database, such as `Asia/Kolkata` or `America/New_York`. If you leave it out, the job runs in UTC. That default is exactly what bit Ved on the old VM, so always set it explicitly. Named time zones also handle daylight saving for teams with users in Europe or the US.

> **Note**
> 
> The smallest interval is one minute. If you need something every 10 seconds, Cloud Scheduler is the wrong tool; use a long running worker or a Pub/Sub driven design instead.

---

## 3. The Three Target Types

A job sends its trigger to one of three kinds of target.

- **HTTP:** Cloud Scheduler sends a request (GET, POST, PUT, PATCH, DELETE, HEAD or OPTIONS) to any URL, with optional headers and a body. Most modern jobs use this, usually pointed at Cloud Run.
- **Pub/Sub:** Cloud Scheduler publishes a message to a topic. Any number of subscribers can react. This is ideal when several systems care about the same tick, or when you want Pub/Sub to buffer work.
- **App Engine HTTP:** Cloud Scheduler calls a relative URL on an App Engine service in the same project. Mostly seen in older projects.

![A Cloud Scheduler job set to 0 2 * * * in Asia/Kolkata, shown in black at the top, fans out to three possible targets. An HTTP target sends a request with an OIDC token to a Cloud Run service, which checks the run.invoker role. A Pub/Sub target publishes one message, which reaches one or many subscribers. A Google API target, highlighted in yellow, calls with an OAuth token to the Cloud Run jobs run method, which starts a Cloud Run job, also highlighted.](../images/gcp-cloud-scheduler/1796027052200-909663435.png)

*One job, one target. The target type decides how the work actually starts.*

A job counts as successful when an HTTP target returns a 2xx status code within the **attempt deadline**, or when the Pub/Sub message is published. For HTTP targets the attempt deadline can be between 15 seconds and 30 minutes, and the default is 3 minutes. Pub/Sub targets ignore it.

---

## 4. Authentication: OIDC or OAuth

Production endpoints should never be public just so a scheduler can reach them. Cloud Scheduler can attach a token from a service account to every request, and the right kind of token depends on the target.

| Target URL | Token to use | gcloud flag | Example |
|---|---|---|---|
| Your own service on Cloud Run or Cloud Run functions | OIDC identity token | `--oidc-service-account-email` | `https://invoices-abc123-el.a.run.app/generate` |
| A Google API on `*.googleapis.com` | OAuth access token | `--oauth-service-account-email` | `https://run.googleapis.com/v2/.../jobs/gst-invoices:run` |
| A third party endpoint | Your own header, such as a shared secret | `--headers` | A partner webhook URL |

Two permissions must be in place. The engineer or pipeline that creates the job needs `iam.serviceAccounts.actAs` on the service account, which the Service Account User role gives. The service account itself needs permission on the target, for example `roles/run.invoker` on the Cloud Run service or job. Cloud Scheduler then uses its own service agent to mint tokens for that account; new projects get the required grant automatically.

---

## 5. Creating Ved's Jobs with gcloud

Ved moved the invoice script into a Cloud Run job called `gst-invoices`. A Cloud Run job runs a container to completion and then stops, which fits batch work perfectly. Here is the setup script.

```bash
#!/usr/bin/env bash
set -euo pipefail

PROJECT_ID="billing-prod"
REGION="asia-south1"
SA="scheduler-invoker@${PROJECT_ID}.iam.gserviceaccount.com"

gcloud iam service-accounts create scheduler-invoker \
  --display-name="Cloud Scheduler invoker"

gcloud run jobs add-iam-policy-binding gst-invoices \
  --region="${REGION}" \
  --member="serviceAccount:${SA}" \
  --role="roles/run.invoker"

gcloud scheduler jobs create http nightly-gst-invoices \
  --location="${REGION}" \
  --schedule="0 2 * * *" \
  --time-zone="Asia/Kolkata" \
  --uri="https://run.googleapis.com/v2/projects/${PROJECT_ID}/locations/${REGION}/jobs/gst-invoices:run" \
  --http-method=POST \
  --oauth-service-account-email="${SA}" \
  --max-retry-attempts=3 \
  --min-backoff=60s
```

*The target is a Google API, so the job uses an OAuth token. The Cloud Run job itself can run for much longer than the attempt deadline, because the run call returns as soon as the execution starts.*

The distributor emails were already triggered by a small Pub/Sub consumer, so that job publishes a message instead.

```bash
gcloud scheduler jobs create pubsub morning-summaries \
  --location=asia-south1 \
  --schedule="0 6 * * *" \
  --time-zone="Asia/Kolkata" \
  --topic=summary-requests \
  --message-body='{"task":"daily-summary"}'
```

#### Checking what exists

```bash
gcloud scheduler jobs list --location=asia-south1
```

On Ved's project the output looks like this; your jobs will differ.

```plaintext
ID                    LOCATION     SCHEDULE (TZ)               TARGET_TYPE  STATE
nightly-gst-invoices  asia-south1  0 2 * * * (Asia/Kolkata)     HTTP         ENABLED
morning-summaries     asia-south1  0 6 * * * (Asia/Kolkata)     Pub/Sub      ENABLED
```

```bash
gcloud scheduler jobs describe nightly-gst-invoices --location=asia-south1
```

```plaintext
httpTarget:
  headers:
    User-Agent: Google-Cloud-Scheduler
  httpMethod: POST
  oauthToken:
    scope: https://www.googleapis.com/auth/cloud-platform
    serviceAccountEmail: scheduler-invoker@billing-prod.iam.gserviceaccount.com
  uri: https://run.googleapis.com/v2/projects/billing-prod/locations/asia-south1/jobs/gst-invoices:run
lastAttemptTime: '2026-11-29T20:30:03.418Z'
name: projects/billing-prod/locations/asia-south1/jobs/nightly-gst-invoices
retryConfig:
  maxBackoffDuration: 3600s
  maxDoublings: 5
  maxRetryDuration: 0s
  minBackoffDuration: 60s
  retryCount: 3
schedule: 0 2 * * *
scheduleTime: '2026-11-30T20:30:00Z'
state: ENABLED
status: {}
timeZone: Asia/Kolkata
userUpdateTime: '2026-11-27T10:12:41Z'
```

Notice that `lastAttemptTime` and `scheduleTime` are stored in UTC. 20:30 UTC is 2:00 AM IST the next day, so the schedule is right. An empty `status: {}` means the last attempt succeeded; a failure shows an error code there.

#### Day to day commands

```bash
gcloud scheduler jobs run nightly-gst-invoices --location=asia-south1
gcloud scheduler jobs pause nightly-gst-invoices --location=asia-south1
gcloud scheduler jobs resume nightly-gst-invoices --location=asia-south1
```

*`run` forces an immediate run for testing; `pause` and `resume` stop and restart the schedule without deleting the job.*

---

## 6. Retries, Deadlines and Idempotency

By default a failed attempt is **not retried**, because `retryCount` starts at 0. You can allow up to 5 retries with `--max-retry-attempts`, and shape the waiting time with `--min-backoff`, `--max-backoff` and `--max-doublings`. The wait doubles after each failure until it reaches the maximum.

![Retry flow from top to bottom. The schedule time is reached at 2:00 AM IST. Cloud Scheduler sends the request with a token from the service account, highlighted in yellow. The target answers, and Cloud Scheduler checks whether that happened within the attempt deadline. On a 2xx reply the attempt is a success, shown in black. On an error or timeout, Cloud Scheduler waits for the backoff, highlighted in yellow, and the gap doubles each time. If retries are left, the flow loops back to sending the request. If the retries are used up, the run is marked failed, logged and an alert fires, shown in grey.](../images/gcp-cloud-scheduler/1796027052877-544550110.png)

*Each scheduled run is one attempt plus up to five retries, with growing gaps between them.*

Cloud Scheduler aims for **at least once** delivery. In rare cases the same run can be delivered twice, and a retry after a timeout can arrive while the first request is still working. So every target must be **idempotent**: running it twice for the same date must not create duplicate invoices. Ved's job writes invoices with a unique key of distributor ID plus date, so a second run simply finds them already there.

> 💡 **Deadline versus real work**
> 
> If a Cloud Run service takes 9 minutes to finish but the attempt deadline is 3 minutes, Cloud Scheduler marks the attempt failed and retries, while the first run keeps going. Either keep the HTTP handler quick and hand the heavy work to a Cloud Run job or a queue, or raise the deadline above the real run time.

---

## 7. The Same Job in Terraform

Clicking jobs together in the console is how crontabs get lost again. Ved put the jobs in Terraform alongside the rest of the infrastructure.

```hcl
variable "project_id" {
  type = string
}

resource "google_service_account" "scheduler" {
  project      = var.project_id
  account_id   = "scheduler-invoker"
  display_name = "Cloud Scheduler invoker"
}

resource "google_cloud_scheduler_job" "gst_invoices" {
  project   = var.project_id
  region    = "asia-south1"
  name      = "nightly-gst-invoices"
  schedule  = "0 2 * * *"
  time_zone = "Asia/Kolkata"

  retry_config {
    retry_count          = 3
    min_backoff_duration = "60s"
  }

  http_target {
    http_method = "POST"
    uri         = "https://run.googleapis.com/v2/projects/${var.project_id}/locations/asia-south1/jobs/gst-invoices:run"

    oauth_token {
      service_account_email = google_service_account.scheduler.email
    }
  }
}
```

*The `http_target` block holds the method, URL and token type. For a Cloud Run service you would use an `oidc_token` block instead.*

Logs land in Cloud Logging under the resource type `cloud_scheduler_job`, with an *AttemptStarted* and an *AttemptFinished* entry for every attempt. Ved created a log based alert on failed attempts so a missed invoice run pages someone at 2:05 AM, not at 11 AM when distributors start calling.

```bash
gcloud logging read 'resource.type="cloud_scheduler_job" AND resource.labels.job_id="nightly-gst-invoices"' \
  --limit=10 --freshness=2d
```

---

## 8. Mistakes and Myths

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving out the time zone | The job runs in UTC, 5.5 hours off IST | Always pass `--time-zone=Asia/Kolkata` |
| Using OIDC for a googleapis.com URL | Google APIs reject the token with 401 | Use an OAuth token for Google APIs |
| Keeping the default retry count | One network blip skips the whole night | Set 2 to 5 retries with backoff |
| Doing slow work inside a short deadline | Scheduler retries while the first run continues | Hand off to a Cloud Run job or raise the deadline |
| Non idempotent targets | Duplicate invoices, emails or charges | Use unique keys so reruns are safe |
| Making the endpoint public to skip auth | Anyone can trigger your batch job | Keep it private and grant `roles/run.invoker` |

#### Common myths

**✅ Pros**

- Reality: Cloud Scheduler only triggers; your code runs on Cloud Run, functions or another target.
- Reality: the default time zone is UTC, so you must set one for IST schedules.
- Reality: delivery is at least once, so targets must handle a repeat safely.
- Reality: a job costs the same whether it runs once a month or every minute.

**❌ Cons**

- Myth: Cloud Scheduler runs your script on Google's servers.
- Myth: jobs automatically follow the time zone of the region you pick.
- Myth: each scheduled run is guaranteed to happen exactly once.
- Myth: frequent schedules make Cloud Scheduler expensive.

---

## 9. Ved's Nights, Fixed Properly

Here is the order Ved followed to retire `cron-box` without missing another invoice.

1. **List every crontab:** run `crontab -l` for each user and check `/etc/cron.d` so nothing hidden is left behind.
2. **Containerise the scripts:** package the invoice script as the Cloud Run job `gst-invoices`.
3. **Make reruns safe:** add a unique key on distributor ID plus date so a duplicate run creates nothing new.
4. **Create the jobs in Terraform:** set `Asia/Kolkata`, 3 retries and a service account with only `roles/run.invoker`.
5. **Test on demand:** trigger each job with `gcloud scheduler jobs run` and watch the Cloud Run execution finish.
6. **Alert on failure:** add a log based alert on failed attempts, then delete the VM.

The invoices now land at 2 AM IST every night. The ₹2,600 a month VM is gone, both jobs sit inside the free tier, and in the first month a retry quietly recovered two runs where the database restarted during maintenance. Nobody had to call anyone.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Cloud Scheduler? | Managed cron that triggers HTTP, Pub/Sub or App Engine targets; it does not run code itself |
| How do you call a private Cloud Run service? | OIDC token from a service account that has `roles/run.invoker` |
| OIDC or OAuth, when? | OIDC for your own services, OAuth for Google APIs on googleapis.com |
| What if a run fails? | Retry config with backoff, default 0 retries, plus logs and an alert |
| Can a job run twice? | Yes, delivery is at least once, so targets must be idempotent |

#### A weak answer and a strong one

> Cloud Scheduler is like cron in GCP. You give it a time and it runs your job.

> Cloud Scheduler is managed cron. It does not run code; it triggers an HTTP endpoint, a Pub/Sub topic or App Engine on a unix cron schedule in a time zone I set, because the default is UTC. For a private Cloud Run service I attach an OIDC token from a service account with run.invoker, and for Google APIs I use OAuth. Retries default to zero, so I set them, and since delivery is at least once I keep targets idempotent. I moved our nightly GST invoices off a crontab VM this way.

The strong answer explains what triggers what, covers security, handles failure and ends with real work the candidate did.

---

## 11. Try This Today

This stays inside the free tier and takes about 15 minutes in Cloud Shell.

- **Create a topic and subscription:** `gcloud pubsub topics create tick` and `gcloud pubsub subscriptions create tick-sub --topic=tick`.
- **Create a job:** `gcloud scheduler jobs create pubsub tick-job --location=asia-south1 --schedule="* * * * *" --time-zone=Asia/Kolkata --topic=tick --message-body=hello`.
- **Watch it fire:** wait three minutes, then run `gcloud pubsub subscriptions pull tick-sub --auto-ack --limit=5` and count the messages.
- **Clean up:** delete the job, subscription and topic so nothing is left running.

---

## 12. Key Takeaways

- Cloud Scheduler is managed cron: it triggers HTTP, Pub/Sub or App Engine targets on a unix cron schedule.
- Always set the time zone; the default is UTC.
- Use OIDC tokens for your own Cloud Run services and OAuth tokens for Google APIs.
- Retries default to zero; set them, and keep every target idempotent because delivery is at least once.
- Keep jobs in Terraform and alert on failed attempts so scheduled work can never silently disappear.
- Next up is **Eventarc**, which triggers your services from events, such as a file upload or an audit log entry, instead of from the clock.
