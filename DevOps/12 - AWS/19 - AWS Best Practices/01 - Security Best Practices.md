# Security Best Practices

*AWS › AWS Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-security-best-practices

Neel was the only DevOps engineer at an edtech company in Hyderabad that ran live coding classes for about 60,000 students. Everything lived in one AWS account. One Monday morning the finance team forwarded an AWS billing alert: the month to date bill had jumped by a little over ₹50,000 in a single night. Neel opened the EC2 console and found about 120 `c6i.2xlarge` instances running in six regions the company had never used, all launched at 1:40 AM, all burning CPU on cryptocurrency mining.

The cause took two hours to find. An intern had baked an IAM user access key with `AdministratorAccess` into a Docker image, and that image had been pushed to a public Docker Hub repository three weeks earlier. Nobody had noticed because CloudTrail logged only the home region, GuardDuty had never been turned on, and no alert watched for unusual activity. The attacker had fourteen quiet hours. Neel needed a plan so it could never happen again.

![Map of this topic. A black header node, Security Best Practices, points to six parts in a dashed box. Identity first, covering the root user, people and workloads. Protect data, covering KMS, S3, EBS and secrets. Org guardrails, covering accounts and SCPs. Network and instances, covering no open SSH and IMDSv2. Detect and respond, covering CloudTrail and GuardDuty. And interview questions, what they really ask.](../images/aws-security-best-practices/1796023960837-430165435.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Security Best Practices Actually Mean on AWS

> 💡 **In one line**
> 
> AWS security best practices are a small set of habits, applied in every account and every service, that keep identities on least privilege, keep data encrypted, keep networks closed by default and make sure every suspicious action is recorded and alerted on within minutes.

Everything starts with the **shared responsibility model**. AWS secures the data centres, hardware and the software that runs its services. You secure what you put on top: IAM users and roles, security group rules, bucket policies, encryption settings, patches on your EC2 instances and the code you deploy. Every mistake in Neel's incident sat on the customer side.

This topic adds no new service. It ties IAM, Organizations, KMS, CloudTrail and GuardDuty into one checklist a small team can actually run, drawn from the Security Pillar of the AWS Well Architected Framework.

---

## 2. Identity First: Root, People and Workloads

Most real AWS breaches start with a leaked credential, so identity comes first.

- **Root user:** turn on MFA, delete any root access keys and use root only for the few tasks that need it, such as closing the account. In AWS Organizations you can go further with centralised root access management and remove root credentials from member accounts entirely.
- **People:** use IAM Identity Center with your company directory (Google Workspace, Microsoft Entra ID or Okta) so engineers sign in once and get short lived credentials through permission sets. No long lived IAM users for humans.
- **Workloads:** EC2 instances, Lambda functions, ECS tasks and EKS pods get IAM roles. GitHub Actions and GitLab pipelines use OIDC federation to assume a role. None of them should hold an access key.
- **Least privilege:** start with the actions and resources a job really needs. Use IAM Access Analyzer to find unused roles, unused permissions and resources shared outside your account.

Neel started with a quick health check of the account. The outputs below are from the edtech account on the morning after the incident; your numbers will differ.

```bash
aws iam get-account-summary \
  --query 'SummaryMap.{RootMFA:AccountMFAEnabled,RootKeys:AccountAccessKeysPresent,Users:Users}'
```

*`AccountMFAEnabled` is 1 when root has MFA. `AccountAccessKeysPresent` should always be 0.*

```plaintext
{
    "RootMFA": 1,
    "RootKeys": 0,
    "Users": 14
}
```

```bash
aws iam generate-credential-report
aws iam get-credential-report --query Content --output text \
  | base64 --decode | cut -d, -f1,8,9,11
```

*The credential report is a CSV. Columns 8, 9 and 11 are MFA status, whether access key 1 is active and when it was last used.*

```plaintext
user,mfa_active,access_key_1_active,access_key_1_last_used_date
<root_account>,true,false,N/A
ci-deployer,false,true,2026-11-27T04:12:00+00:00
intern-build,false,true,2026-11-30T01:38:00+00:00
rahul.k,true,false,N/A
```

`intern-build` was the leaked key, last used at 1:38 AM. Compare that with a least privilege policy: the video service reads one S3 prefix and one secret, nothing else.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadCourseVideos",
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::edtech-course-media/videos/*"
    },
    {
      "Sid": "ReadDbSecret",
      "Effect": "Allow",
      "Action": "secretsmanager:GetSecretValue",
      "Resource": "arn:aws:secretsmanager:ap-south-1:111122223333:secret:prod/video-db-*"
    }
  ]
}
```

*Specific actions, specific ARNs. The trailing `-*` matches the six random characters Secrets Manager adds to every secret ARN.*

---

## 3. Guardrails with AWS Organizations and SCPs

One account for everything means one leaked key can touch everything. The standard pattern is a multi account setup in AWS Organizations, often built with AWS Control Tower: a management account used only for billing and Organizations, a security tooling account, a log archive account and separate workload accounts for dev, staging and prod.

![Multi account layout from top to bottom. A black node, the management account, used for billing and Organizations, points to a yellow node, SCP guardrails, which deny unused regions and keep logs switched on. The guardrails apply to three accounts side by side: the security tooling account acting as GuardDuty admin, the log archive account holding trail and Config logs, and the yellow workload accounts for dev, staging and prod.](../images/aws-security-best-practices/1796023962644-974706307.png)

*SCPs sit above every account. Even an administrator inside a workload account cannot cross them.*

A **service control policy** (SCP) sets the maximum permissions for every identity in an account, including administrators. It never grants anything on its own. This SCP would have stopped Neel's attacker twice: it blocks every region except Mumbai and Hyderabad, and it stops anyone from switching off CloudTrail or GuardDuty.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyOtherRegions",
      "Effect": "Deny",
      "NotAction": [
        "iam:*",
        "organizations:*",
        "sts:*",
        "support:*",
        "cloudfront:*",
        "route53:*",
        "budgets:*"
      ],
      "Resource": "*",
      "Condition": {
        "StringNotEquals": {
          "aws:RequestedRegion": ["ap-south-1", "ap-south-2"]
        }
      }
    },
    {
      "Sid": "ProtectSecurityServices",
      "Effect": "Deny",
      "Action": [
        "cloudtrail:StopLogging",
        "cloudtrail:DeleteTrail",
        "guardduty:DeleteDetector",
        "guardduty:DisassociateFromMasterAccount",
        "guardduty:DisassociateFromAdministratorAccount",
        "organizations:LeaveOrganization"
      ],
      "Resource": "*"
    }
  ]
}
```

*`NotAction` leaves global services such as IAM and Route 53 alone, because their calls are served from us-east-1.*

---

## 4. Detect and Respond: CloudTrail, GuardDuty and Friends

Neel's account had a trail in one region only, so the mining in six other regions left no record anyone read.

| Service | Question it answers | Turn it on |
|---|---|---|
| AWS CloudTrail | Who called which API, from where, and when? | One multi region organization trail into the log archive account |
| Amazon GuardDuty | Is something behaving like an attacker right now? | Every account and every region, with a delegated admin |
| AWS Security Hub | Which settings break best practice checks? | Enable the AWS Foundational Security Best Practices standard |
| AWS Config | What did this resource look like last week, and is it compliant? | Record all resources, add managed rules |
| IAM Access Analyzer | What is shared outside the account, and what access is unused? | One analyzer per organization |

```bash
aws cloudtrail create-trail --name org-trail \
  --s3-bucket-name edtech-log-archive-cloudtrail \
  --is-multi-region-trail --is-organization-trail \
  --enable-log-file-validation
aws cloudtrail start-logging --name org-trail
aws guardduty create-detector --enable \
  --finding-publishing-frequency FIFTEEN_MINUTES
aws securityhub enable-security-hub --enable-default-standards
```

*Log file validation adds signed digest files, so you can prove later that nobody edited the logs.*

```plaintext
{
    "DetectorId": "7ac9e1b2d4f60a8c3e5b7d9f1a2c4e6b"
}
```

Detection only helps when a human hears about it. An EventBridge rule can send every high severity GuardDuty finding to an SNS topic that pages on call.

```json
{
  "source": ["aws.guardduty"],
  "detail-type": ["GuardDuty Finding"],
  "detail": {
    "severity": [{ "numeric": [">=", 7] }]
  }
}
```

*EventBridge event pattern. GuardDuty marks high severity findings with values from 7.0 upwards.*

![Detection and response flow in two rows. Top row: a suspicious call such as RunInstances from an odd IP address is recorded in logs, CloudTrail and DNS, and GuardDuty raises a high severity finding, shown in yellow. Second row: an EventBridge rule matching severity 7 and up, shown in yellow, sends the finding to SNS, which pages the on call engineer, and the final black node is containment: disable the key and stop the VMs.](../images/aws-security-best-practices/1796023964667-794808311.png)

*Detection is only useful when it ends with a person or a script taking action.*

---

## 5. Protect Data: Encryption, S3 and Secrets

- **Encryption at rest:** use AWS KMS keys. Turn on EBS encryption by default in every region you use, and encrypt RDS, DynamoDB and S3. New S3 objects are encrypted with SSE-S3 by default; switch to SSE-KMS when you need key level access control and audit.
- **Encryption in transit:** TLS everywhere, with certificates from AWS Certificate Manager. Add a bucket policy that denies requests where `aws:SecureTransport` is false.
- **S3 public access:** new buckets block public access by default. Also turn on Block Public Access at the account level, so one console click on one bucket cannot expose it.
- **Secrets:** database passwords and API keys live in Secrets Manager or Parameter Store SecureString, never in code, Docker images or environment files in Git.

Neel put the account wide settings in Terraform so every new account gets them on day one.

```hcl
resource "aws_s3_account_public_access_block" "this" {
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_ebs_encryption_by_default" "this" {
  enabled = true
}

resource "aws_ec2_instance_metadata_defaults" "this" {
  http_tokens                 = "required"
  http_put_response_hop_limit = 2
}
```

*EBS and metadata defaults are regional settings, so apply them once per region you use. A hop limit of 2 lets containers on the instance still reach IMDSv2.*

---

## 6. Network and Instances: Close the Doors

Port 22 open to `0.0.0.0/0` is still one of the most common findings in any audit. With **Systems Manager Session Manager** you do not need inbound SSH at all: the SSM agent on the instance connects out to AWS, access is controlled by IAM, and every session can be logged.

```bash
aws ec2 describe-security-groups \
  --filters Name=ip-permission.from-port,Values=22 Name=ip-permission.cidr,Values=0.0.0.0/0 \
  --query 'SecurityGroups[].[GroupId,GroupName]' --output text
aws ssm start-session --target i-0a1b2c3d4e5f67890
```

*The first command lists groups with SSH open to the world. The second opens a shell without any inbound port.*

```plaintext
sg-0f3e2d1c0b9a87654	launch-wizard-3
sg-01a2b3c4d5e6f7a8b	bastion-old

Starting session with SessionId: neel-0d8e4c2b7a1f93e65
sh-5.2$
```

The second instance level habit is **IMDSv2**. The instance metadata service hands out role credentials. Version 2 needs a session token from a PUT request, which blocks most server side request forgery tricks that could steal those credentials through a vulnerable web app.

```bash
aws ec2 modify-instance-metadata-options \
  --instance-id i-0a1b2c3d4e5f67890 \
  --http-tokens required --http-endpoint enabled
```

Use security groups that reference each other, private subnets for anything not facing users, and AWS WAF on public load balancers. The next topic goes deeper.

---

## 7. Neel's Incident, Replayed Properly

Three weeks later Neel ran a game day: a teammate used a deliberately leaked test key from an unknown IP. This time it went very differently.

1. **Blocked by guardrails:** the attempt to launch in a non Indian region failed with an explicit deny from the SCP.
2. **Detected:** GuardDuty raised a high severity finding about anomalous IAM behaviour within minutes, and the organization trail recorded every call.
3. **Alerted:** the EventBridge rule sent the finding to SNS, and Neel's phone buzzed 6 minutes after the first API call.
4. **Contained:** Neel deactivated the key with `aws iam update-access-key --user-name intern-build --access-key-id AKIAIOSFODNN7EXAMPLE --status Inactive`.
5. **Investigated:** CloudTrail Lake showed every call that key had made, so the blast radius was clear in 20 minutes.
6. **Fixed for good:** the IAM user was deleted, the build moved to GitHub Actions with OIDC, and Docker images are now scanned for secrets before push.

> 💡 **What changed**
> 
> Neel did not buy a single new product. The tools were all native AWS services that cost a few thousand rupees a month for this account. What changed was that identities stopped holding long lived keys, guardrails sat above every account, and every important signal reached a human.

---

## 8. Common Myths

**✅ Pros**

- Reality: AWS secures the cloud itself; your IAM, network rules, data settings and patches are your job.
- Reality: GuardDuty and Security Hub cost far less than a single night of an attacker mining on your account.
- Reality: small teams benefit most from multi account guardrails, because they have the fewest people watching.
- Reality: least privilege is a loop of review and trim, helped by Access Analyzer and last accessed data.

**❌ Cons**

- Myth: AWS is secure, so my account is secure by default.
- Myth: security services are only for big companies with big budgets.
- Myth: multiple accounts and SCPs are overkill for a startup.
- Myth: least privilege is something you set up once and forget.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Access keys for people and pipelines | Keys leak through Git, images or laptops and work from anywhere | Identity Center for people, roles and OIDC for workloads |
| Attaching AdministratorAccess to save time | One leaked credential can do anything | Scope actions and ARNs, then trim with Access Analyzer |
| CloudTrail in one region only | Attacks in other regions leave no trail you read | One multi region organization trail |
| GuardDuty on but nobody alerted | Findings pile up unread for weeks | EventBridge rule to SNS or your paging tool |
| SSH open to 0.0.0.0/0 | Thousands of brute force attempts every day | Session Manager and no inbound port 22 |
| Using the root user for daily work | The most powerful login is used most often | MFA on root, no root keys, daily work via roles |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain the shared responsibility model | AWS secures the cloud; you secure IAM, data, network rules and patches in it |
| How do you give an EC2 app access to S3? | An IAM role with an instance profile and a scoped policy, never access keys |
| What is an SCP and does it grant access? | Maximum permission boundary per account; it never grants, only limits |
| An access key leaked on GitHub. What do you do? | Deactivate it, check CloudTrail for its calls, remove what it created, rotate, fix the root cause |
| How do you know if someone is attacking your account? | Multi region CloudTrail, GuardDuty everywhere, alerts through EventBridge and SNS |
| Why IMDSv2? | Session token stops most SSRF based theft of instance role credentials |

#### A weak answer and a strong one

> I would use IAM, enable MFA and encrypt everything, because security is very important on AWS.

> I start with identity: MFA on root and no root keys, Identity Center for people, roles and OIDC for workloads, so there are no long lived keys to leak. Above that, SCPs in Organizations deny unused regions and stop anyone disabling CloudTrail or GuardDuty. Then detection: one multi region org trail, GuardDuty in every account, and high severity findings sent to on call through EventBridge. In my last project a leaked key was caught and disabled within ten minutes because of that alert.

The strong answer is layered and ends with a real outcome the interviewer can probe.

---

## 11. Try This Today

Run a 30 minute security review on your own free tier account.

- **Check root:** run `aws iam get-account-summary` and confirm root MFA is 1 and root keys are 0.
- **Find old keys:** generate the credential report and delete any access key not used in 90 days.
- **Turn on visibility:** create a multi region trail and enable GuardDuty; GuardDuty has a 30 day free trial per account and region.
- **Close SSH:** run the `describe-security-groups` filter above and remove any 0.0.0.0/0 rule on port 22.
- **Set a budget:** create a monthly AWS Budget with an email alert, so a surprise bill reaches you the same day.

---

## 12. Key Takeaways

- Under the shared responsibility model, identity, data, network rules and patches are your job.
- No long lived keys: Identity Center for people, IAM roles and OIDC for workloads, MFA and no keys for root.
- Organizations and SCPs put guardrails above every account that even administrators cannot cross.
- One multi region CloudTrail, GuardDuty everywhere and alerts to a human turn hours of damage into minutes.
- Encrypt by default, block public S3 access at the account level, keep secrets in Secrets Manager and require IMDSv2.
- Next up is **Networking Best Practices**, which covers VPC design, private subnets, endpoints and traffic control the way production teams run them.
