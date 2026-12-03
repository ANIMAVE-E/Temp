# AWS Config

*AWS › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aws-config

Aadhya was a cloud engineer at a lending fintech in Bengaluru with four AWS accounts, 96 S3 buckets and about 230 security groups. Every year an external auditor checked the company for its ISO 27001 certificate. This year the auditor asked a simple question: can you prove that during the last six months no S3 bucket was public and no security group allowed SSH from the whole internet?

Nobody could. Three engineers spent four days writing scripts that listed buckets and security groups, pasting the output into a shared spreadsheet. The scripts showed only today's state, not the last six months. Worse, halfway through they found two public buckets and seven security groups with port 22 open to 0.0.0.0/0. The auditor wrote it up as a finding. Aadhya decided the next audit would be answered by a service, not a spreadsheet, and that service was AWS Config.

![Map of this topic. At the top is a black header node, AWS Config, pointing to six parts. What it records, configuration items. Turning it on, the recorder and delivery channel. Looking back, history and queries. Rules, managed and custom rules with their triggers. Auto remediation, SSM Automation fixes. And interview questions, what they really ask.](../images/aws-aws-config/1796033372838-993212451.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS Config Actually Is

> 💡 **In one line**
> 
> AWS Config records the configuration of your AWS resources every time it changes, keeps that history, and continuously checks each resource against rules you choose, marking it COMPLIANT or NON_COMPLIANT.

CloudTrail, from the previous topic, answers *who called which API*. AWS Config answers a different question: *what does this resource look like now, what did it look like last Tuesday, and does it follow our rules?* When a security group changes, CloudTrail logs the `AuthorizeSecurityGroupIngress` call. Config records the whole security group as it looks after the change and asks every relevant rule whether it is still acceptable.

The two work together. Each Config history entry links to the CloudTrail events that caused it, so you can go from "this bucket became public at 3:12 PM" to "this role did it from this IP" in two clicks.

> CloudTrail is the CCTV footage of who walked in. Config is the photo of every room, taken each time something moves.

---

## 2. The Building Blocks

Config has a small vocabulary. Learn these six words and the console, CLI and Terraform all make sense.

| Piece | What it is | Example |
|---|---|---|
| Configuration recorder | The switch that tells Config which resource types to record, continuously or daily | Record all supported types in ap-south-1 |
| Configuration item | One snapshot of one resource at one moment, with its relationships | sg-0f3c... after a rule was added |
| Delivery channel | Where Config sends snapshots and history files | An S3 bucket and an optional SNS topic |
| Config rule | A check that marks resources compliant or not | restricted-ssh, s3-bucket-public-read-prohibited |
| Conformance pack | A bundle of rules and remediations deployed together | A baseline pack for every account |
| Aggregator | A read only view across many accounts and regions | One dashboard for the whole organization |

Config is a regional service. You turn the recorder on in each region you use, or let AWS Organizations and AWS Control Tower do it for every account. Pricing is per configuration item recorded and per rule evaluation, roughly a few tenths of a US cent each, so check the AWS Config pricing page and avoid recording noisy resource types you do not need.

---

## 3. How a Change Becomes a Compliance Result

![How AWS Config processes a change, top to bottom. A resource changes, for example a bucket policy is edited. The configuration recorder notices the change and creates a configuration item, highlighted in yellow, which is a snapshot plus relationships. The configuration item goes three ways: to history and S3 for the timeline and snapshots, to Config rules highlighted in yellow which evaluate the new state, and to an aggregator that covers all accounts and regions. The rules produce a compliance result shown in black, COMPLIANT or NON_COMPLIANT.](../images/aws-aws-config/1796033374803-219907264.png)

*Every change becomes a configuration item, and every configuration item is checked by the rules in scope.*

- **Change triggered rules:** run whenever a resource in their scope changes. restricted-ssh works this way.
- **Periodic rules:** run every 1, 3, 6, 12 or 24 hours, for checks not tied to one resource, such as whether CloudTrail is enabled or the root user has MFA.
- **Detective and proactive:** most rules are detective and judge resources after they exist. Some managed rules also support proactive mode, so a pipeline can ask Config before creating a resource.

---

## 4. Turning Config On

Aadhya turned Config on with Terraform so every account and region got the same setup. This snippet is trimmed: the S3 bucket, SNS topic and service linked role are defined in the same module.

```hcl
resource "aws_config_configuration_recorder" "main" {
  name     = "default"
  role_arn = aws_iam_service_linked_role.config.arn

  recording_group {
    all_supported                 = true
    include_global_resource_types = true
  }

  recording_mode {
    recording_frequency = "CONTINUOUS"
  }
}

resource "aws_config_delivery_channel" "main" {
  name           = "default"
  s3_bucket_name = aws_s3_bucket.config.id
  sns_topic_arn  = aws_sns_topic.config.arn

  snapshot_delivery_properties {
    delivery_frequency = "TwentyFour_Hours"
  }

  depends_on = [aws_config_configuration_recorder.main]
}

resource "aws_config_configuration_recorder_status" "main" {
  name       = aws_config_configuration_recorder.main.name
  is_enabled = true
  depends_on = [aws_config_delivery_channel.main]
}
```

*Recorder, delivery channel and the status resource that actually starts recording. Record global types such as IAM in one region only, or you pay for duplicates.*

Check that it is recording. The output below is from an account in ap-south-1; your times will differ.

```bash
aws configservice describe-configuration-recorder-status --region ap-south-1
```

```plaintext
{
    "ConfigurationRecordersStatus": [
        {
            "name": "default",
            "lastStartTime": "2026-11-18T10:02:11.402000+05:30",
            "recording": true,
            "lastStatus": "SUCCESS",
            "lastStatusChangeTime": "2026-11-18T10:14:37.880000+05:30"
        }
    ]
}
```

> **Note**
> 
> Config records only from the moment you turn it on. It cannot show what a bucket looked like before that, which is exactly why Aadhya's team could not answer the auditor. Turn it on early, in every account, even before you write a single rule.

---

## 5. Writing and Reading Config Rules

AWS gives you hundreds of managed rules. You pass a source identifier and optional parameters. Here is a rule that requires two tags on EC2 instances and S3 buckets:

```json
{
  "ConfigRuleName": "required-tags",
  "Description": "EC2 instances and S3 buckets must carry CostCenter and Owner tags",
  "Scope": {
    "ComplianceResourceTypes": ["AWS::EC2::Instance", "AWS::S3::Bucket"]
  },
  "Source": {
    "Owner": "AWS",
    "SourceIdentifier": "REQUIRED_TAGS"
  },
  "InputParameters": "{\"tag1Key\":\"CostCenter\",\"tag2Key\":\"Owner\"}"
}
```

*Saved as required-tags.json. InputParameters is a JSON string inside JSON, which trips up many people.*

```bash
aws configservice put-config-rule --config-rule file://required-tags.json
aws configservice describe-compliance-by-config-rule \
  --config-rule-names restricted-ssh s3-bucket-public-read-prohibited encrypted-volumes
```

*Create the rule, then see the compliance summary for three rules.*

```plaintext
{
    "ComplianceByConfigRules": [
        {
            "ConfigRuleName": "encrypted-volumes",
            "Compliance": {
                "ComplianceType": "COMPLIANT"
            }
        },
        {
            "ConfigRuleName": "restricted-ssh",
            "Compliance": {
                "ComplianceType": "NON_COMPLIANT",
                "ComplianceContributorCount": {
                    "CappedCount": 7,
                    "CapExceeded": false
                }
            }
        },
        {
            "ConfigRuleName": "s3-bucket-public-read-prohibited",
            "Compliance": {
                "ComplianceType": "NON_COMPLIANT",
                "ComplianceContributorCount": {
                    "CappedCount": 2,
                    "CapExceeded": false
                }
            }
        }
    ]
}
```

Those numbers, 7 and 2, matched exactly what the spreadsheet had found, except Config found them within minutes of turning on. When no managed rule fits, you write a **custom rule**, either as a Lambda function or as a policy written in AWS CloudFormation Guard syntax.

---

## 6. Looking Back in Time

The auditor's real question was about the past. Config keeps a timeline for every recorded resource. This command lists every recorded version of one security group:

```bash
aws configservice get-resource-config-history \
  --resource-type AWS::EC2::SecurityGroup \
  --resource-id sg-0f3c9a1b7d2e45a10 \
  --query 'configurationItems[].[configurationItemCaptureTime,configurationItemStatus,configurationStateId]' \
  --output text
```

```plaintext
2026-11-21T15:12:40.318000+05:30	OK	1795254160318
2026-11-21T15:09:02.551000+05:30	OK	1795253942551
2026-11-18T10:14:37.880000+05:30	ResourceDiscovered	1794977077880
```

Three versions: discovered when recording started, changed at 3:09 PM, changed back at 3:12 PM. In the console the same timeline shows a diff of exactly what changed and a link to the CloudTrail event behind each change.

For questions across all resources, use **advanced queries**, a SQL like language over the current state:

```bash
aws configservice select-resource-config \
  --expression "SELECT resourceType, COUNT(*) WHERE resourceType LIKE 'AWS::EC2::%' GROUP BY resourceType"
```

```plaintext
{
    "Results": [
        "{\"COUNT(*)\":230,\"resourceType\":\"AWS::EC2::SecurityGroup\"}",
        "{\"COUNT(*)\":61,\"resourceType\":\"AWS::EC2::Instance\"}",
        "{\"COUNT(*)\":74,\"resourceType\":\"AWS::EC2::Volume\"}"
    ],
    "QueryInfo": {
        "SelectFields": [
            { "Name": "resourceType" },
            { "Name": "COUNT(*)" }
        ]
    }
}
```

---

## 7. Fixing Problems Automatically

Finding an open SSH port is good. Closing it before anyone notices is better. Config can attach a **remediation** to a rule, which runs a Systems Manager Automation document against each non compliant resource.

```json
[
  {
    "ConfigRuleName": "restricted-ssh",
    "TargetType": "SSM_DOCUMENT",
    "TargetId": "AWS-DisableIncomingSSHOnPort22",
    "Parameters": {
      "AutomationAssumeRole": {
        "StaticValue": { "Values": ["arn:aws:iam::412398765432:role/config-remediation"] }
      },
      "SecurityGroupIds": {
        "ResourceValue": { "Value": "RESOURCE_ID" }
      }
    },
    "Automatic": true,
    "MaximumAutomaticAttempts": 3,
    "RetryAttemptSeconds": 60
  }
]
```

*Saved as remediation.json and applied with aws configservice put-remediation-configurations --remediation-configurations file://remediation.json. RESOURCE_ID passes the failing security group's ID.*

![Automatic remediation in two rows. First row, left to right: someone opens SSH, port 22 to the world. The restricted-ssh rule marks it NON_COMPLIANT, highlighted in yellow. Remediation runs an SSM Automation document, highlighted in yellow. Second row: the rule is removed and port 22 is closed, then the resource is re-evaluated and shown as COMPLIANT again, in black.](../images/aws-aws-config/1796033376189-165578117.png)

*A risky change is undone in about a minute, without anyone being paged.*

> 💡 **Start with manual remediation**
> 
> Automatic fixes can surprise people. A developer who opens port 22 for a five minute test and sees it vanish will be confused, and a badly scoped remediation can break production. Aadhya ran remediations in manual mode for two weeks, reviewed every finding, told the teams, and only then switched restricted-ssh to automatic.

---

## 8. Conformance Packs and Aggregators

Four accounts times several regions means many rules to keep in sync. A **conformance pack** is a template that deploys a set of rules as one unit. It uses the same syntax as a CloudFormation template:

```yaml
Resources:
  RestrictedSsh:
    Type: AWS::Config::ConfigRule
    Properties:
      ConfigRuleName: restricted-ssh
      Source:
        Owner: AWS
        SourceIdentifier: INCOMING_SSH_DISABLED
  S3PublicReadProhibited:
    Type: AWS::Config::ConfigRule
    Properties:
      ConfigRuleName: s3-bucket-public-read-prohibited
      Source:
        Owner: AWS
        SourceIdentifier: S3_BUCKET_PUBLIC_READ_PROHIBITED
  EncryptedVolumes:
    Type: AWS::Config::ConfigRule
    Properties:
      ConfigRuleName: encrypted-volumes
      Scope:
        ComplianceResourceTypes:
          - AWS::EC2::Volume
      Source:
        Owner: AWS
        SourceIdentifier: ENCRYPTED_VOLUMES
```

*lending-baseline.yaml, deployed to every account with aws configservice put-organization-conformance-pack from the management or delegated administrator account.*

AWS also publishes sample conformance packs, for example operational best practices for CIS AWS Foundations, PCI DSS and NIST frameworks, which make a good starting point. An **organization aggregator** then pulls compliance from every account and region into one view, so Aadhya could answer audit questions from one screen.

---

## 9. Myths, Mistakes and Interviews

#### Common myths

**✅ Pros**

- Reality: Config only records from the day the recorder is turned on, so start early.
- Reality: Config detects and can remediate, but it does not block an API call. Use SCPs or IAM to block.
- Reality: Config and CloudTrail answer different questions and are used together.
- Reality: with sensible resource types and rules, Config costs far less than a failed audit.

**❌ Cons**

- Myth: Config can show history from before it was enabled.
- Myth: a Config rule stops people from creating a public bucket.
- Myth: if you have CloudTrail, you do not need Config.
- Myth: Config is too expensive for small teams.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Recording global IAM types in every region | Duplicate items and a higher bill | Record global types in one home region only |
| Turning on automatic remediation on day one | Teams see changes vanish and production can break | Run manual mode first, then automate proven fixes |
| Enabling Config in only the main region | A resource in another region is never checked | Enable it in every region you use, ideally via Organizations |
| Treating rules as blocking controls | Bad changes still happen and stay for minutes | Pair Config with SCPs and S3 Block Public Access |
| Recording very noisy resource types | Thousands of items a day and surprise costs | Exclude types you never audit, or use daily recording |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Config vs CloudTrail? | Resource state and history versus API call log; Config links to CloudTrail events |
| What is a configuration item? | A point in time snapshot of one resource with its attributes and relationships |
| How do rules get triggered? | Configuration change triggers versus periodic schedules |
| How do you fix issues automatically? | Remediation with SSM Automation documents, manual first, then automatic |
| How do you manage many accounts? | Organization conformance packs, aggregators, delegated administrator |

#### A weak answer and a strong one

> AWS Config is used for compliance. It checks if resources are compliant.

> AWS Config records a configuration item every time a resource changes, so I get a full timeline per resource, linked to the CloudTrail events that caused each change. Managed and custom rules mark resources compliant or not, either on change or on a schedule. We deploy a baseline as an organization conformance pack, view everything in one aggregator, and auto remediate a few proven rules like restricted-ssh with SSM Automation. Config detects; for prevention we still use SCPs and Block Public Access.

The strong answer explains the mechanism, scales it across accounts, and knows where Config stops, which is the follow up most interviewers ask.

---

## 11. Aadhya's Fix, Step by Step

1. **Record everywhere:** enable the recorder in every account and region through Terraform, with global types in ap-south-1 only.
2. **Deploy a baseline:** one organization conformance pack with restricted-ssh, s3-bucket-public-read-prohibited, encrypted-volumes and required-tags.
3. **See it all:** create an organization aggregator in the security tooling account.
4. **Fix the backlog:** close the 7 open SSH rules and make the 2 public buckets private, with owners agreeing each change.
5. **Automate carefully:** run remediation in manual mode for two weeks, then make restricted-ssh automatic.
6. **Alert:** route compliance change events through EventBridge to the security Slack channel.

Six months later the auditor asked the same question. Aadhya opened the aggregator, filtered by the two rules, exported the compliance timeline and the remediation history, and sent it in about 20 minutes. There was no finding this time, and nobody touched a spreadsheet.

#### Try This Today

- **Turn it on:** in a free tier account, open AWS Config, use 1 click setup in one region, and record a few resource types such as security groups and S3 buckets.
- **Add two rules:** add the managed rules restricted-ssh and s3-bucket-public-read-prohibited.
- **Break and watch:** create a test security group allowing port 22 from 0.0.0.0/0 and watch it turn NON_COMPLIANT. Open its timeline and find the linked CloudTrail event.
- **Clean up:** delete the test group, the rules, and stop the recorder so you are not charged for ongoing recording.

---

## 12. Key Takeaways

- AWS Config records a configuration item every time a resource changes and keeps a timeline per resource.
- Rules mark resources COMPLIANT or NON_COMPLIANT, triggered by changes or on a schedule.
- Config only knows history from when the recorder started, so enable it early in every account and region.
- Remediation with SSM Automation can fix problems automatically; start in manual mode.
- Conformance packs and aggregators make Config work across a whole AWS organization.
- Next up is **X-Ray**, which traces a single request across your services so you can see exactly where time and errors come from.
