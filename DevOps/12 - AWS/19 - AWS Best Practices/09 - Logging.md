# Logging

*AWS › AWS Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-logging

Harsh was a DevOps engineer at a bill payments fintech in Gurugram. The app let 3 million users pay electricity, gas and broadband bills, and it ran on ECS across two AWS accounts. In November, a partner bank's security audit asked a simple question: who opened port 5432 on the production database security group in June, and was it approved?

Harsh could not answer. The CloudTrail console showed event history only for the last 90 days, and nobody had ever created a trail to keep events longer. While searching for anything useful, Harsh found two more problems. Every CloudWatch log group was set to *Never expire*, holding about 38 TB and adding roughly ₹1.7 lakh to the monthly bill. And the app wrote plain text lines with full mobile numbers in them, so searching across services meant a lot of guessing and was a privacy risk. The audit gave the team 30 days to fix logging. This lesson is what Harsh built.

![Map of this topic. A black header node labelled Logging points to six parts. Kinds of logs: app, audit, network and access. Structured app logs: JSON with request IDs. CloudTrail trails: who did what, when. One log archive: a separate, locked account. Retention and cost: keep what you need. Interview questions: what they really ask.](../images/aws-logging/1796024207966-229281012.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Logging Means on AWS

> 💡 **In one line**
> 
> Logging is recording events from your applications and your AWS accounts as timestamped records, keeping them safe for as long as you need them, and being able to search them quickly when something goes wrong or someone asks what happened.

Metrics, from the previous topic, tell you *that* something is wrong. Logs tell you *why*, and audit logs tell you *who*. On AWS there are several kinds, and each has its own service.

| Kind of log | Answers | Where it comes from |
|---|---|---|
| Application logs | What did my code do with this request? | Your app, shipped to CloudWatch Logs |
| AWS API audit logs | Who changed what in the account? | AWS CloudTrail |
| Network flow logs | Which IPs talked to which, and was it allowed? | VPC Flow Logs |
| Access logs | Which requests hit the load balancer or CDN? | ALB, CloudFront and S3 access logs |
| DNS query logs | Which domains did my workloads look up? | Route 53 Resolver query logs |

Best practice is not to collect everything forever. It is to collect the right logs, in a useful format, in one protected place, for a defined time.

---

## 2. Structured Application Logs

A line like `ERROR timeout for user 9876543210` is readable by a person but hard to search, and it leaks a phone number. Harsh's team switched every service to **structured logs**: one JSON object per line, with the same field names everywhere.

```python
import json
import logging
import sys
import time


class JsonFormatter(logging.Formatter):
    def format(self, record):
        entry = {
            "ts": time.strftime("%Y-%m-%dT%H:%M:%S", time.gmtime(record.created)),
            "level": record.levelname,
            "service": "billpay-api",
            "message": record.getMessage(),
        }
        entry.update(getattr(record, "ctx", {}))
        return json.dumps(entry)


handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JsonFormatter())
log = logging.getLogger("billpay")
log.addHandler(handler)
log.setLevel(logging.INFO)

log.error(
    "biller timeout",
    extra={"ctx": {"request_id": "9f2c41d0", "biller": "MSEDCL", "latency_ms": 8012, "user_id": "u_58113"}},
)
```

*A small JSON formatter using only the standard library. Every line carries the service name, level and a request ID, plus any extra context.*

```plaintext
{"ts": "2026-11-24T06:42:19", "level": "ERROR", "service": "billpay-api", "message": "biller timeout", "request_id": "9f2c41d0", "biller": "MSEDCL", "latency_ms": 8012, "user_id": "u_58113"}
```

- **Request ID:** generate one at the edge, pass it in a header to every downstream call and log it everywhere. One ID then finds the whole story across services.
- **Internal IDs, not personal data:** log `user_id`, never phone numbers, card numbers, passwords or tokens.
- **Write to stdout:** on ECS, EKS and Lambda the platform ships stdout to CloudWatch Logs, so the app does not manage files.
- **Sensible levels:** INFO in production, DEBUG only while investigating. Debug logging at full traffic can cost more than the servers.

> **Note**
> 
> CloudWatch Logs also supports data protection policies that detect and mask sensitive data such as email addresses as logs arrive. Treat that as a safety net, not a reason to log personal data in the first place.

---

## 3. CloudTrail: Who Did What

**AWS CloudTrail** records API calls made in your account, whether from the console, the CLI, an SDK or another AWS service. Event history in the console shows management events for the last 90 days at no charge. To keep them longer, you create a **trail** that delivers events to S3. With AWS Organizations, one *organization trail* covers every account and Region.

```bash
aws cloudtrail create-trail \
  --name org-audit-trail \
  --s3-bucket-name billpay-log-archive-111122223333 \
  --is-multi-region-trail \
  --is-organization-trail \
  --enable-log-file-validation \
  --kms-key-id alias/log-archive

aws cloudtrail start-logging --name org-audit-trail
```

*Run from the management account or a delegated administrator. Log file validation writes signed digest files so you can prove logs were not edited.*

The bucket needs a bucket policy that lets CloudTrail write to it, and the KMS key policy must allow CloudTrail to use the key. The first copy of management events in a trail has no CloudTrail charge; data events, such as S3 object reads or Lambda invocations, are billed per event, so enable them only where you need them.

#### Finding the security group change

```bash
aws cloudtrail lookup-events \
  --lookup-attributes AttributeKey=EventName,AttributeValue=AuthorizeSecurityGroupIngress \
  --max-results 3 \
  --query "Events[].[EventTime,Username,EventName]" \
  --output text
```

*lookup-events searches the 90 day event history. Older events live in the trail's S3 files and are queried with Athena.*

```plaintext
2026-11-21T10:14:52+05:30	vikram.ops	AuthorizeSecurityGroupIngress
2026-11-03T16:02:11+05:30	terraform-ci	AuthorizeSecurityGroupIngress
2026-10-29T12:47:30+05:30	terraform-ci	AuthorizeSecurityGroupIngress
```

This is the recent history in Harsh's account; yours will differ. Each event also holds the source IP, the exact rule added and whether the call succeeded, which is exactly what an auditor wants.

![CloudTrail flow in two rows. First row, left to right: an API call from the console, CLI or SDK. CloudTrail, highlighted in yellow, records who, what and when. Events land in the S3 log archive as gzip JSON files. Second row: digest files prove nothing was edited, and an Athena query, the black final node, finds the change in seconds.](../images/aws-logging/1796024210563-208998594.png)

*Every API call becomes a signed, searchable record in a bucket nobody can quietly change.*

---

## 4. One Protected Log Archive

Logs are evidence. If an attacker or a careless admin can delete them from the same account they just changed, they are not worth much. The AWS best practice, built into AWS Control Tower's landing zone, is a dedicated **log archive account** that only a few people can access.

![Central logging architecture. Top row: the prod account with app logs and flow logs, the staging account with app logs and flow logs, and the organization trail, highlighted in yellow, which records API calls from all accounts. All of them send logs to the log archive account, a black node, which stores them in S3 with Object Lock and KMS. Bottom row: Athena runs SQL over months of logs, and Logs Insights searches recent app logs.](../images/aws-logging/1796024209452-278519188.png)

*Workload accounts send logs out; only the archive account keeps them, and it is locked down.*

- **S3 Object Lock:** in compliance mode, nobody, including the root user, can delete or overwrite objects until the retention date. Use it for audit logs.
- **KMS encryption:** with a customer managed key whose policy limits who can decrypt.
- **Bucket policy:** allows CloudTrail, VPC Flow Logs and Firehose to write, and denies deletes from everyone else.
- **Recent app logs:** stay in each account's CloudWatch Logs for fast search; a subscription filter can also stream them through Amazon Data Firehose into the archive bucket.

---

## 5. Retention and Cost

CloudWatch Logs charges for ingestion and for storage, and new log groups default to keeping data forever. Harsh's first fix was a script that set 30 days on every log group with no retention policy.

```bash
#!/usr/bin/env bash
set -euo pipefail

days="${1:-30}"

aws logs describe-log-groups \
  --query 'logGroups[?!retentionInDays].logGroupName' \
  --output text | tr '\t' '\n' | while read -r group; do
  [ -n "$group" ] || continue
  aws logs put-retention-policy --log-group-name "$group" --retention-in-days "$days"
  echo "set $days days on $group"
done
```

*set-retention.sh. Finds log groups with no retention set and applies a default, 30 days unless another number is passed.*

```plaintext
set 30 days on /ecs/billpay-api
set 30 days on /ecs/biller-sync
set 30 days on /aws/lambda/receipt-mailer
```

Long term audit data goes to S3, where a lifecycle rule moves it to cheaper storage classes and deletes it after seven years.

```json
{
  "Rules": [
    {
      "ID": "audit-logs-tiering",
      "Filter": { "Prefix": "AWSLogs/" },
      "Status": "Enabled",
      "Transitions": [
        { "Days": 90, "StorageClass": "GLACIER_IR" },
        { "Days": 365, "StorageClass": "DEEP_ARCHIVE" }
      ],
      "Expiration": { "Days": 2555 }
    }
  ]
}
```

*lifecycle.json, applied with `aws s3api put-bucket-lifecycle-configuration --bucket billpay-log-archive-111122223333 --lifecycle-configuration file://lifecycle.json`.*

| Log type | Hot, searchable | Archive | Why |
|---|---|---|---|
| App logs | CloudWatch Logs, 30 days | S3 for 1 year if needed | Most debugging happens within days |
| CloudTrail | Athena on S3 | Glacier classes, 7 years | Audits ask about months or years ago |
| VPC Flow Logs | CloudWatch or S3, 14 to 30 days | S3, 1 year | Security investigations |
| ALB access logs | S3 with Athena | S3, 90 days | Traffic analysis and abuse reports |

Retention periods depend on your contracts and regulators, so confirm them with your security or compliance team. For rarely searched app logs, the CloudWatch Logs Infrequent Access log class lowers ingestion cost in exchange for fewer features, so check what you give up before choosing it.

---

## 6. Searching Logs Fast

Structured logs pay off when you search them. **CloudWatch Logs Insights** automatically discovers fields in JSON log lines, so this query works without any setup.

```plaintext
fields @timestamp, request_id, biller, latency_ms
| filter service = "billpay-api" and level = "ERROR"
| stats count(*) as errors, avg(latency_ms) as avg_ms by biller
| sort errors desc
| limit 3
```

*A Logs Insights query: which billers caused the most errors in the selected time range.*

```plaintext
biller     errors   avg_ms
MSEDCL     412      7984.2
BESCOM     37       2210.5
TPDDL      9        1120.8
```

Results like these came back for Harsh in a few seconds over a day of logs from 40 tasks. One biller's API was timing out, which is a very different fix from "our app is broken". For CloudTrail and access logs in S3, Amazon Athena does the same job with SQL.

> 💡 **Logs are a product**
> 
> Treat logs like a product with users: on call engineers, auditors and security. Ask what questions they will ask, then make sure the fields, retention and access exist to answer them. Logging everything without a question in mind just builds an expensive haystack.

---

## 7. How Harsh Fixed It in 30 Days

1. **Week 1:** created a log archive account and an organization trail with log file validation, KMS and S3 Object Lock.
2. **Week 1:** ran the retention script; 38 TB of old app logs expired over the following days.
3. **Week 2:** switched every service to JSON logs with request IDs and removed phone numbers from log lines.
4. **Week 3:** turned on VPC Flow Logs for production VPCs and ALB access logs to the archive bucket.
5. **Week 4:** saved Logs Insights queries and Athena tables for the top ten questions on call and audit teams ask.

The CloudWatch Logs bill dropped from about ₹1.7 lakh to ₹26,000 a month. In the follow up audit, the bank asked again who had changed a production security group. Harsh answered in under a minute with an Athena query over the trail, including the approver's Terraform pipeline run.

---

## 8. Common Myths

**✅ Pros**

- Reality: event history covers only 90 days; a trail keeps events as long as you choose.
- Reality: structured JSON logs with request IDs make searches take seconds.
- Reality: a retention policy on every log group keeps cost predictable.
- Reality: audit logs belong in a separate account where they cannot be quietly deleted.

**❌ Cons**

- Myth: CloudTrail keeps every API call forever by default.
- Myth: plain text logs are fine because you can always grep them.
- Myth: storing every log forever is the safe choice.
- Myth: logs in the same account as the workload are secure enough.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No CloudTrail trail | Nothing older than 90 days when an auditor asks | Create a multi Region organization trail on day one |
| Never expire on every log group | Storage cost grows every month | Set retention per log group with a script or IaC |
| Logging personal data and secrets | Privacy breaches and leaked tokens | Log internal IDs; mask with data protection policies |
| Plain text logs | Slow, fragile searches | JSON logs with consistent field names |
| No request ID | Cannot follow one request across services | Generate at the edge and log it everywhere |
| Audit logs in the workload account | An attacker can delete the evidence | Log archive account with Object Lock |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| CloudTrail event history vs a trail? | 90 days of management events vs long term delivery to S3 |
| How do you protect audit logs? | Separate log archive account, Object Lock, KMS, log file validation |
| How do you control logging cost? | Retention policies, log levels, S3 lifecycle, Infrequent Access class |
| What makes app logs useful? | Structured JSON, request IDs, no personal data, stdout shipping |
| How do you search months of logs? | Athena over S3; Logs Insights for recent CloudWatch logs |

#### A weak answer and a strong one

> We send all our logs to CloudWatch and keep them, so we can check them whenever there is an issue.

> Apps write JSON with a request ID to stdout, and CloudWatch Logs keeps them for 30 days. An organization trail with log file validation sends CloudTrail to a log archive account with Object Lock and KMS, and lifecycle rules keep it seven years. When an auditor asked who opened a database port, I answered from Athena in under a minute, and our log bill fell by about 85% once retention was set.

---

## 11. Try This Today

- **Create a trail:** in the CloudTrail console, create a trail with a new S3 bucket. The first copy of management events has no CloudTrail charge; only the small S3 storage is billed.
- **Make a change:** create and delete a test security group, then find both events with `aws cloudtrail lookup-events`.
- **Set retention:** run the retention script in a test account and confirm with `aws logs describe-log-groups --query "logGroups[].[logGroupName,retentionInDays]" --output table`.
- **Query:** write one Logs Insights query against any Lambda log group, such as the ten slowest invocations by `@duration`.

---

## 12. Key Takeaways

- Different questions need different logs: app logs, CloudTrail, VPC Flow Logs, access logs and DNS logs.
- Write structured JSON logs with request IDs to stdout, and never log personal data or secrets.
- Create an organization trail with log file validation; event history alone covers only 90 days.
- Keep audit logs in a separate log archive account with Object Lock and KMS.
- Set retention on every log group and use S3 lifecycle rules for long term archives.
- Next up is **Backup & Recovery**, which covers protecting data with AWS Backup, snapshots and tested restores so a mistake or attack is never final.
