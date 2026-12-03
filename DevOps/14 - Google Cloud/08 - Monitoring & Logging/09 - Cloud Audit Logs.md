# Cloud Audit Logs

*Google Cloud › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-audit-logs

Neel was a cloud engineer at a digital lending company in Mumbai that collects about 18,000 loan EMIs on a busy Saturday night. At 10:50 PM one Saturday, the payments API behind an external Application Load Balancer started returning 502 errors. All 6 backend VMs were healthy when Neel logged in, yet the load balancer marked every one of them unhealthy. After 40 minutes Neel found the cause: the firewall rule `allow-lb-health-checks` had disappeared, so health check probes could no longer reach the VMs.

Recreating the rule took two minutes. Finding out who deleted it took three hours of Slack messages, and nobody owned up because nobody remembered doing it. Then on Monday an RBI compliance auditor asked a harder question: list every person and service that read files from the KYC documents bucket in the last 90 days. Neel had no answer at all. Both questions had one answer, and it had been sitting in the project the whole time: Cloud Audit Logs.

![Map of this topic. At the top is Cloud Audit Logs. Below it are six parts: what it is, who did what and when. Four log types, admin, data, system and policy. Querying audit logs with gcloud logging read. Turning on Data Access, auditConfigs in IAM. Keeping logs longer, org sinks to BigQuery. And interview questions, what they really ask.](../images/gcp-cloud-audit-logs/1796027215898-979554231.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Audit Logs Actually Are

> 💡 **In one line**
> 
> Cloud Audit Logs are the records Google Cloud services write for every administrative action and, when enabled, every data access on your resources, answering who did what, where and when, and stored in Cloud Logging.

Every Google Cloud service that supports audit logging writes these entries for you. You do not install an agent. When someone deletes a firewall rule from the console, runs `gcloud`, or applies Terraform, the call goes to a Google API, and that API writes an audit log entry.

Each entry is a structured `AuditLog` record inside `protoPayload`. The fields you will use most are:

- **authenticationInfo.principalEmail:** the user or service account that made the call.
- **methodName:** the API method, such as `v1.compute.firewalls.delete` or `storage.objects.get`.
- **resourceName:** the exact resource that was touched.
- **requestMetadata:** the caller IP address and user agent, which tells you if it came from the console, gcloud or Terraform.
- **status:** whether the call succeeded or was denied.

---

## 2. The Four Types of Audit Logs

Not all audit logs are on by default, and they are not all kept for the same time. This table is the heart of the topic.

| Type | What it records | On by default? | Kept in | Charged? |
|---|---|---|---|---|
| Admin Activity | Changes to configuration or metadata, like creating a VM or changing IAM | Always on, cannot be disabled | _Required bucket, 400 days | No |
| Data Access | Reads of configuration and reads or writes of user data | Off, except BigQuery | _Default bucket, 30 days unless changed | Yes, as Cloud Logging ingestion |
| System Event | Actions taken by Google systems, like live migrating a VM | Always on, cannot be disabled | _Required bucket, 400 days | No |
| Policy Denied | Access denied by a security policy such as VPC Service Controls | On, can be excluded | _Default bucket, 30 days unless changed | Yes, as Cloud Logging ingestion |

Data Access logs have three sub types: **ADMIN_READ** for reading configuration, **DATA_READ** for reading user data, and **DATA_WRITE** for writing user data. They are off by default for a reason: a busy bucket can produce millions of entries a day.

Each type has its own log name, which is how you filter for it:

```plaintext
projects/PROJECT_ID/logs/cloudaudit.googleapis.com%2Factivity
projects/PROJECT_ID/logs/cloudaudit.googleapis.com%2Fdata_access
projects/PROJECT_ID/logs/cloudaudit.googleapis.com%2Fsystem_event
projects/PROJECT_ID/logs/cloudaudit.googleapis.com%2Fpolicy
```

---

## 3. How an Action Becomes an Audit Entry

![How an audit entry is written and kept, in two rows. First row: an API call from the console, gcloud or CI. The service acts, for example create, delete or read. An audit entry is written with who, what and when. Second row: the Log Router checks every sink. The entry lands in the log buckets, _Required for 400 days or _Default for 30 days. An org sink can also copy it to BigQuery for years.](../images/gcp-cloud-audit-logs/1796027216918-90466572.png)

*Audit entries flow through the same Log Router as every other log, so sinks can copy them anywhere.*

The **_Required** bucket holds Admin Activity and System Event logs for 400 days, and you cannot change or delete it. The **_Default** bucket holds everything else for 30 days unless you change its retention. For anything longer, such as a regulator asking for several years, you route copies through a sink.

---

## 4. Querying Audit Logs

Neel's first question was simple: who deleted the firewall rule? Viewing Admin Activity logs needs `roles/logging.viewer`. Viewing Data Access logs needs `roles/logging.privateLogViewer`, because they can contain sensitive details.

```bash
gcloud logging read \
  'logName="projects/lendkart-prod/logs/cloudaudit.googleapis.com%2Factivity"
   AND protoPayload.methodName="v1.compute.firewalls.delete"' \
  --project=lendkart-prod \
  --freshness=2d \
  --format="table(timestamp, protoPayload.authenticationInfo.principalEmail, protoPayload.resourceName)"
```

*Filter by the activity log and the exact delete method, then print only the useful columns.*

The output from Neel's project looked like this; your names and times will differ. Compute Engine writes an entry when a long running operation starts and another when it ends, so you often see a pair.

```plaintext
TIMESTAMP                    PRINCIPAL_EMAIL                                         RESOURCE_NAME
2026-11-28T17:17:41.902Z     terraform-ci@lendkart-prod.iam.gserviceaccount.com      projects/lendkart-prod/global/firewalls/allow-lb-health-checks
2026-11-28T17:17:39.114Z     terraform-ci@lendkart-prod.iam.gserviceaccount.com      projects/lendkart-prod/global/firewalls/allow-lb-health-checks
```

The timestamps are in UTC, so 17:17 UTC is 10:47 PM in India. The user agent field showed Terraform, which pointed at the CI pipeline rather than a person.

#### Useful filters to keep handy

| You want to find | Filter |
|---|---|
| Every IAM policy change in a project | protoPayload.methodName="SetIamPolicy" |
| Anything one person did | protoPayload.authenticationInfo.principalEmail="neel@lendkart.in" |
| Failed or denied calls | protoPayload.status.code=7 |
| Reads of one bucket | resource.type="gcs_bucket" AND resource.labels.bucket_name="lendkart-kyc-docs" |
| Calls made through a service account impersonation | protoPayload.authenticationInfo.serviceAccountDelegationInfo:* |

Status code 7 is PERMISSION_DENIED, a common first filter when someone says "it says access denied".

![How Neel found the cause, in two rows. First row: the outage, where the health check rule was gone. Query the activity log for firewalls.delete. The principalEmail shows the terraform-ci account. Second row: the user agent and time show a CI run at 22:47. Git history shows a pull request removed the rule. The rule is restored and an alert on deletes is added.](../images/gcp-cloud-audit-logs/1796027217874-338651744.png)

*Three hours of Slack messages became one query and one Git log.*

---

## 5. Turning On Data Access Logs

The auditor's question about the KYC bucket needs **DATA_READ** logs for Cloud Storage, which were off. Data Access logs are switched on through the `auditConfigs` section of an IAM policy, at the organization, folder or project level. In the console this is *IAM and Admin, Audit Logs*.

```yaml
auditConfigs:
  - service: storage.googleapis.com
    auditLogConfigs:
      - logType: ADMIN_READ
      - logType: DATA_READ
      - logType: DATA_WRITE
        exemptedMembers:
          - serviceAccount:backup-job@lendkart-prod.iam.gserviceaccount.com
```

*Turn on all three sub types for Cloud Storage, but skip DATA_WRITE entries from the nightly backup job to save volume.*

With gcloud you fetch the policy, add this block, and write it back. The `etag` in the file protects you from overwriting a change someone else made in between.

```bash
gcloud projects get-iam-policy lendkart-prod --format=yaml > policy.yaml
gcloud projects set-iam-policy lendkart-prod policy.yaml
```

Most teams manage this in Terraform instead, so the setting is reviewed like any other change:

```hcl
resource "google_project_iam_audit_config" "storage" {
  project = "lendkart-prod"
  service = "storage.googleapis.com"

  audit_log_config {
    log_type = "DATA_READ"
  }

  audit_log_config {
    log_type = "DATA_WRITE"
  }
}
```

> **Note**
> 
> Turn on Data Access logs where they matter, such as buckets with customer documents or databases with personal data, and estimate the volume first. Enabling DATA_READ for every service in a busy project can add a large Cloud Logging bill.

---

## 6. Keeping Audit Logs for Years

Regulators in banking and insurance often expect audit trails for longer than 400 days. The standard answer is an **aggregated sink** at the organization level that copies every project's audit logs to one central place.

```bash
gcloud logging sinks create org-audit-to-bq \
  bigquery.googleapis.com/projects/lendkart-security/datasets/org_audit \
  --organization=482913706651 \
  --include-children \
  --use-partitioned-tables \
  --log-filter='logName:"cloudaudit.googleapis.com"'
```

*The sink catches audit logs from every project under the organization, including projects created later.*

After creating the sink, grant its writer identity, printed by the command, `roles/bigquery.dataEditor` on the dataset. BigQuery lets the security team run SQL across years of history, and a Cloud Storage bucket with a retention policy and Archive class is a cheaper choice for logs you only keep for compliance.

---

## 7. Neel's Fix, Step by Step

1. **Find the actor:** one `gcloud logging read` query showed `terraform-ci` deleted the rule at 10:47 PM.
2. **Find the change:** Git history showed a refactor pull request that dropped the firewall rule from the Terraform code.
3. **Fix the code:** the rule went back into Terraform with a `prevent_destroy` lifecycle block.
4. **Alert on it:** a log based alert in Cloud Monitoring now pages on `firewalls.delete` in production.
5. **Turn on Data Access:** DATA_READ and DATA_WRITE for Cloud Storage in the KYC project, through Terraform.
6. **Keep it:** an organization sink sends all audit logs to BigQuery for seven years.

> 💡 **What changed**
> 
> The logs that solved the outage were already there, free and always on. What Neel added was the habit of asking the logs first, and the Data Access settings that make the next auditor question a five minute SQL query.

Three months later the auditor came back. Neel ran one BigQuery query over the `org_audit` dataset and handed over the list of every principal that read from the KYC bucket, with timestamps and IP addresses, the same afternoon.

---

## 8. Common Myths

**✅ Pros**

- Reality: Admin Activity and System Event logs are always on, free and kept 400 days.
- Reality: Data Access logs are off by default for most services, so you must enable them.
- Reality: an aggregated sink can keep audit logs for as long as your regulator needs.
- Reality: Terraform and CI changes are logged under the service account they run as.

**❌ Cons**

- Myth: you have to pay to get any audit trail in Google Cloud.
- Myth: every read of every bucket is logged automatically.
- Myth: audit logs disappear after 30 days, no matter what.
- Myth: changes made by automation leave no trace.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Assuming data reads are logged | You cannot answer who read sensitive data | Enable DATA_READ on services that hold sensitive data |
| Enabling Data Access for everything | Log volume and the bill jump overnight | Enable per service and exempt noisy service accounts |
| Sharing one CI service account for all pipelines | principalEmail cannot tell which pipeline acted | Use a separate service account per pipeline |
| Reading times as local time | You look at the wrong part of the incident | Remember audit timestamps are in UTC |
| Granting logging.viewer and expecting Data Access logs | Data Access entries do not show up | Grant roles/logging.privateLogViewer to those who need them |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the four audit log types? | Admin Activity, Data Access, System Event, Policy Denied, with defaults and retention |
| How do you find who deleted a resource? | Filter the activity log by methodName and read principalEmail and user agent |
| How do you enable Data Access logs? | auditConfigs in the IAM policy, per service, with exemptedMembers for noise |
| How do you keep audit logs for 7 years? | Aggregated organization sink to BigQuery or a Cloud Storage bucket |
| Why are Data Access logs off by default? | Volume and cost; reads can be far more frequent than changes |

#### A weak answer and a strong one

> Cloud Audit Logs record everything that happens in the project so you can check it later.

> There are four types. Admin Activity and System Event are always on, free and kept 400 days in the _Required bucket. Data Access is off by default except BigQuery and is turned on per service through auditConfigs. Policy Denied records VPC Service Controls denials. When a firewall rule vanished in production, I filtered the activity log for firewalls.delete, found our Terraform CI service account, and traced it to a pull request in ten minutes.

The strong answer knows the defaults, which is where most candidates slip, and shows the query in real use.

---

## 11. Try This Today

This works on the free tier: Admin Activity logs cost nothing, and a test bucket with a few files stays inside free limits.

- **Make a change:** create and then delete a firewall rule with `gcloud compute firewall-rules create` and `delete`.
- **Find it:** run the `gcloud logging read` query from section 4 and spot your own email.
- **Enable reads:** turn on DATA_READ for Cloud Storage in a test project from *IAM and Admin, Audit Logs*.
- **Trigger a read:** copy a file from a test bucket with `gcloud storage cp` and find the `storage.objects.get` entry.
- **Clean up:** turn DATA_READ off again and delete the bucket.

---

## 12. Key Takeaways

- Cloud Audit Logs answer who did what, where and when, using principalEmail, methodName and resourceName.
- Admin Activity and System Event logs are always on, free and kept 400 days.
- Data Access logs are off by default except BigQuery; enable them per service with auditConfigs.
- Use gcloud logging read or Logs Explorer with the audit log name to investigate.
- Use an aggregated organization sink for long term retention and central search.
- Next up is **Personalized Service Health**, which tells you when a Google Cloud incident affects the services and regions your projects actually use.
