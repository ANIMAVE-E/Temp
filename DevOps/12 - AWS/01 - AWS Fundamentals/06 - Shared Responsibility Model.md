# Shared Responsibility Model

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-shared-responsibility-model

Esha was the only DevOps engineer at a diagnostic lab chain in Noida with 60 collection centres across Delhi NCR. Every blood test report became a PDF in an S3 bucket, and patients got a link on WhatsApp. One Tuesday evening a security researcher emailed the support address: about 42,000 patient reports could be opened by anyone who guessed the URL pattern, and the database server answered on port 5432 from the open internet.

The first reaction in the management meeting was simple: "We pay AWS every month. This is their security problem, so raise a complaint with them." Esha checked CloudTrail. In 2024 a developer had turned off Block Public Access on the bucket and added a policy allowing public reads, so the WhatsApp links would "just work". The database was a PostgreSQL install on EC2 with an operating system that had not been patched in 11 months. AWS had not broken anything. Every opening had been created inside the company's own account.

Esha had one night to close the holes and one morning to explain to the founders why this was the company's job. The explanation has a name: the AWS Shared Responsibility Model.

![Map of this topic. A black header node reads Shared Responsibility Model and points to six parts. Of vs in the cloud, where the line sits. Checking your side, S3, open ports and GuardDuty. AWS's side, buildings, hardware and hypervisor. Shared controls, patching, configuration and audits. The line moves, EC2, RDS, Lambda and S3. Interview questions, what they really ask.](../images/aws-shared-responsibility-model/1796033220854-269468395.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Model Actually Says

> 💡 **In one line**
> 
> The Shared Responsibility Model splits security between AWS and you: AWS is responsible for security *of* the cloud, meaning the facilities, hardware, network and virtualisation that run every service, and you are responsible for security *in* the cloud, meaning your data, identities, configuration and anything you install.

AWS publishes this model, and Azure and Google Cloud use the same idea with their own diagrams. It is not a legal footnote. It decides who gets the 2 AM call when something goes wrong.

A useful test: if fixing the problem needs a change inside your AWS account, such as a bucket policy, a security group, an IAM user or an OS patch on EC2, it is on your side of the line. If it needs someone to walk into a data centre or touch the hypervisor, it is on AWS's side.

---

## 2. AWS's Side: Security of the Cloud

- **Physical security:** guarded data centres, access control, CCTV, and secure destruction of old disks.
- **Hardware and infrastructure:** servers, storage, power, cooling and the global network between Regions and Availability Zones.
- **Virtualisation:** the Nitro hypervisor that keeps one customer's EC2 instance isolated from another's on the same host.
- **Managed service internals:** the servers and software behind services like S3, DynamoDB and Lambda, which you never log in to.

You cannot audit an AWS data centre yourself, so AWS proves its side with third party audits. **AWS Artifact**, a free self service portal in the console, lets you download reports such as SOC 2 and ISO 27001 certificates and the PCI DSS attestation. Auditors and compliance teams ask for these all the time.

---

## 3. Your Side: Security in the Cloud

- **Data:** what you store, whether it is encrypted, who can read it, and how long you keep it.
- **Identity and access:** IAM users, roles, policies, MFA on the root user, and access keys.
- **Network configuration:** VPC design, security groups, network ACLs and what is reachable from the internet.
- **Guest operating system:** on EC2, patching, hardening and the software you install.
- **Application code:** input validation, secrets handling and dependencies.

Laws see it the same way. Under India's Digital Personal Data Protection Act, the company that collects personal data, not its hosting provider, answers for protecting it. For Esha's lab, that meant the founders, not AWS.

---

## 4. The Line Moves With the Service

The split is not fixed. The more managed a service is, the more AWS takes on, which connects directly to IaaS and PaaS from the last topic.

| Task | EC2 (IaaS) | RDS (managed database) | Lambda (functions) | S3 (storage) |
|---|---|---|---|---|
| Physical hosts and hypervisor | AWS | AWS | AWS | AWS |
| OS patching | You | AWS | AWS | AWS |
| Database or runtime patching | You | AWS, in your maintenance window | AWS for managed runtimes | Not applicable |
| Network access rules | You, security groups | You, security groups | You, if attached to a VPC | You, bucket policies |
| Encryption settings | You, EBS encryption | You, choose at creation | You, environment variables and data | You, keys and policies |
| Users, roles, permissions | You | You, IAM and database users | You, execution role | You |
| Backups and retention | You, snapshots | You set retention, AWS runs them | You, for your data | You, versioning and replication |

![Stack of responsibility from top to bottom. Data, IAM and encryption choices, highlighted in yellow, always the customer. App code and configuration, always the customer. Guest OS and firewall rules, the customer on EC2 and AWS on RDS. At the bottom, in black, hypervisor, hardware and buildings, always AWS.](../images/aws-shared-responsibility-model/1796033222157-634209510.png)

*Only the middle layers move between you and AWS. The top always stays with you, and the bottom always stays with AWS.*

> **Note**
> 
> RDS still runs on servers with an operating system. You simply cannot log in to it, so AWS patches it. That is why moving Esha's PostgreSQL from EC2 to RDS removed an entire line from the to do list.

---

## 5. Hands On: Checking and Fixing Your Side

These are the commands Esha ran that night. Run them with an admin profile on a test account first. Outputs are from a test account in the Mumbai Region; IDs will differ.

#### Is the bucket public?

```bash
aws s3api get-bucket-policy-status --bucket esha-lab-reports
```

```plaintext
{
    "PolicyStatus": {
        "IsPublic": true
    }
}
```

#### Block public access for the whole account and remove the bad policy

```bash
aws s3control put-public-access-block \
  --account-id 123456789012 \
  --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

aws s3api delete-bucket-policy --bucket esha-lab-reports
```

*The account level setting overrides any single bucket, so one careless developer cannot open a bucket again. New buckets have had Block Public Access on by default since April 2023, but older buckets keep whatever was set.*

#### Share a report safely

```bash
aws s3 presign s3://esha-lab-reports/2026/11/R-88213.pdf --expires-in 86400
```

*A presigned URL gives time limited access to one object without making anything public. 86400 seconds is 24 hours.*

```plaintext
https://esha-lab-reports.s3.ap-south-1.amazonaws.com/2026/11/R-88213.pdf?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAEXAMPLE7Q3M%2F20261124%2Fap-south-1%2Fs3%2Faws4_request&X-Amz-Date=20261124T183012Z&X-Amz-Expires=86400&X-Amz-SignedHeaders=host&X-Amz-Signature=5f1c0d8e2b7a4c9631e0f7d2a8b5c3e1d9f6a2b4c7e0d3f8a1b6c9e2d5f8a3b7
```

#### Find and close open ports

```bash
aws ec2 describe-security-groups \
  --filters Name=ip-permission.cidr,Values=0.0.0.0/0 \
  --query 'SecurityGroups[].[GroupId,GroupName]' \
  --output table

aws ec2 revoke-security-group-ingress \
  --group-id sg-0a7c3e91d2b4f6058 \
  --protocol tcp --port 5432 --cidr 0.0.0.0/0
```

*List every security group with a rule open to the internet, then remove the PostgreSQL rule.*

```plaintext
---------------------------------------------
|          DescribeSecurityGroups           |
+-----------------------+-------------------+
|  sg-0a7c3e91d2b4f6058 |  reports-db       |
|  sg-04e6b2d81c9f7a315 |  public-alb       |
+-----------------------+-------------------+
```

The load balancer group is expected to be open on port 443. The database group is not, which is exactly what the researcher found.

#### Turn on threat detection

```bash
aws guardduty create-detector --enable --finding-publishing-frequency FIFTEEN_MINUTES
```

```plaintext
{
    "DetectorId": "6ac9f3b1e27d48a0b5c1d3e9f7a2b8c4"
}
```

#### Making the guard rails permanent

The next week Esha moved the same settings into Terraform, so they could not quietly drift back.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_s3_account_public_access_block" "account" {
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_kms_key" "reports" {
  description         = "Lab report encryption key"
  enable_key_rotation = true
}

resource "aws_s3_bucket" "reports" {
  bucket = "esha-lab-reports"
}

resource "aws_s3_bucket_versioning" "reports" {
  bucket = aws_s3_bucket.reports.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "reports" {
  bucket = aws_s3_bucket.reports.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.reports.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_guardduty_detector" "main" {
  enable                       = true
  finding_publishing_frequency = "FIFTEEN_MINUTES"
}
```

*Account wide public access block, a KMS key with rotation, versioning and default KMS encryption on the reports bucket, and GuardDuty.*

![Guard rails flow in two rows. Top row from left to right: a developer tries a public bucket policy, Block Public Access, highlighted in yellow, rejects it at account level, and reports are shared by a presigned URL valid for 24 hours. Second row: GuardDuty flags odd access, and the final black node reads team fixes it before data leaks.](../images/aws-shared-responsibility-model/1796033224249-964488752.png)

*Your side of the model works best as layers of guard rails, not as one setting.*

---

## 6. Shared Controls and Compliance

AWS groups controls into three kinds, and auditors use the same words.

| Kind of control | Meaning | Example |
|---|---|---|
| Inherited | You get it fully from AWS | Physical and environmental controls of the data centre |
| Shared | Both sides do part of it | Patching: AWS patches infrastructure, you patch your EC2 guests |
| Shared | Both sides do part of it | Configuration management and staff awareness training |
| Customer specific | Only you can do it | Routing and protecting data inside your own services |

> 💡 **Compliant infrastructure does not make a compliant app**
> 
> AWS being PCI DSS or ISO 27001 certified covers AWS's side only. Your own app on top still needs its own controls and its own audit. Inheriting a certificate is a head start, not a finish line.

---

## 7. Esha's Incident, Replayed Properly

1. **Contain:** account level Block Public Access on, the public bucket policy deleted, and port 5432 closed within 40 minutes.
2. **Investigate:** CloudTrail showed who changed the bucket and when, and S3 server access logs showed which reports had been downloaded from unknown IPs.
3. **Fix the design:** WhatsApp links switched to presigned URLs valid for 24 hours.
4. **Shrink your side:** PostgreSQL moved from EC2 to RDS in a private subnet, so AWS patched the OS and engine.
5. **Detect early:** GuardDuty and AWS Config rules for public buckets and open ports, with alerts to the on call channel.
6. **Write it down:** a one page responsibility table for every service the lab used, signed off by the founders.

The founders stopped asking AWS for an explanation. A month later an AWS Config rule flagged a new security group with port 22 open to the world within 15 minutes, and it was closed before anyone noticed it outside the team.

---

## 8. Common Myths

**✅ Pros**

- Reality: AWS secures the infrastructure; your data, access and configuration are your job.
- Reality: RDS and Lambda move OS patching to AWS, but you still own access, encryption choices and data.
- Reality: AWS certificates cover AWS's side; your app needs its own controls.
- Reality: most cloud data leaks come from customer misconfiguration, not provider breaches.

**❌ Cons**

- Myth: moving to AWS makes security AWS's problem.
- Myth: managed services mean you have no security work at all.
- Myth: AWS is ISO certified, so our app is ISO compliant too.
- Myth: cloud data leaks usually mean AWS was hacked.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Turning off Block Public Access to share files | Every object in the bucket becomes reachable | Use presigned URLs or CloudFront with origin access control |
| Opening database ports to 0.0.0.0/0 | Bots find and attack the port within hours | Allow only the app's security group |
| Never patching EC2 instances | Known vulnerabilities stay open for months | Use Systems Manager Patch Manager or a managed service |
| Using the root user daily | One leaked password owns the whole account | Enable root MFA and use IAM Identity Center users |
| Assuming the same split for every service | Gaps where nobody does the work | Write a responsibility table per service |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain the Shared Responsibility Model. | Security of the cloud vs in the cloud, with examples on each side |
| Who patches the OS on EC2 and on RDS? | You on EC2, AWS on RDS, and why the line moves |
| An S3 bucket leaked data. Whose fault? | Customer configuration; Block Public Access, policies, CloudTrail evidence |
| What are inherited and shared controls? | Physical controls inherited; patching and configuration shared |
| How do you prove AWS's side to an auditor? | AWS Artifact reports such as SOC 2 and PCI DSS |

#### A weak answer and a strong one

> AWS handles security of the cloud and we handle security in the cloud.

> AWS secures the facilities, hardware, network and hypervisor, and I secure everything I configure: data, IAM, security groups, encryption and, on EC2, the operating system. The line moves with the service, so on RDS AWS patches the OS and engine but I still own access and encryption. When we found a public S3 bucket at my last company, CloudTrail showed it was our own policy change, so we enabled account level Block Public Access and moved sharing to presigned URLs.

The weak answer repeats the slogan. The strong one shows the line moving between services and backs it with a real incident.

---

## 11. Try This Today

This exercise uses only free features and takes about 20 minutes. GuardDuty also has a 30 day free trial.

- **Check root:** in the IAM console, confirm the root user has MFA enabled.
- **Check S3:** open S3, choose **Block Public Access settings for this account** and turn on all four settings.
- **Check ports:** run the `describe-security-groups` command above and explain why each group is open to 0.0.0.0/0.
- **Get a report:** open AWS Artifact and download one compliance report, then read its scope section.
- **Write your table:** list three services you use and, for each, three tasks that are yours and three that are AWS's.

---

## 12. Key Takeaways

- AWS secures the cloud itself; you secure everything you put and configure in it.
- The line moves with the service: you patch EC2, AWS patches RDS and Lambda runtimes.
- Data, IAM and access rules are always yours, even on fully managed services.
- Account level Block Public Access, presigned URLs, tight security groups and GuardDuty cover the most common leaks.
- AWS Artifact proves AWS's side; your own app still needs its own controls.
- Next up is **AWS Global Infrastructure**, which shows how Regions, Availability Zones and edge locations are laid out and how they keep your workloads running.
