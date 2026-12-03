# Inspector

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-inspector

Aadhya was the only DevOps engineer at an edtech company in Pune that ran 140 EC2 instances and 60 container repositories in Amazon ECR. One Tuesday morning a bank that was about to sign a ₹1.2 crore contract sent a security questionnaire. One line stood out: "List every server affected by CVE-2024-6387 (the OpenSSH regreSSHion bug) and the date each one was patched." The answer was due on Friday.

Aadhya had no inventory of package versions. The plan was a shell loop that would SSH into every instance and run `ssh -V`. Twelve old instances had no SSH key anyone could find, nine were in an Auto Scaling group that had replaced them since morning, and container images were not even part of the list. After two days, the spreadsheet had 140 rows and nobody trusted it. Then a senior engineer on a call asked one question: "Why are you doing this by hand? Turn on Inspector."

![Map of this topic. A black header node, Amazon Inspector, points to six parts. What it is, a managed CVE scanner. Findings and scores, CVE, severity and fix. What it scans, EC2, ECR and Lambda. Acting on findings, EventBridge and patching. How a scan works, agent or snapshot. And interview questions, what they ask.](../images/aws-inspector/1796023153130-168968418.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Amazon Inspector Actually Is

> 💡 **In one line**
> 
> Amazon Inspector is an AWS managed vulnerability scanner that continuously checks your EC2 instances, ECR container images and Lambda functions for known software vulnerabilities (CVEs) and unintended network exposure, and reports each problem as a finding with a severity and a fix.

The important word is **continuously**. You do not schedule scans or install a scanner server. Once Inspector is turned on, it scans a resource when it appears, scans it again when its software changes, and scans everything again whenever a new CVE is added to its vulnerability database. If a bug is published at 3 PM, servers that were clean at noon can show a finding by evening without anyone touching them.

The service you use today is sometimes called Inspector v2. Its CLI namespace is `inspector2`. The original version, now called Inspector Classic, worked very differently with assessment templates and runs, and it is retired, so ignore old blog posts that talk about assessment targets.

> Inspector answers one question all day: which of my running things have a known hole, and how bad is it?

---

## 2. What Inspector Scans

Inspector covers several resource types. You turn each one on separately, so you only pay for what you use.

| Resource | How Inspector scans it | What it finds |
|---|---|---|
| EC2 instances | Through the SSM Agent, or agentless from an EBS snapshot in hybrid mode | Vulnerable OS and language packages, open network paths |
| ECR container images | When an image is pushed, then rescanned for a duration you choose | Vulnerable OS packages and app libraries inside the image |
| Lambda functions | When a function is deployed or updated | Vulnerable dependencies in the function and its layers |
| Lambda code | Code scanning, turned on separately | Code issues such as injection flaws and hardcoded secrets |
| Code repositories | Inspector code security with GitHub or GitLab | Issues in source code, dependencies and IaC files |
| EC2 CIS checks | On demand or scheduled CIS benchmark scans | OS settings that break CIS hardening rules |

When ECR **enhanced scanning** is turned on for a registry, the scanning engine behind it is Inspector. Basic scanning in ECR is a separate, simpler scan on push. If your team already uses enhanced scanning, you are already using Inspector.

---

## 3. How a Scan Works

![How Inspector scans. The top row holds three sources: EC2 instances, scanned through the SSM Agent or an EBS snapshot. ECR images, scanned on push and on rescans. Lambda functions, scanned for packages and code. All three point to Amazon Inspector, highlighted in yellow, which matches packages to CVE data. That produces findings with an Inspector score and a fix version, also in yellow. Findings flow to a black node: the console, Security Hub, EventBridge and SBOM export.](../images/aws-inspector/1796023153889-292135357.png)

*Inspector collects what software is installed, compares it with vulnerability data and produces findings.*

- **Agent based EC2 scanning:** the SSM Agent, already on most Amazon Linux and Ubuntu AMIs, collects a software inventory. The instance needs an IAM role such as `AmazonSSMManagedInstanceCore` and a route to the Systems Manager endpoints.
- **Agentless EC2 scanning:** in hybrid mode, Inspector takes an EBS snapshot of instances that are not managed by SSM, reads the package lists from it and then deletes the snapshot. It is slower than agent based scanning but covers the forgotten servers.
- **Image scanning:** Inspector reads the layers of an image pushed to ECR and lists the packages and libraries in it, such as apt packages, Python wheels, npm modules and Java JARs.
- **Network reachability:** for EC2, Inspector analyses security groups, route tables and internet gateways to report ports that are open to the internet, such as SSH on 0.0.0.0/0.

Every finding gets a severity (CRITICAL, HIGH, MEDIUM, LOW, INFORMATIONAL or UNTRIAGED) and an **Inspector score**. The score starts from the CVSS base score and is adjusted for your environment. For example, a network attack bug on a server with no internet path can score lower than its raw CVSS number.

---

## 4. Turning Inspector On With the CLI

For one account, a single command turns scanning on. In a real company you would do this from the security account as the delegated administrator, so every member account is covered.

```bash
aws inspector2 enable --resource-types EC2 ECR LAMBDA
aws inspector2 update-configuration --ec2-configuration scanMode=EC2_HYBRID
```

*The first line turns on EC2, ECR and Lambda scanning. The second switches EC2 to hybrid mode so instances without the SSM Agent are scanned agentlessly.*

The `enable` call returns the new status of each resource type. This output is trimmed; your account ID and fields will differ.

```plaintext
{
    "accounts": [
        {
            "accountId": "111122223333",
            "resourceStatus": {
                "ec2": "ENABLING",
                "ecr": "ENABLING",
                "lambda": "ENABLING",
                "lambdaCode": "DISABLED"
            },
            "status": "ENABLING"
        }
    ],
    "failedAccounts": []
}
```

#### Which resources are not being scanned?

Turning Inspector on is half the job. The coverage list tells you what it could not scan, and why.

```bash
aws inspector2 list-coverage \
  --filter-criteria '{"scanStatusCode":[{"comparison":"EQUALS","value":"INACTIVE"}]}' \
  --query 'coveredResources[].[resourceId,scanStatus.reason]' \
  --output text
```

```plaintext
i-0c7d9e1f2a3b4c5d6	UNMANAGED_EC2_INSTANCE
i-09f8e7d6c5b4a3921	UNSUPPORTED_OS
edtech/legacy-api	SCAN_ELIGIBILITY_EXPIRED
```

`UNMANAGED_EC2_INSTANCE` means SSM cannot see that instance. Fix the role or let hybrid mode cover it. `SCAN_ELIGIBILITY_EXPIRED` on an ECR repository means the image is older than the rescan duration, so Inspector stopped watching it.

---

## 5. Reading Findings

This is the command that would have saved Aadhya two days. It asks for every active finding for one CVE. The output below is from an account with a mix of Ubuntu 22.04 and Amazon Linux 2023 servers; your IDs and scores will differ.

```bash
aws inspector2 list-findings \
  --filter-criteria '{"vulnerabilityId":[{"comparison":"EQUALS","value":"CVE-2024-6387"}],"findingStatus":[{"comparison":"EQUALS","value":"ACTIVE"}]}' \
  --query 'findings[].[resources[0].id,severity,inspectorScore,fixAvailable]' \
  --output text
```

```plaintext
i-0a1b2c3d4e5f60718	HIGH	8.1	YES
i-0b2c3d4e5f6071829	HIGH	8.1	YES
i-0c3d4e5f607182930	HIGH	8.1	YES
i-0d4e5f60718293a41	MEDIUM	6.5	YES
```

Each finding also carries the package name, the installed version, the fixed version, whether a public exploit is known (`exploitAvailable`) and an EPSS score that estimates how likely the bug is to be exploited soon. The last instance scored lower because Inspector found no internet path to port 22.

#### Silencing noise without hiding risk

A **suppression rule** hides findings that match a filter, for example low severity findings on development servers. Suppressed findings are not deleted; they move to a separate status you can still review.

```bash
aws inspector2 create-filter \
  --name dev-low-severity \
  --action SUPPRESS \
  --filter-criteria '{"severity":[{"comparison":"EQUALS","value":"LOW"}],"resourceTags":[{"comparison":"EQUALS","key":"env","value":"dev"}]}'
```

#### A software bill of materials

Auditors increasingly ask for an SBOM, a full list of packages in each resource. Inspector exports one to S3 in CycloneDX or SPDX format.

```bash
aws inspector2 create-sbom-export \
  --report-format CYCLONEDX_1_4 \
  --s3-destination bucketName=edtech-security-reports,keyPrefix=sbom/,kmsKeyArn=arn:aws:kms:ap-south-1:111122223333:key/1a2b3c4d-5e6f-7a8b-9c0d-1e2f3a4b5c6d
```

> **Note**
> 
> Inspector writes reports only to an S3 bucket in the same Region, encrypted with a customer managed KMS key whose policy allows Inspector to use it. A wrong key policy is the most common reason an export fails.

---

## 6. Automating the Response

Findings in a console that nobody opens do not protect anything. Inspector sends every new or changed finding to Amazon EventBridge with the source `aws.inspector2`, so you can route serious findings to people and tools.

![Response flow in two rows. Top row: a new CVE, an OpenSSH bug. An automatic rescan with no button needed, highlighted in yellow. A HIGH finding on 14 hosts. Bottom row: an EventBridge rule matching HIGH and CRITICAL findings. Patch via Systems Manager with AWS-RunPatchBaseline, highlighted in yellow. The finding becomes CLOSED after the next scan, shown in black.](../images/aws-inspector/1796023154605-401580575.png)

*From a new CVE to a closed finding, with no spreadsheet in the middle.*

This Terraform turns on scanning and sends HIGH and CRITICAL findings to an SNS topic that your on call email or chat tool subscribes to.

```hcl
data "aws_caller_identity" "current" {}

resource "aws_inspector2_enabler" "this" {
  account_ids    = [data.aws_caller_identity.current.account_id]
  resource_types = ["EC2", "ECR", "LAMBDA"]
}

resource "aws_sns_topic" "security_alerts" {
  name = "security-alerts"
}

resource "aws_cloudwatch_event_rule" "inspector_high" {
  name = "inspector-high-findings"
  event_pattern = jsonencode({
    source        = ["aws.inspector2"]
    "detail-type" = ["Inspector2 Finding"]
    detail = {
      severity = ["HIGH", "CRITICAL"]
      status   = ["ACTIVE"]
    }
  })
}

resource "aws_cloudwatch_event_target" "to_sns" {
  rule      = aws_cloudwatch_event_rule.inspector_high.name
  target_id = "security-alerts"
  arn       = aws_sns_topic.security_alerts.arn
}
```

*EventBridge also needs permission to publish to the topic, through an SNS topic policy that allows events.amazonaws.com.*

Fixing EC2 findings is usually a patch run. Systems Manager can patch every instance with a given tag in one command, and Inspector closes the findings on its next scan once the fixed package is installed.

```bash
aws ssm send-command \
  --document-name "AWS-RunPatchBaseline" \
  --targets "Key=tag:app,Values=lms-web" \
  --parameters "Operation=Install,RebootOption=RebootIfNeeded" \
  --max-concurrency "25%" \
  --max-errors "1"
```

For container images, a fix means rebuilding the image on a patched base image and redeploying it. Patching a running container does nothing for the next pod that starts from the old image.

> 💡 **Where Inspector stops**
> 
> Inspector finds and scores problems. It does not patch servers, rebuild images or block deployments by itself. Those jobs belong to Systems Manager, your CI pipeline and your deployment rules, triggered by Inspector findings.

---

## 7. Aadhya's Audit, Replayed Properly

Here is how the same week goes with Inspector in place. The real work took one afternoon instead of three days.

1. **Turn it on:** enable EC2, ECR and Lambda scanning and set EC2 to hybrid mode.
2. **Check coverage:** `list-coverage` shows the 12 instances SSM could not see; hybrid mode scans them from snapshots.
3. **Answer the question:** filter findings by CVE-2024-6387 and get 14 affected instances and 3 images with old base layers.
4. **Patch:** run `AWS-RunPatchBaseline` by tag in batches of 25%, and rebuild the 3 images on a new base.
5. **Prove it:** after the next scan the findings show CLOSED, with dates the bank can read.
6. **Keep it working:** add the EventBridge rule so the next HIGH finding reaches the team the same day.

Aadhya sent the bank a findings report exported from Inspector instead of a hand made spreadsheet. The contract was signed the next week, and the same report now goes out every month.

---

## 8. Common Myths

**✅ Pros**

- Reality: Inspector rescans automatically when software changes and when new CVEs are added.
- Reality: hybrid mode scans instances without the SSM Agent by reading EBS snapshots.
- Reality: Inspector reports problems; Systems Manager and your pipeline fix them.
- Reality: a CVE in an image matters even if the container has been running for months.

**❌ Cons**

- Myth: you have to schedule Inspector scans every week.
- Myth: Inspector cannot see a server unless the SSM Agent is installed.
- Myth: turning on Inspector patches your servers for you.
- Myth: only images pushed recently need scanning.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Enabling Inspector in one account only | Other accounts in the organisation stay unscanned | Use a delegated administrator and auto enable for all members |
| Never checking coverage | Unmanaged instances quietly have no findings | Review list-coverage for INACTIVE resources every week |
| Short ECR rescan duration | Old images still in use stop being watched | Match the rescan duration to how long images really run |
| Suppressing by severity everywhere | Real production risk gets hidden | Scope suppression rules with tags like env=dev |
| Patching running containers | The next deployment brings the bug back | Rebuild the image on a patched base and redeploy |
| No EventBridge rule | Findings pile up in a console nobody opens | Route HIGH and CRITICAL findings to on call |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does Amazon Inspector do? | Continuous CVE and network exposure scanning of EC2, ECR and Lambda, with findings and scores |
| How does it scan EC2? | SSM Agent inventory, or agentless EBS snapshots in hybrid mode |
| Inspector vs GuardDuty? | Inspector finds weaknesses before an attack; GuardDuty detects suspicious activity happening now |
| What is the Inspector score? | CVSS adjusted for your environment, such as network reachability |
| How do you act on findings? | EventBridge rules, SNS or ticketing, Systems Manager patching, image rebuilds |
| How do you cover many accounts? | Delegated administrator through AWS Organizations with auto enable |

#### A weak answer and a strong one

> Inspector is an AWS service that scans servers for security issues and gives you a report.

> Inspector continuously scans EC2, ECR images and Lambda for known CVEs and open network paths. EC2 is scanned through the SSM Agent, or from EBS snapshots in hybrid mode. Findings carry an Inspector score that adjusts CVSS for reachability. I route HIGH and CRITICAL findings through EventBridge to on call and fix EC2 with Patch Manager. In my last project that helped me show an auditor which servers had an OpenSSH CVE and when each was closed.

The strong answer explains how scanning works, separates finding from fixing and ends with a real use. Expect a follow up on how Inspector differs from GuardDuty, so keep that one line ready.

---

## 11. Try This Today

New accounts get a 15 day free trial of Inspector, which is enough for this exercise. Plan about 45 minutes.

- **Launch:** a free tier Amazon Linux 2023 instance with an IAM role that includes `AmazonSSMManagedInstanceCore`.
- **Enable:** `aws inspector2 enable --resource-types EC2 ECR` in the same Region.
- **Push an old image:** pull `python:3.8-slim`, tag it and push it to a new ECR repository. Expect plenty of findings from an old base image.
- **Read:** run `list-findings` filtered by `CRITICAL` and `HIGH`, and note the fixed version for three of them.
- **Clean up:** disable Inspector with `aws inspector2 disable`, delete the repository and terminate the instance before the trial ends.

---

## 12. Key Takeaways

- Amazon Inspector continuously scans EC2, ECR images and Lambda functions for known CVEs and open network paths.
- EC2 is scanned through the SSM Agent, and hybrid mode covers unmanaged instances from EBS snapshots.
- Findings carry a severity, an Inspector score adjusted for your environment and the version that fixes them.
- Check coverage often, because a resource Inspector cannot scan shows no findings at all.
- Inspector reports; EventBridge, Systems Manager and your CI pipeline turn findings into fixes.
- Next up is **Macie**, which finds sensitive data such as card numbers and personal details sitting in your S3 buckets.
