# Cloud Logging

*Google Cloud › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-logging

Yuvan was the DevOps engineer at a bus and train booking startup in Chennai. The booking API ran on Cloud Run and a few workers ran on GKE. One Monday the finance team forwarded the Google Cloud invoice with one line circled: Cloud Logging had gone from about ₹6,000 a month to about ₹1.3 lakh. Nobody had changed the logging setup on purpose.

The same week, a customer was charged twice for a ₹8,450 Chennai to Bengaluru ticket. Support asked Yuvan to find what happened to booking `BK2026113041`. The logs were plain text lines, so the search for that ID returned thousands of unrelated matches and took most of an afternoon. Yuvan was paying more for logs than ever and getting less out of them. This lesson follows how Yuvan fixed both problems.

![Map of this topic. A black header node reads Cloud Logging and points to six parts in a dashed box, laid out in two rows. Top row: where logs come from, platform, audit and apps, in yellow; the Log Router, sinks and filters, in yellow; and buckets and retention, what is kept and for how long. Bottom row: searching logs with the query language; structured logs, JSON to stdout; and interview questions, what they ask, in grey.](../images/gcp-cloud-logging/1796027203341-994999116.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Logging Is

> 💡 **In one line**
> 
> Cloud Logging is the Google Cloud service that receives log entries from your services, apps and the platform itself, routes them through sinks into storage buckets or other destinations, and lets you search them in one place.

Like Cloud Monitoring, it is part of Google Cloud Observability and it is on by default. A Cloud Run service sends its request logs and whatever your container prints to stdout and stderr without any setup. Every log line becomes a **LogEntry** with a timestamp, a severity, a resource such as `cloud_run_revision`, a log name and a payload.

The payload is either `textPayload` for a plain string or `jsonPayload` for structured fields. That difference decided how long Yuvan's search took, and it comes back in section 5.

---

## 2. Where Logs Come From

| Source | Examples | Setup needed |
|---|---|---|
| Platform logs | Cloud Run request logs, GKE container stdout, load balancer logs | None for Cloud Run and GKE; load balancer logging is a setting |
| Admin Activity and System Event audit logs | Who created a VM, who changed IAM, automatic VM migrations | Always on and cannot be turned off |
| Data Access audit logs | Who read a Cloud Storage object or a secret | Off by default for most services, BigQuery is the main exception |
| Policy Denied audit logs | Requests blocked by VPC Service Controls | On by default, can be excluded |
| VM logs | syslog, nginx, your app's files | Install the Ops Agent |
| Your code | Structured JSON lines, client libraries | Print JSON or use a library |

> **Note**
> 
> Audit logs answer "who did what, where and when" in your project. Admin Activity logs are the first place to look when a firewall rule or IAM role changes and nobody admits to it.

---

## 3. The Log Router, Sinks and Buckets

Every log entry passes through the **Log Router**. The router checks the entry against every **sink** in the project. A sink is a filter plus a destination. Each project starts with two sinks and two log buckets.

![How the Log Router works, from top to bottom. Log sources such as Cloud Run, GKE, VMs and audit logs flow into the Log Router, in yellow, which checks every sink filter. Three sinks sit below it: the _Required sink for admin and system audit logs; the _Default sink, in yellow, where exclusions drop noise; and your own sink with a filter you choose. The _Required sink writes to the _Required bucket, kept 400 days and free, in grey. The _Default sink writes to the _Default bucket, kept 30 days by default. Your own sink writes to an export target such as Cloud Storage, BigQuery or Pub/Sub, in black.](../images/gcp-cloud-logging/1796027204266-421445532.png)

*One entry can match several sinks. Each matching sink gets its own copy.*

- **_Required:** receives Admin Activity, System Event and Access Transparency logs. Kept for 400 days, no charge, and you cannot change or delete it.
- **_Default:** receives everything else. Kept for 30 days by default; you can set anything from 1 to 3,650 days. This is where ingestion charges come from.
- **Exclusion filters:** rules on a sink that drop matching entries before they are stored. Excluded entries are not stored and not charged in that bucket.
- **User defined sinks:** send copies to Cloud Storage, BigQuery, Pub/Sub, another log bucket or another project. Aggregated sinks at folder or organisation level collect logs from many projects.

Cloud Logging pricing is based on the volume stored in log buckets: each project gets the first 50 GiB a month free, then you pay per GiB, and retention beyond 30 days has a small extra storage charge. Check the current pricing page before you estimate a bill.

---

## 4. Searching Logs

Logs Explorer in the console and `gcloud logging read` on the command line use the same **Logging query language**. A few patterns cover most daily searches.

```plaintext
resource.type="cloud_run_revision"
resource.labels.service_name="booking-api"
severity>=ERROR
jsonPayload.booking_id="BK2026113041"
httpRequest.status>=500
textPayload:"timeout"
timestamp>="2026-11-30T09:00:00+05:30"
```

*Lines on separate lines are joined with AND. = is exact, : means contains, >= works on severity, numbers and timestamps, and =~ takes a regular expression.*

```bash
gcloud logging read 'resource.type="cloud_run_revision" AND resource.labels.service_name="booking-api" AND severity>=ERROR' \
  --freshness=1h \
  --limit=3 \
  --format="table(timestamp,severity,jsonPayload.message)"
```

*--freshness looks back one hour, --limit caps the results, and --format prints only the columns you care about.*

On Yuvan's project the output looks like this; your entries will differ.

```plaintext
TIMESTAMP                    SEVERITY  MESSAGE
2026-11-30T04:12:09.481233Z  ERROR     payment gateway timeout
2026-11-30T04:11:52.903114Z  ERROR     payment gateway timeout
2026-11-30T03:58:40.117902Z  ERROR     seat lock expired before payment
```

Timestamps come back in UTC, so 04:12 is 9:42 AM in India. Forgetting that has sent many engineers to the wrong part of an incident.

---

## 5. Structured Logging

If your app prints one JSON object per line to stdout, Cloud Run and GKE parse it into `jsonPayload`. Special fields are picked up too: `severity` sets the entry's severity and `message` becomes the main text shown in Logs Explorer.

```python
import json
import sys


def log(severity, message, **fields):
    entry = {"severity": severity, "message": message, **fields}
    print(json.dumps(entry), file=sys.stdout, flush=True)


log("INFO", "booking created", booking_id="BK2026113041", amount_inr=8450)
log("ERROR", "payment gateway timeout", booking_id="BK2026113041", gateway="upi-psp", latency_ms=30000)
```

*applog.py. No library needed; the platform does the parsing.*

```plaintext
{"severity": "INFO", "message": "booking created", "booking_id": "BK2026113041", "amount_inr": 8450}
{"severity": "ERROR", "message": "payment gateway timeout", "booking_id": "BK2026113041", "gateway": "upi-psp", "latency_ms": 30000}
```

*What the container prints. Cloud Logging stores each line as an entry with jsonPayload.booking_id and the right severity.*

Now `jsonPayload.booking_id="BK2026113041"` returns exactly the entries for one booking. To test from your laptop, write an entry by hand.

```bash
gcloud logging write booking-test '{"message":"hello from cli","booking_id":"BK1"}' \
  --payload-type=json \
  --severity=WARNING
```

> 💡 **Log for the person searching at 2 AM**
> 
> Every line should answer: what happened, to which thing, and how bad. A severity, a short message and two or three IDs such as booking_id and user_id turn a 3 hour search into a 30 second filter. Never log card numbers, Aadhaar numbers, passwords or OTPs.

![Life of one log line in two rows. Top row: the app prints a JSON line to stdout, the platform such as Cloud Run or GKE captures it, and a LogEntry is built with severity and jsonPayload, in yellow. Bottom row: the Log Router matches sink filters, in yellow, exclusions drop health checks, and the entry is stored and searchable in Logs Explorer and SQL, in black.](../images/gcp-cloud-logging/1796027204980-364681217.png)

*Structure is added once when the line is printed and pays off at every search.*

---

## 6. Sinks for Archives and Analysis

Yuvan's company also had to keep a year of audit logs for a compliance review. The _Required bucket keeps Admin Activity for 400 days, but Data Access logs land in _Default. A sink to Cloud Storage keeps a cheap long term copy of all audit logs.

```bash
gcloud logging sinks create audit-archive \
  storage.googleapis.com/bookings-audit-archive-2026 \
  --log-filter='logName:"cloudaudit.googleapis.com"'

gcloud logging sinks describe audit-archive --format='value(writerIdentity)'
```

```plaintext
Created [https://logging.googleapis.com/v2/projects/bookings-prod/sinks/audit-archive].
Please remember to grant `serviceAccount:service-482915736104@gcp-sa-logging.iam.gserviceaccount.com` the Storage Object Creator role on the bucket.

serviceAccount:service-482915736104@gcp-sa-logging.iam.gserviceaccount.com
```

*The sink writes as its own service account, called the writer identity.*

```bash
gcloud storage buckets add-iam-policy-binding gs://bookings-audit-archive-2026 \
  --member=serviceAccount:service-482915736104@gcp-sa-logging.iam.gserviceaccount.com \
  --role=roles/storage.objectCreator
```

*Without this grant the sink exists but nothing arrives in the bucket.*

For analysis, upgrade a log bucket to use **Log Analytics** with `gcloud logging buckets update _Default --location=global --enable-analytics`. You can then run SQL over your logs, for example counting errors per gateway over the last hour, without exporting anything to BigQuery first.

---

## 7. Yuvan's Bill, Fixed Properly

Log Analytics showed where the volume came from: a debug flag left on after a release, and the load balancer's health checks hitting `/healthz` every few seconds on every instance.

```bash
gcloud logging sinks update _Default \
  --add-exclusion='name=drop-health-checks,filter=httpRequest.requestUrl:"/healthz"'

gcloud logging sinks update _Default \
  --add-exclusion='name=drop-debug,filter=severity<=DEBUG'

gcloud logging buckets update _Default --location=global --retention-days=90
```

*Two exclusions on the _Default sink, then 90 day retention so support can look back a full quarter.*

1. **Measure:** found the biggest log names and services by volume.
2. **Turn off the source:** switched the debug flag off in the release config.
3. **Exclude noise:** health check and DEBUG entries no longer stored in _Default.
4. **Structure the logs:** the booking API now prints JSON with booking_id, user_id and severity.
5. **Archive audits:** the audit-archive sink sends audit logs to a Cloud Storage bucket with a lifecycle rule.

The next month's logging line came to about ₹9,000, down from ₹1.3 lakh. When another double charge complaint came in, Yuvan filtered on the booking ID and found the retry that caused it in under a minute.

---

## 8. Common Myths

**✅ Pros**

- Reality: you pay mainly for what is stored in buckets, so exclusions cut real cost.
- Reality: Admin Activity logs are always on and kept 400 days at no charge.
- Reality: plain JSON on stdout is enough for Cloud Run and GKE to parse fields.
- Reality: a sink only works after its writer identity gets access to the destination.

**❌ Cons**

- Myth: logs are free, so log everything at DEBUG forever.
- Myth: you must switch on audit logging to see who changed IAM.
- Myth: structured logging needs a special Google library.
- Myth: creating a sink is all you need to start exporting.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Plain text log lines | Searching for one ID returns noise | Print JSON with severity and IDs |
| DEBUG left on in production | Ingestion bill jumps many times over | Exclude DEBUG or control it with a flag |
| Forgetting the writer identity grant | Sink exists but the bucket stays empty | Grant the role shown at sink creation |
| Reading timestamps as IST | You investigate the wrong 5.5 hours | Remember output is UTC unless converted |
| Logging secrets or OTPs | Sensitive data spreads to every reader | Mask or never log them |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the Log Router? | Checks every entry against sinks; each sink is a filter plus destination |
| _Required vs _Default bucket? | 400 days fixed and free for admin audit logs; 30 days default, configurable, charged |
| How do you cut logging cost? | Fix noisy sources, exclusion filters, sensible retention |
| How do you export logs for a year? | Sink to Cloud Storage, grant the writer identity, lifecycle rules |
| Why structured logging? | jsonPayload fields, exact filters, severity, log based metrics |

#### A weak answer and a strong one

> Cloud Logging collects logs and you can search them in the console.

> Every entry goes through the Log Router, which sends copies to each matching sink. Admin Activity logs land in _Required for 400 days at no cost; everything else goes to _Default, which is charged, so I add exclusions for health checks and debug noise. Apps print JSON with severity and request IDs. When our bill jumped twentyfold, exclusions and a debug fix brought it back down within a month.

The strong answer explains the routing model, knows where cost comes from and proves it with a result.

---

## 11. Try This Today

Everything here stays inside the free 50 GiB a month.

- **Write:** run the `gcloud logging write` command above and find the entry in Logs Explorer.
- **Search:** filter with `jsonPayload.booking_id="BK1"` and then with `severity>=WARNING`.
- **Deploy:** put applog.py in a small Cloud Run job or service and check that severity shows correctly.
- **Route:** create a sink to a new Cloud Storage bucket, grant the writer identity, and check that files arrive within an hour.
- **Clean up:** delete the sink and the bucket.

---

## 12. Key Takeaways

- Every log entry passes through the Log Router, which copies it to each sink whose filter matches.
- _Required keeps admin audit logs for 400 days for free; _Default is configurable and is where cost comes from.
- Exclusion filters and sensible retention are the main levers on the logging bill.
- JSON lines on stdout become jsonPayload fields that you can filter exactly.
- Sinks export to Cloud Storage, BigQuery or Pub/Sub once the writer identity has access.
- Next up is **Log-Based Metrics**, which turns matching log entries into metrics you can chart and alert on.
