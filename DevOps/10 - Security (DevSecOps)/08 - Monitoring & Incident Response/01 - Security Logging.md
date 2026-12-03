# Security Logging

*Security (DevSecOps) › Monitoring & Incident Response*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-security-logging

Diya was the only security engineer at a digital lending company in Mumbai. On a Monday morning a partner bank called: about 18,000 borrower records, with names, PAN numbers and loan amounts, were being sold on a Telegram channel. Under CERT-In rules the company had six hours to report the incident. The CTO asked Diya three simple questions. Who took the data? When? From where?

Diya could not answer any of them. The app wrote logs to each pod's local disk and kept them for 7 days, but the export had happened 23 days earlier. Nothing recorded which API key called the export endpoint. Login failures were not logged at all. It took nine days, a partial CDN log and a lot of guessing to find the answer: a former contractor's API key, still active, had pulled the records over three nights at around 2 AM. Nobody had been writing any of it down.

![Map of this topic. A black header node, Security Logging, points to six parts. What it is, evidence and not debug noise. Protecting logs, locked and kept 180 days. What to log, who, what, when and where. Alerts that matter, rules on top of logs. The pipeline, ship, store and search. Interview questions, what they really ask.](../images/security-devsecops-security-logging/1796025068885-902376749.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Security Logging Is

> 💡 **In one line**
> 
> Security logging means recording security relevant events, such as logins, permission changes and data access, in a structured, central and tamper resistant way, so you can detect attacks early and prove later exactly what happened.

Debug logs help developers fix bugs. Security logs answer a different question: *who did what, to which resource, from where, and did it work?* They are evidence. That changes how you write, ship and store them.

- **Complete:** every important security event is recorded, not just errors.
- **Central:** logs leave the machine within seconds, so a deleted pod or a wiped server does not take them along.
- **Tamper resistant:** an attacker with server access cannot quietly edit or delete them.
- **Searchable and kept:** you can query months of data in minutes. In India, the CERT-In directions of 2022 ask organisations to keep ICT system logs for a rolling 180 days within Indian jurisdiction and to report certain incidents within 6 hours.

> If it is not logged, it did not happen. At least, you can never prove that it did.

---

## 2. What to Log, and What Never to Log

Start with events that matter for an investigation. This list follows the spirit of the OWASP Logging Cheat Sheet.

| Log this | Example | Why it matters |
|---|---|---|
| Authentication | Login success, failure, MFA challenge | Brute force and stolen passwords show up here |
| Authorisation failures | 403 on an admin route | Attackers probe for things they cannot reach |
| Privilege and account changes | New admin, role change, user deleted | Attackers give themselves more access |
| Sensitive data access | Export, bulk download, report generation | This is what Diya was missing |
| Keys and secrets | API key created, rotated, used | Ties every call to an owner |
| Security config changes | Firewall rule, logging turned off | Attackers try to blind you first |

Never write these to a log: passwords, OTPs, session tokens, API keys, full card numbers, full PAN or Aadhaar numbers. Mask them, for example `XXXXXX1234`, or log a reference ID instead. A log full of secrets becomes the next breach.

#### A good security event

Write events as JSON with the same field names everywhere, so a machine can search them. Here is a small Python helper that does that.

```python
import json
import logging
import sys
from datetime import datetime, timezone

logger = logging.getLogger("security")
handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(logging.Formatter("%(message)s"))
logger.addHandler(handler)
logger.setLevel(logging.INFO)


def security_event(action, outcome, actor, source_ip, **details):
    event = {
        "timestamp": datetime.now(timezone.utc).isoformat(timespec="milliseconds"),
        "event_type": "security",
        "action": action,
        "outcome": outcome,
        "actor": actor,
        "source_ip": source_ip,
        **details,
    }
    logger.info(json.dumps(event))


security_event(
    "loan.export",
    "success",
    {"type": "api_key", "id": "key_7f3a", "owner": "partner-recon"},
    "203.0.113.45",
    resource="/v1/loans/export",
    records=2300,
    request_id="req_91c2e0",
)
```

*security_log.py: one function, one JSON line per event, written to stdout so the container runtime and the log agent pick it up.*

```plaintext
{"timestamp": "2026-11-30T19:42:07.512+00:00", "event_type": "security", "action": "loan.export", "outcome": "success", "actor": {"type": "api_key", "id": "key_7f3a", "owner": "partner-recon"}, "source_ip": "203.0.113.45", "resource": "/v1/loans/export", "records": 2300, "request_id": "req_91c2e0"}
```

Notice the five things every event carries: **when** (UTC timestamp), **who** (actor and key ID), **where from** (source IP), **what** (action and resource) and the **outcome**. With this one line, Diya's nine day investigation would have taken one query.

---

## 3. Where Security Logs Come From

| Source | Where to find it | What it tells you |
|---|---|---|
| Ubuntu and Debian hosts | /var/log/auth.log, journalctl | SSH logins, sudo use |
| RHEL, Rocky, Amazon Linux | /var/log/secure, journalctl | Same events, different file |
| AWS account | AWS CloudTrail | Every API call: who, when, from which IP |
| AWS network | VPC Flow Logs | Accepted and rejected connections |
| Azure | Activity Log, Microsoft Entra sign-in logs | Resource changes and sign-ins |
| Google Cloud | Cloud Audit Logs | Admin activity and data access |
| Your application | JSON events like the one above | Business actions such as exports |

Host logs are often the first place an attack shows. This counts failed SSH password attempts by source IP. The output is from an internet facing Ubuntu 24.04 server; your IPs and counts will differ.

```bash
sudo grep "Failed password" /var/log/auth.log | awk '{print $(NF-3)}' | sort | uniq -c | sort -rn | head -4
```

*Each failure line ends with: from IP port N ssh2, so the IP is the fourth field from the end.*

```plaintext
   1842 203.0.113.45
    611 198.51.100.23
     37 192.0.2.77
      4 10.0.4.12
```

The top two are bots. Four failures from an internal IP deserve a closer look. A raw line looks like this:

```plaintext
2026-11-28T02:14:07.418233+05:30 ip-10-0-1-25 sshd[48211]: Failed password for invalid user admin from 203.0.113.45 port 51234 ssh2
```

On systemd machines, `sudo journalctl -u ssh --since "1 hour ago"` shows the same events for the SSH service. On RHEL family systems the unit is `sshd`.

---

## 4. The Pipeline: Ship, Store, Search

Logs on the machine that produced them are useless when that machine is gone or compromised. A security logging pipeline moves them out fast.

![The security logging pipeline from top to bottom. Sources, meaning hosts, apps and cloud APIs, feed a Fluent Bit agent that ships within seconds. The agent sends to a central store, OpenSearch or a SIEM, highlighted yellow. The store feeds two things side by side: detection rules with thresholds and patterns, and a grey archive in S3 with Object Lock for 1 year. Detection rules raise an alert, shown in black, that reaches on call in minutes.](../images/security-devsecops-security-logging/1796025069989-123688036.png)

*Ship fast, keep one searchable copy and one locked copy, and put rules on top.*

**Fluent Bit** is a small, fast log agent, common as a DaemonSet in Kubernetes and as a service on VMs. This config tails the SSH log and the app's JSON events and sends both to OpenSearch over TLS.

```yaml
service:
  flush: 5
  log_level: info
  parsers_file: /etc/fluent-bit/parsers.conf

pipeline:
  inputs:
    - name: tail
      path: /var/log/auth.log
      tag: host.auth
      db: /var/lib/fluent-bit/auth.db
    - name: tail
      path: /var/log/app/security.json
      tag: app.security
      parser: json
      db: /var/lib/fluent-bit/app.db

  outputs:
    - name: opensearch
      match: "*"
      host: logs.internal
      port: 9200
      tls: true
      http_user: fluentbit
      http_passwd: ${OPENSEARCH_PASSWORD}
      index: security-logs
      suppress_type_name: true
```

*fluent-bit.yaml: two tail inputs, one OpenSearch output. The db files remember the read position, so a restart does not lose or repeat lines.*

- **tail:** follows a file like `tail -f`, and survives log rotation.
- **parser: json:** turns each app line into fields, so you can search `actor.id` directly.
- **tls: true:** the logs carry security data, so they travel encrypted, as you saw in the last two lessons.
- **${OPENSEARCH_PASSWORD}:** read from the environment, never written into the file.

The central store can be OpenSearch, Grafana Loki, Elastic, or a SIEM such as Splunk, Microsoft Sentinel or Google Security Operations. The choice matters less than having one place where every source lands.

---

## 5. Protecting the Logs Themselves

A careful attacker deletes their tracks. Your logs need protection from the very people who might have server access.

```hcl
resource "aws_cloudtrail" "security" {
  name                          = "security-trail"
  s3_bucket_name                = aws_s3_bucket.trail_logs.id
  is_multi_region_trail         = true
  include_global_service_events = true
  enable_log_file_validation    = true
  kms_key_id                    = aws_kms_key.trail.arn
}

resource "aws_s3_bucket" "trail_logs" {
  bucket              = "lendco-cloudtrail-logs-ap-south-1"
  object_lock_enabled = true
}

resource "aws_s3_bucket_object_lock_configuration" "trail_logs" {
  bucket = aws_s3_bucket.trail_logs.id

  rule {
    default_retention {
      mode = "COMPLIANCE"
      days = 365
    }
  }
}
```

*A multi region CloudTrail with log file validation, written to a bucket in Mumbai (ap-south-1) with Object Lock. The bucket policy CloudTrail needs is left out to keep this short.*

- **enable_log_file_validation:** CloudTrail writes signed digest files, so `aws cloudtrail validate-logs` can later prove whether any log file was changed or deleted.
- **Object Lock in COMPLIANCE mode:** nobody, not even the root user, can delete or overwrite the objects for 365 days.
- **Separate account:** many teams send logs to a dedicated log archive account, so an attacker in the app account cannot touch them.

> **Note**
> 
> CloudTrail records management events, such as creating users or changing security groups, by default. Data events, such as reading S3 objects, are off by default and cost extra. Turn them on for buckets that hold sensitive data.

---

## 6. Turning Logs into Alerts

Logs nobody reads only help after the damage is done. Detection rules watch the stream and raise alerts in minutes.

![A detection flow in two rows. First row: an event, 2,300 records exported, is checked by a rule, highlighted yellow, that matches over 500 records in 5 minutes. The rule sends an alert by Slack and a phone call. Second row: the on call engineer investigates who, what and from where, then contains the problem by revoking the API key, shown in black.](../images/security-devsecops-security-logging/1796025070819-642432494.png)

*The time from event to containment is what good security logging really buys you.*

| Rule | Built from | Why it fires |
|---|---|---|
| Over 20 failed logins from one IP in 5 minutes | Auth logs | Password guessing |
| Root or break glass account login | CloudTrail ConsoleLogin | Should almost never happen |
| StopLogging or DeleteTrail called | CloudTrail | Someone is trying to blind you |
| Bulk export above normal volume | App security events | Data theft, Diya's exact case |
| Login from a new country for an admin | Sign-in logs | Stolen credentials |

Start with a handful of rules that would have caught real incidents. Trusted alerts beat a hundred muted ones.

---

## 7. Diya's Fix, Step by Step

1. **Define events:** agree on a JSON format with who, what, when, where and outcome, and add it to login, role change and export code.
2. **Mask secrets:** a shared helper strips tokens and masks PAN and phone numbers before anything is logged.
3. **Ship everything:** Fluent Bit as a DaemonSet in Kubernetes and as a service on the three VMs.
4. **Store centrally:** OpenSearch for 90 days of fast search, with all logs also archived to S3 with Object Lock for 365 days.
5. **Turn on cloud logs:** a multi region CloudTrail with validation, VPC Flow Logs and S3 data events for the loan documents bucket.
6. **Add rules:** six alerts, starting with bulk export and logging changes.
7. **Clean up keys:** every API key tied to a named owner, and keys unused for 30 days disabled.

Four months later, at 1:12 AM, the bulk export rule fired: a staff API key had pulled 2,300 records in three minutes from an unknown IP. The on call engineer revoked the key at 1:23 AM. By 6 AM Diya had a full timeline, with every request, IP and record count, and the CERT-In report went out well inside six hours.

> 💡 **What changed**
> 
> The same kind of attack happened twice. The first time it took nine days to guess what happened. The second time it took eleven minutes to stop it, because every important action now left a structured, central, protected record that a rule was watching.

---

## 8. Common Myths

**✅ Pros**

- Reality: logs on the same server can be wiped by whoever breaks into it, so ship them off at once.
- Reality: more logs without structure only make search slower; log the right events in JSON.
- Reality: logs need alerts on top, or you only learn about attacks from customers.
- Reality: logs often hold personal data, so they need masking and access control too.

**❌ Cons**

- Myth: logs on each server are good enough.
- Myth: log everything at debug level and you are covered.
- Myth: collecting logs is the same as monitoring.
- Myth: logs are internal, so nobody cares what is in them.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Logging passwords or tokens | The log store becomes a goldmine | Mask or drop secrets in one shared helper |
| Free text messages only | Searching by user or IP is painful | Structured JSON with fixed field names |
| Keeping logs for 7 days | Breaches found weeks later have no trail | At least 180 days, longer in an archive |
| Using local server time | Timelines across systems do not line up | Log in UTC with an ISO 8601 timestamp |
| Same admins for apps and logs | One stolen account can erase the evidence | Separate log account with Object Lock |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What should a security log event contain? | Who, what, when (UTC), where from, outcome, request ID |
| What must never be logged? | Passwords, tokens, keys, full card, PAN or Aadhaar numbers |
| How do you stop attackers deleting logs? | Ship off host fast, separate account, Object Lock, CloudTrail validation |
| How long do you keep logs in India? | CERT-In asks for a rolling 180 days; many keep a year in archive |
| Logging vs monitoring? | Logs are records; monitoring adds rules and alerts on top |

#### A weak answer and a strong one

> We send all our logs to ELK, so we have security logging.

> Every security event is a JSON line with actor, action, resource, source IP, outcome and a UTC timestamp, with secrets masked. Fluent Bit ships it within seconds to OpenSearch and to a locked S3 archive in a separate account, kept a year to cover CERT-In's 180 days. On top we run a handful of alert rules, like bulk exports and CloudTrail StopLogging, that page on call.

The strong answer covers what is logged, how it is protected, how long it is kept, and how it turns into action.

---

## 11. Try This Today

About 30 minutes on a free tier Ubuntu instance or a local VM.

- **Watch the attacks:** if your instance has SSH open to the internet, run the failed password command above after a day and count the IPs.
- **Write an event:** save the Python helper as `security_log.py`, run `python3 security_log.py`, and change it to mask a phone number field.
- **Ship it:** install Fluent Bit, point the tail input at a test file, use the `stdout` output, and watch lines appear as you append to the file.
- **Check your cloud:** in the AWS console, open CloudTrail Event history and find your own most recent ConsoleLogin event. Event history is free for 90 days of management events.

---

## 12. Key Takeaways

- Security logs are evidence: who did what, to which resource, from where, and whether it worked.
- Log logins, permission changes, data exports and security config changes; never log secrets.
- Use structured JSON with UTC timestamps and ship logs off the machine within seconds.
- Protect logs with a separate account, Object Lock and CloudTrail log file validation, and keep at least 180 days.
- A few trusted alert rules turn logs into minutes of response instead of days of guessing.
- Next up is **Audit Logs**, which looks at the detailed trails from Linux auditd, Kubernetes and cloud platforms that record every change.
