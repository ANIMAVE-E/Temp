# Error Reporting

*Google Cloud › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-error-reporting

Zara was the only SRE at a bus ticket booking startup in Pune. The booking API ran on Cloud Run, and on a normal evening it wrote about 4,000 error log lines an hour. Most were harmless: users with expired sessions, bots hitting old URLs, a partner API that timed out and retried fine. The team had a log based alert on error count, and it fired so often that everyone had muted the Slack channel.

One Friday a release changed how UPI payment callbacks were parsed. A single new bug, a `KeyError` on a missing field, started failing about 1 in 12 bookings. It added only around 300 lines an hour to the existing 4,000, so nothing looked unusual. It took 3 hours and 1,100 angry customers before support escalated it, and the company refunded about ₹6 lakh in failed bookings. Zara did not need more alerts. Zara needed something that could say "this error is new, and here it is" within minutes. That is exactly the job of Error Reporting.

![Map of this topic. At the top is Error Reporting. Below it are six parts: what it is, errors grouped. Error sources, logs and the API. Sending errors, one full stack trace. Group status, open to resolved. Notifications, only for new errors. And interview questions, what they really ask.](../images/gcp-error-reporting/1796027068017-156193065.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Error Reporting Actually Is

> 💡 **In one line**
> 
> Error Reporting is a Google Cloud service that reads exceptions from your running services, groups identical ones by their stack trace into error groups, counts how often each happens and notifies you when a new kind of error appears or a resolved one returns.

Cloud Logging shows you every line. Error Reporting shows you every **distinct problem**. Four thousand lines from seven bugs become seven rows, each with a count, the first and last time it was seen, the service and version, and a sample stack trace.

It works for Go, Java, Node.js, PHP, Python, Ruby and .NET stack traces. On Cloud Run, Cloud Run functions, App Engine and GKE, it picks up errors from your logs with no extra code, as long as the stack trace is written in a format it can read. There is no separate charge for Error Reporting; you pay for the Cloud Logging ingestion you already have.

---

## 2. Where Errors Come From

Error Reporting has two input paths. Most teams use the first one and never touch the second.

| Input path | How it works | Best for |
|---|---|---|
| Cloud Logging | Error Reporting scans log entries for stack traces or a ReportedErrorEvent payload | Cloud Run, GKE, App Engine, Compute Engine with the Ops Agent |
| Error Reporting API | Your code calls clouderrorreporting.googleapis.com directly | Handled exceptions you still want tracked, or apps outside Google Cloud |
| Client libraries | Wrappers that use either path, such as google-cloud-error-reporting for Python | Reporting caught exceptions with one line of code |

![How an exception becomes a notification, in two rows. First row: the app throws an exception and writes the stack trace to stdout. Cloud Logging stores the log entry. Error Reporting finds the stack trace. Second row: it groups by stack, so the same bug becomes one group. A new group is seen for the first time ever. A notification goes out by email, Slack or PagerDuty.](../images/gcp-error-reporting/1796027069249-274597407.png)

*Error Reporting sits on top of Cloud Logging and turns many lines into a few groups.*

Grouping is the key idea. Two exceptions with the same type and the same frames in the stack land in one **error group**, even if they came from different instances or different users. A bug that fires 300 times an hour is still one row.

---

## 3. Sending Errors So They Are Detected

The most common reason Error Reporting shows nothing is that the stack trace is split across many log lines. If each line of a Python traceback becomes its own log entry, no single entry contains a full stack trace.

#### Write one JSON line per error

On Cloud Run and GKE, anything written to stdout as a single JSON object becomes a structured log entry. Put the whole traceback in `message`, set `severity`, and add `serviceContext` so the error is tagged with the service and version.

```python
import json
import os
import sys
import traceback

SERVICE = {"service": "booking-api", "version": os.environ.get("APP_VERSION", "dev")}


def log_exception(exc):
    entry = {
        "severity": "ERROR",
        "message": "".join(traceback.format_exception(exc)),
        "serviceContext": SERVICE,
    }
    print(json.dumps(entry), file=sys.stdout, flush=True)


def parse_upi_callback(payload):
    try:
        return payload["txnRef"], payload["status"]
    except KeyError as exc:
        log_exception(exc)
        raise
```

*One exception, one log line. The JSON keeps the multi line traceback inside a single entry.*

In Logs Explorer the entry looks like this. The JSON is trimmed for space; your trace IDs and timestamps will differ.

```json
{
  "severity": "ERROR",
  "jsonPayload": {
    "message": "Traceback (most recent call last):\n  File \"/app/upi.py\", line 19, in parse_upi_callback\n    return payload[\"txnRef\"], payload[\"status\"]\nKeyError: 'txnRef'\n",
    "serviceContext": {"service": "booking-api", "version": "3.8.0"}
  },
  "resource": {"type": "cloud_run_revision"}
}
```

#### Report a caught exception with the client library

```bash
pip install google-cloud-error-reporting
```

```python
from google.cloud import error_reporting

client = error_reporting.Client(service="booking-api", version="3.8.0")


def refund(booking_id, gateway):
    try:
        gateway.refund(booking_id)
    except TimeoutError:
        client.report_exception()
        return False
    return True
```

*`report_exception()` sends the current exception and stack trace through the API. The service account needs `roles/errorreporting.writer`.*

#### Send a test error from the terminal

```bash
gcloud beta error-reporting events report \
  --service=booking-api \
  --service-version=3.8.0 \
  --message-file=sample-trace.txt
```

*Handy for checking notifications. The file should contain a full stack trace so the event can be grouped.*

> **Note**
> 
> Errors logged with a message but no stack trace are ignored unless you use the ReportedErrorEvent format with a reportLocation. A plain "payment failed" line at severity ERROR is not an exception to Error Reporting.

---

## 4. Reading the Error Reporting Page

Open **Error Reporting** in the console. Each row is an error group, and the columns tell you what to fix first.

- **Occurrences:** how many times the error happened in the chosen time range, with a small chart.
- **Users:** how many distinct users saw it, when the user is set in the error context.
- **Seen in:** the service and version, taken from `serviceContext` or the Cloud Run service and revision.
- **First seen and last seen:** a group first seen 10 minutes ago, right after a deploy, is your prime suspect.
- **Logs link:** opens Logs Explorer filtered to that error, so you see the request around it.

Filters at the top let you choose a service, a version and a time range. After every release, Zara now filters to the new version and sorts by first seen.

---

## 5. Error Group Status

Each group has a resolution status. This is what turns Error Reporting from a dashboard into a workflow.

![Life of an error group, in two rows. First row: Open, a new group where an alert is sent. Acknowledged, someone is on it. Resolved, the fix is deployed. Second row: the same error happens again with a matching stack trace. The group is reopened, back to Open, and an alert is sent again.](../images/gcp-error-reporting/1796027070044-207228580.png)

*Resolved is not forever. If the same stack trace returns, the group reopens and notifies again.*

| Status | Meaning | Notifications |
|---|---|---|
| Open | New or unhandled | Sent when the group first appears |
| Acknowledged | Someone has seen it and is working on it | No new alert for the same group |
| Resolved | A fix has shipped | Sent again if the error comes back |
| Muted | Known noise you have decided to ignore | Never sent for that group |

You can also link a group to an issue in your tracker, so the row carries the Jira or GitHub issue URL.

---

## 6. Notifications That Mean Something

Error Reporting notifications use Cloud Monitoring **notification channels**: email, Slack, PagerDuty, webhooks, SMS and the Cloud console mobile app. You set them from the Error Reporting page with *Configure notifications*.

The difference from a log count alert is what triggers it. A notification goes out when a **new error group** is created or a **resolved group recurs**. Old noise does not page anyone, however loud it is.

> 💡 **What changed**
> 
> Zara kept the same logs and the same Slack channel. What changed was the question the alert asked. Not "are there many errors?" but "is there an error we have never seen?"

---

## 7. Zara's Setup, Step by Step

1. **Fix the log format:** switch the booking API to one JSON line per exception with `serviceContext`.
2. **Sort the backlog:** 4,000 lines an hour became 7 groups. Two were muted as known bot noise.
3. **Fix the rest:** three groups got tickets and fixes, and were marked Resolved.
4. **Turn on notifications:** a Slack channel and PagerDuty for new groups in `booking-api`.
5. **Drop the count alert:** keep only an error rate alert in Cloud Monitoring for real outages.
6. **Check after deploys:** filter by the new version for 15 minutes after each release.

Two weeks later a release broke seat selection for one bus operator. A new group, `AttributeError` in `seat_map.py`, appeared four minutes after rollout and paged the on call engineer. They rolled back in nine minutes, with 40 failed bookings instead of thousands.

---

## 8. Common Myths

**✅ Pros**

- Reality: it groups errors, so 4,000 lines can become 7 problems you can act on.
- Reality: on Cloud Run, GKE and App Engine it works from logs with no extra code.
- Reality: it alerts on new or returning errors, which is far less noisy than counts.
- Reality: it needs a stack trace in one log entry; a plain message is not enough.

**❌ Cons**

- Myth: Error Reporting is just another view of the same log lines.
- Myth: you must add an SDK to every service before it works.
- Myth: more error alerts always mean better coverage.
- Myth: any log line at severity ERROR shows up as an error group.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Logging tracebacks line by line | No entry holds a full stack, so nothing is grouped | Write one JSON line with the whole traceback |
| No serviceContext version | You cannot tell which release introduced the error | Set service and version from the image tag |
| Muting groups to clear the list | A real bug hides with the noise | Mute only known noise and write down why |
| Marking groups resolved before deploying | It reopens and alerts while the fix is still in review | Resolve after the fix is live |
| Missing roles/errorreporting.writer | API reports fail with permission denied | Grant it to the service account that calls the API |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does Error Reporting do? | Groups exceptions by stack trace, counts them, shows service and version, notifies on new groups |
| How does it get errors? | From Cloud Logging entries with stack traces, or through the Error Reporting API |
| Why might errors not show up? | Multi line traces split across entries, or no stack trace at all |
| Error Reporting vs log count alert? | New or recurring groups versus total volume, so far less alert noise |
| What happens when a resolved error returns? | The group reopens and notifications fire again |

#### A weak answer and a strong one

> Error Reporting shows all the errors from the logs so we can check them.

> Error Reporting reads stack traces from Cloud Logging or its API and groups identical ones into error groups, tagged with service and version. It notifies only when a new group appears or a resolved one returns. On a Cloud Run booking API we turned 4,000 error lines an hour into 7 groups, and the next bad release paged us in four minutes instead of three hours.

The strong answer explains grouping, why it beats a count alert, and gives a measured result.

---

## 11. Try This Today

This fits inside the free tier: Error Reporting has no extra charge and a few log lines are well under the free Cloud Logging allotment.

- **Deploy:** a tiny Python or Node.js app to Cloud Run with a `/boom` route that raises an exception.
- **Trigger:** call `/boom` ten times with `curl`.
- **Look:** open Error Reporting and confirm ten occurrences in one group, tagged with your service.
- **Change:** raise a different exception type and see a second group appear.
- **Resolve:** mark the first group Resolved, trigger it again and watch it reopen.

---

## 12. Key Takeaways

- Error Reporting groups exceptions by stack trace, so many lines become a few error groups.
- It reads errors from Cloud Logging with no extra code, or from its API and client libraries.
- Write one log entry per exception with the full traceback and a serviceContext.
- Statuses Open, Acknowledged, Resolved and Muted turn the list into a workflow.
- Alert on new and recurring groups, not on raw error counts.
- Next up is **Cloud Audit Logs**, which records who did what to your Google Cloud resources, and when.
