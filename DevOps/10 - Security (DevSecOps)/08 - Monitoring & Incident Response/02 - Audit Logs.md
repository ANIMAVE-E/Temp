# Audit Logs

*Security (DevSecOps) › Monitoring & Incident Response*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-audit-logs

Vihaan was the senior platform engineer at a healthtech startup in Hyderabad that stored lab reports for about 2.3 lakh patients. The company ran three AWS accounts and one Amazon EKS cluster. On a Tuesday morning a hospital chain that was a big client sent an angry email: their scanner had found the production PostgreSQL database reachable from the internet on port 5432. Someone had opened the security group to `0.0.0.0/0`, and it had stayed open for 11 hours.

The CTO asked the obvious question: who did it? Vihaan opened the CloudTrail console and found the change in a minute. It had been made by an IAM user called `ops-shared`, from the office IP address. Seven engineers used that same access key. All seven said it was not them. The same week the client's auditor asked for one full year of audit logs and proof that nobody had edited them. The account only had the default 90 days of history, and no proof of anything. Vihaan realised the company had logs, but not an audit trail.

![Map of this topic. A black header node, Audit Logs, points to six parts. What an audit log is, who did what and when. Kubernetes audit, the API server policy. Where they come from, cloud, cluster and server. Linux auditd, where the auid survives sudo. CloudTrail you can trust, org wide and locked. Interview questions, what they really ask.](../images/security-devsecops-audit-logs/1796026675589-405120780.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Audit Log Is

> 💡 **In one line**
> 
> An audit log is a chronological, tamper resistant record of who did what, to which resource, when, from where and with what result, kept so that any change can be traced back to a single accountable identity.

Audit logs are a narrower, stricter part of the security logging from the previous topic. They record **changes and privileged actions**: a security group edited, a user given admin rights, a Kubernetes Secret read, a sudoers file modified. Their job is accountability, so they must answer six questions without guessing.

- **Who:** a real person or a named workload, never a shared account.
- **What:** the exact action, such as `AuthorizeSecurityGroupIngress` or `delete`.
- **Which resource:** the security group ID, the namespace and name, the file path.
- **When:** a precise timestamp, ideally in UTC.
- **From where:** source IP, tool and user agent.
- **Result:** allowed or denied, success or failure.

Two more properties separate a real audit trail from a pile of logs. It is **complete**, covering every account and every Region, and it is **tamper evident**, so you can prove nobody edited or deleted entries afterwards.

---

## 2. Where Audit Logs Come From

Every control plane in a DevOps stack keeps its own audit log, and you need all of them.

| Layer | Audit source | On by default? |
|---|---|---|
| AWS accounts | AWS CloudTrail | Event history keeps 90 days of management events; a trail is needed for more |
| Azure subscriptions | Azure Activity log, Microsoft Entra audit logs | Yes, kept 90 days; export with diagnostic settings for longer |
| Google Cloud projects | Cloud Audit Logs | Admin Activity always on and kept 400 days; Data Access mostly off |
| Kubernetes | API server audit log | No on self managed clusters and on EKS; you must turn it on |
| Linux servers | auditd, /var/log/audit/audit.log | Installed by default on RHEL family, not on Ubuntu |
| Code and CI | GitHub or GitLab audit log | Yes for organisations, retention depends on plan |
| Databases | pgAudit for PostgreSQL, RDS database activity streams | No, enable per database |

Retention is not only a technical choice. In India, the CERT-In directions of 2022 ask organisations to keep logs of their ICT systems for a rolling 180 days within Indian jurisdiction. Enterprise clients often ask for a year.

---

## 3. AWS CloudTrail: Event History and Trails

Every AWS API call, from the console, the CLI, Terraform or an SDK, is a CloudTrail event. CloudTrail gives you two very different things.

- **Event history:** free, always on, 90 days of management events, per Region, read only in the console or with `lookup-events`. Good for a quick look, not an audit trail.
- **A trail:** delivers log files to an S3 bucket, typically within about 5 minutes of the call, and keeps them as long as you want. It can cover every Region and every account in an AWS Organization.

This is the command Vihaan ran to find the security group change. The output is from the production account in ap-south-1; your values will differ.

```bash
aws cloudtrail lookup-events \
  --region ap-south-1 \
  --lookup-attributes AttributeKey=EventName,AttributeValue=AuthorizeSecurityGroupIngress \
  --start-time 2026-09-21T00:00:00Z \
  --query 'Events[].[EventTime,Username,EventName]' \
  --output text
```

*`lookup-events` accepts one lookup attribute per call, such as EventName, Username, AccessKeyId or ResourceName.*

```plaintext
2026-09-22T17:42:19+00:00	ops-shared	AuthorizeSecurityGroupIngress
2026-09-21T06:05:51+00:00	terraform-ci	AuthorizeSecurityGroupIngress
```

The tool worked. The identity design failed. `ops-shared` tells you which key was used, not which human used it. After the fix, every engineer signs in through AWS IAM Identity Center with a personal session. Here is a similar event from the new trail, seven weeks later in the staging account, trimmed for width.

```json
{
  "eventVersion": "1.10",
  "userIdentity": {
    "type": "AssumedRole",
    "arn": "arn:aws:sts::444455556666:assumed-role/AWSReservedSSO_PlatformAdmin_5f2c8a1b9d3e4f60/arjun.m",
    "accountId": "444455556666"
  },
  "eventTime": "2026-11-17T17:42:19Z",
  "eventSource": "ec2.amazonaws.com",
  "eventName": "AuthorizeSecurityGroupIngress",
  "awsRegion": "ap-south-1",
  "sourceIPAddress": "203.0.113.24",
  "userAgent": "APN/1.0 HashiCorp/1.0 Terraform/1.13.4 (+https://www.terraform.io) terraform-provider-aws/6.18.0",
  "requestParameters": {
    "groupId": "sg-0c1d2e3f4a5b6c7d8",
    "ipPermissions": {
      "items": [
        {
          "ipProtocol": "tcp",
          "fromPort": 5432,
          "toPort": 5432,
          "ipRanges": { "items": [{ "cidrIp": "0.0.0.0/0" }] }
        }
      ]
    }
  },
  "readOnly": false,
  "eventType": "AwsApiCall"
}
```

*One CloudTrail record: the session name at the end of the ARN names the person, and requestParameters shows exactly what was opened. The user agent even shows the change came from Terraform.*

---

## 4. Building a Trail You Can Trust

Vihaan rebuilt the setup in a dedicated log archive account with Terraform. The flow looks like this.

![The CloudTrail trust pipeline from top to bottom. An API call in any account and any Region is recorded by the organization trail, highlighted yellow, which records every account. The trail sends log files to a log archive bucket with Object Lock for 365 days, and in parallel writes digest files with hourly signed hashes, shown in grey. Both the bucket and the digests lead to the final black node, proof for the auditor, where validate-logs passes.](../images/security-devsecops-audit-logs/1796026677075-588453556.png)

*Logs go to a bucket nobody can edit, and digest files prove nothing was removed.*

```hcl
resource "aws_s3_bucket" "audit" {
  bucket              = "org-audit-logs-ap-south-1"
  object_lock_enabled = true
}

resource "aws_s3_bucket_versioning" "audit" {
  bucket = aws_s3_bucket.audit.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_object_lock_configuration" "audit" {
  bucket = aws_s3_bucket.audit.id
  rule {
    default_retention {
      mode = "COMPLIANCE"
      days = 365
    }
  }
}

resource "aws_s3_bucket_policy" "audit" {
  bucket = aws_s3_bucket.audit.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AclCheck"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:GetBucketAcl"
        Resource  = aws_s3_bucket.audit.arn
      },
      {
        Sid       = "Write"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.audit.arn}/AWSLogs/*"
        Condition = { StringEquals = { "s3:x-amz-acl" = "bucket-owner-full-control" } }
      }
    ]
  })
}

resource "aws_cloudtrail" "org" {
  name                          = "org-audit"
  s3_bucket_name                = aws_s3_bucket.audit.id
  is_organization_trail         = true
  is_multi_region_trail         = true
  include_global_service_events = true
  enable_log_file_validation    = true

  event_selector {
    read_write_type           = "All"
    include_management_events = true

    data_resource {
      type   = "AWS::S3::Object"
      values = ["arn:aws:s3:::prod-patient-reports/"]
    }
  }

  depends_on = [aws_s3_bucket_policy.audit]
}
```

*An organization trail is created from the management account or a delegated administrator account.*

- **is_organization_trail:** one trail logs every member account. Member accounts can see it but cannot stop or delete it.
- **is_multi_region_trail:** attackers love unused Regions. This catches a change in us-east-1 even if you only run in Mumbai.
- **enable_log_file_validation:** CloudTrail writes an hourly digest file holding SHA-256 hashes of every log file, signed by AWS.
- **Object Lock COMPLIANCE:** for 365 days nobody, not even the root user, can delete or overwrite a log file.
- **data_resource:** management events are free for the first copy; S3 object reads are data events, cost extra and are off unless you choose them. Vihaan turned them on only for the patient reports bucket.

#### Proving nothing was touched

This is what the auditor wanted. The output is from the log archive account after the trail had run for four weeks; your numbers will differ.

```bash
aws cloudtrail validate-logs \
  --trail-arn arn:aws:cloudtrail:ap-south-1:111122223333:trail/org-audit \
  --start-time 2026-11-01T00:00:00Z
```

```plaintext
Validating log files for trail arn:aws:cloudtrail:ap-south-1:111122223333:trail/org-audit between 2026-11-01T00:00:00Z and 2026-11-29T10:12:44Z

Results requested for 2026-11-01T00:00:00Z to 2026-11-29T10:12:44Z
Results found for 2026-11-01T00:00:00Z to 2026-11-29T10:00:00Z:

682/682 digest files valid
41893/41893 log files valid
```

> 💡 **Why digests matter**
> 
> Object Lock stops deletion inside the bucket. Digest files go further: if anyone copied the logs elsewhere and edited them, or a file went missing before it was locked, validate-logs would report it as INVALID or not found. That turns "trust us" into a check anyone can run.

---

## 5. Kubernetes API Audit Logs

CloudTrail does not see inside your cluster. A `kubectl delete` or a RoleBinding that grants cluster-admin only shows up in the API server audit log, which is off unless you turn it on.

![How a Kubernetes audit event is created, in two rows. First row: kubectl delete sends a request, the API server checks who you are, and the audit policy, highlighted yellow, is checked where the first match wins. Second row: an audit event is written with user, verb, object and result, and goes to a backend, shown in black, which is a log file or CloudWatch.](../images/security-devsecops-audit-logs/1796026679704-701715619.png)

*Every request is matched against the policy, which decides how much detail to record.*

On a self managed cluster you write a policy file. Rules are checked top to bottom and the first match decides the level: `None`, `Metadata`, `Request` or `RequestResponse`.

```yaml
apiVersion: audit.k8s.io/v1
kind: Policy
omitStages:
  - RequestReceived
rules:
  - level: None
    users: ["system:kube-proxy"]
    verbs: ["watch"]
  - level: None
    nonResourceURLs: ["/healthz*", "/readyz*", "/livez*"]
  - level: Metadata
    resources:
      - group: ""
        resources: ["secrets", "configmaps"]
  - level: RequestResponse
    resources:
      - group: rbac.authorization.k8s.io
        resources: ["roles", "rolebindings", "clusterroles", "clusterrolebindings"]
  - level: Request
    verbs: ["create", "update", "patch", "delete"]
  - level: Metadata
```

*Secrets stay at Metadata so their values never land in the log. RBAC changes get full detail. Everything else gets at least who and what.*

You pass it to the API server with flags such as `--audit-policy-file=/etc/kubernetes/audit-policy.yaml`, `--audit-log-path=/var/log/kubernetes/audit/audit.log`, `--audit-log-maxage=30` and `--audit-log-maxbackup=10`, then ship that file off the node. On managed clusters you only switch it on: on EKS it is a control plane log type that goes to CloudWatch Logs under `/aws/eks/<cluster>/cluster`, with a policy AWS manages.

```bash
aws eks update-cluster-config \
  --region ap-south-1 \
  --name prod \
  --logging '{"clusterLogging":[{"types":["audit"],"enabled":true}]}'
```

One event from the log, pretty printed and trimmed, looks like this:

```plaintext
{
  "kind": "Event",
  "apiVersion": "audit.k8s.io/v1",
  "level": "Request",
  "stage": "ResponseComplete",
  "verb": "delete",
  "user": { "username": "arn:aws:sts::111122223333:assumed-role/AWSReservedSSO_PlatformAdmin_5f2c8a1b9d3e4f60/arjun.m" },
  "sourceIPs": ["203.0.113.24"],
  "userAgent": "kubectl/v1.33.2",
  "objectRef": { "resource": "configmaps", "namespace": "reports", "name": "report-api-config" },
  "responseStatus": { "code": 200 },
  "requestReceivedTimestamp": "2026-11-18T04:31:09.512843Z"
}
```

---

## 6. Linux auditd on Servers

For VMs like Vihaan's bastion host, the Linux audit framework records actions from the kernel itself. Install it with `sudo apt install auditd` on Ubuntu, then add rules.

```bash
sudo tee /etc/audit/rules.d/50-platform.rules > /dev/null <<'EOF'
-w /etc/sudoers -p wa -k sudoers_change
-w /etc/sudoers.d/ -p wa -k sudoers_change
-w /etc/ssh/sshd_config -p wa -k sshd_config
-a always,exit -F arch=b64 -S execve -F euid=0 -F auid>=1000 -F auid!=unset -k root_cmds
-e 2
EOF
sudo augenrules --load
sudo auditctl -l
```

*-w watches a path, -p wa means writes and attribute changes, -k tags matching events, and -e 2 locks the rules until the next reboot.*

Later, when someone edits a sudoers file, you search by key. `-i` turns numeric IDs into names. Output from an Ubuntu 24.04 bastion, trimmed:

```bash
sudo ausearch -k sudoers_change -i --start today
```

```plaintext
----
type=PROCTITLE msg=audit(11/28/2026 14:02:11.381:51207) : proctitle=vim /etc/sudoers.d/deploy
type=PATH msg=audit(11/28/2026 14:02:11.381:51207) : item=1 name=/etc/sudoers.d/deploy nametype=CREATE
type=SYSCALL msg=audit(11/28/2026 14:02:11.381:51207) : arch=x86_64 syscall=openat success=yes auid=arjun uid=root euid=root tty=pts1 ses=12 comm=vim exe=/usr/bin/vim.basic key=sudoers_change
```

Look at `auid=arjun` next to `uid=root`. The **audit user ID** is set at login and survives `sudo` and `su`, so the record names the human even though the command ran as root.

> **Note**
> 
> Audit logs on the machine itself are only a first copy. Ship /var/log/audit/audit.log to your central store, as the previous topic showed, so a root user cannot wipe the evidence.

---

## 7. Vihaan's Investigation, Done Properly

Seven weeks after the rebuild, the hospital's scanner flagged port 5432 again, this time on staging. Here is how it went.

1. **Find the event:** `lookup-events` on AuthorizeSecurityGroupIngress showed the change at 17:42 UTC.
2. **Name the person:** the ARN ended in `arjun.m` through the PlatformAdmin permission set, not a shared key.
3. **See the context:** the user agent showed Terraform, and the CI history showed a run with the wrong variable file, not an attacker.
4. **Fix it:** the rule was removed within 10 minutes, and a CI check now blocks `0.0.0.0/0` on database ports.
5. **Prove it:** `validate-logs` showed every digest and log file valid for the auditor.
6. **Close the gap:** the `ops-shared` IAM user and its key were deleted for good.

The whole investigation took 12 minutes, and nobody had to ask seven people whether it was them. The client renewed the contract.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Shared IAM users or a shared root login | The log names a key, not a person | Personal SSO sessions and roles for every human |
| Relying on CloudTrail event history | Only 90 days, one Region at a time, no proof | An organization trail to a locked bucket |
| Trail in only one Region | Changes in unused Regions go unseen | Use a multi Region trail |
| Logs in the same account they audit | An admin there can delete the evidence | A separate log archive account with Object Lock |
| Kubernetes audit left off | No record of kubectl deletes or RBAC changes | Enable it and keep Secrets at Metadata level |
| Logging RequestResponse for Secrets | Secret values end up in the audit log | Metadata level for secrets and configmaps |

---

## 9. Common Myths

**✅ Pros**

- Reality: event history is a convenience; an audit trail needs a trail, retention and integrity checks.
- Reality: an audit log is only useful if every identity in it maps to one person or one workload.
- Reality: Object Lock and digest files make tampering impossible or detectable, even for admins.
- Reality: audit logs exist at every layer, and each one must be enabled on its own.

**❌ Cons**

- Myth: CloudTrail is on by default, so AWS auditing is done.
- Myth: knowing which access key made a change is good enough.
- Myth: admins can always clean up logs, so audit trails cannot be trusted.
- Myth: cloud audit logs also cover what happens inside Kubernetes and on servers.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an audit log? | Who, what, which resource, when, from where, result; complete and tamper evident |
| Event history versus a trail? | 90 days and per Region versus long retention in S3, multi Region and org wide |
| How do you prove logs were not altered? | Log file validation digests, validate-logs, Object Lock, a separate account |
| How do you audit Kubernetes? | API server audit policy, levels, first match wins, Secrets at Metadata, EKS audit log type |
| Why is auid useful on Linux? | It keeps the login user through sudo and su, so root actions map to a person |

#### A weak answer and a strong one

> We have CloudTrail turned on, so we can see everything that happens in AWS.

> We run an organization trail across all Regions into a separate log archive account with Object Lock in compliance mode and log file validation on. Every human signs in through IAM Identity Center, so each event names a person. EKS audit logs go to CloudWatch, and auditd covers the bastion. When we had a database port opened by mistake, we found the person and the cause in 12 minutes and showed the auditor a clean validate-logs result.

---

## 11. Try This Today

This takes about 30 minutes in a personal AWS account and a local cluster. The first copy of management events in a trail is free; S3 storage for a few days of logs costs a few rupees at most.

- **Look first:** run `aws cloudtrail lookup-events --max-results 5 --output table` and find your own recent actions.
- **Create a trail:** in the CloudTrail console create a multi Region trail with log file validation on, wait an hour, then run `validate-logs` against it.
- **Read one record:** download a log file from S3, open the JSON and find `userIdentity`, `eventName` and `sourceIPAddress`.
- **Kubernetes:** start a kind or minikube cluster with the audit policy above, delete a ConfigMap and find the event.

---

## 12. Key Takeaways

- An audit log answers who, what, which resource, when, from where and with what result.
- It is only trustworthy if it is complete, tamper evident and tied to one real identity per entry.
- CloudTrail event history is 90 days; an organization trail with validation and Object Lock is the real audit trail.
- Kubernetes and Linux keep their own audit logs, and both must be switched on and shipped off the machine.
- Shared accounts destroy accountability faster than any missing log.
- Next up is **SIEM (Concept)**, which shows how audit logs, security logs and alerts from every layer land in one place and get connected into a single story.
