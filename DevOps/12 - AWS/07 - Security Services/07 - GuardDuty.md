# GuardDuty

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-guardduty

Vanya ran the platform team at a health tech startup in Hyderabad that stored lab reports for about 2 lakh patients. Everything lived in ap-south-1, and the team had switched on GuardDuty there a year earlier after an audit. Nobody had looked at it since, because it rarely said anything.

On a Monday morning the finance lead forwarded a billing alert: the month's AWS spend had jumped from ₹3.1 lakh to ₹10.5 lakh in four days. Vanya found 48 GPU instances running in us-east-1, a Region the company had never used, all mining cryptocurrency. An access key had been baked into a Docker image that a contractor pushed to a public Docker Hub repository. Someone found it in under an hour and used it from an IP address in another country.

The painful part came later. GuardDuty in Mumbai had seen nothing unusual, because the attacker never touched Mumbai. The detector that would have raised the alarm within minutes simply did not exist in us-east-1. This lesson is how Vanya set GuardDuty up properly.

![Map of this topic. A black header node, Amazon GuardDuty, points to six parts in a dashed box. What it is, managed threat detection. Auto response, EventBridge and Lambda. What it reads, CloudTrail, flow and DNS logs. Every account and Region, with a delegated admin. Reading a finding, its type and severity. And interview questions, what they really ask.](../images/aws-guardduty/1796033455634-349929176.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What GuardDuty Actually Is

> 💡 **In one line**
> 
> Amazon GuardDuty is a managed threat detection service that continuously analyses your AWS account activity, network traffic and DNS lookups using threat intelligence and machine learning, and reports suspicious behaviour such as stolen credentials, crypto mining or contact with known malicious servers as findings.

GuardDuty is a **detective** control, not a preventive one. It does not block traffic or stop an API call. It watches and tells you, quickly and with context, so you or your automation can act. That is why it is usually paired with EventBridge and Lambda.

It is also **regional**. A detector in ap-south-1 analyses activity in ap-south-1. Global IAM activity is visible everywhere, but an EC2 instance launched in us-east-1 is only seen by a detector in us-east-1. Vanya learned this the expensive way.

> GuardDuty is the security camera for your AWS account. A camera only helps in rooms where it is installed.

---

## 2. What GuardDuty Reads

You do not need to turn on CloudTrail or VPC Flow Logs yourself. GuardDuty reads its own independent copy of the foundational sources, and you add protection plans for deeper coverage.

| Source or plan | What it sees | Typical finding |
|---|---|---|
| CloudTrail management events | API calls and console logins | Keys used from an unusual country or a TOR exit node |
| VPC Flow Logs | Network connections of EC2 and other ENIs | Instance talking to a known command and control server |
| DNS query logs | Domains resolved through the Route 53 Resolver | Instance looking up crypto mining pool domains |
| S3 Protection | S3 data events | Unusual bulk reads or deletes from a new location |
| EKS Protection and Runtime Monitoring | EKS audit logs, OS level activity via an agent | Reverse shell or privilege escalation in a container |
| Malware Protection | EBS volumes of flagged EC2 instances, new S3 objects | Trojan found in an uploaded file |

![How GuardDuty works, from top to bottom. Three sources side by side: CloudTrail events with API calls and logins, VPC Flow Logs showing who talks to whom, and DNS query logs with domains looked up. Below them, protection plans for S3, EKS, Runtime and Malware. These feed GuardDuty, highlighted in yellow, which uses threat intelligence, machine learning and anomaly detection. GuardDuty produces findings with a type, severity and resource, also yellow. At the bottom, in black, findings go to the console, Security Hub, EventBridge and S3 export.](../images/aws-guardduty/1796033456558-93891372.png)

*GuardDuty never sits in the traffic path. It reads copies of the logs.*

On top of single findings, **Extended Threat Detection** is on by default and links related signals into attack sequence findings, such as compromised credentials followed by data access in S3. These carry a Critical severity.

---

## 3. Reading a Finding: Type and Severity

Every finding type follows one pattern: `ThreatPurpose:ResourceType/ThreatFamily.Mechanism!Artifact`. Once you can read it, the name alone tells you most of the story.

| Finding type | Means | Default severity |
|---|---|---|
| CryptoCurrency:EC2/BitcoinTool.B!DNS | Instance is resolving crypto mining domains | High |
| UnauthorizedAccess:IAMUser/InstanceCredentialExfiltration.OutsideAWS | Role credentials from an instance are used outside AWS | High |
| Recon:EC2/PortProbeUnprotectedPort | Someone is probing an open port on the instance | Low |
| Policy:IAMUser/RootCredentialUsage | The root user made API calls | Low |

Severity is a number from 1.0 to 10.0. Low is 1.0 to 3.9, Medium is 4.0 to 6.9, High is 7.0 to 8.9 and Critical is 9.0 to 10.0. A sensible starting rule: page someone for High and Critical, review Medium daily, and glance at Low weekly.

---

## 4. Turning It On with the CLI

Enable a detector in a Region and choose how often updates to existing findings are published. New findings are sent within about five minutes either way.

```bash
aws guardduty create-detector --region us-east-1 --enable \
  --finding-publishing-frequency FIFTEEN_MINUTES \
  --features '[{"Name":"S3_DATA_EVENTS","Status":"ENABLED"},{"Name":"EBS_MALWARE_PROTECTION","Status":"ENABLED"}]'
```

*The default frequency is SIX_HOURS. FIFTEEN_MINUTES makes repeated activity show up much faster.*

```plaintext
{
    "DetectorId": "4ec1a2b3c4d5e6f708192a3b4c5d6e7f"
}
```

#### List the findings that matter

```bash
DID=$(aws guardduty list-detectors --region us-east-1 --query 'DetectorIds[0]' --output text)
IDS=$(aws guardduty list-findings --region us-east-1 --detector-id "$DID" \
  --finding-criteria '{"Criterion":{"severity":{"Gte":7}}}' \
  --query 'FindingIds' --output text)
aws guardduty get-findings --region us-east-1 --detector-id "$DID" --finding-ids $IDS \
  --query 'Findings[].{Type:Type,Severity:Severity,Count:Service.Count}'
```

*`list-findings` returns IDs only, and `get-findings` returns details. The query trims the large JSON to three fields.*

Here is what Vanya would have seen in us-east-1 on day one of the attack. Your IDs and counts will differ.

```plaintext
[
    {
        "Type": "CryptoCurrency:EC2/BitcoinTool.B!DNS",
        "Severity": 8,
        "Count": 412
    },
    {
        "Type": "UnauthorizedAccess:EC2/TorClient",
        "Severity": 8,
        "Count": 37
    }
]
```

> **Note**
> 
> Findings stay for 90 days. Export them to an S3 bucket encrypted with a KMS key, or send them to Security Hub, if you need them longer for audits.

---

## 5. Responding Automatically: EventBridge and Lambda

Every finding is published to EventBridge in the same Region with source `aws.guardduty`. One rule can catch everything High or above.

```json
{
  "source": ["aws.guardduty"],
  "detail-type": ["GuardDuty Finding"],
  "detail": {
    "severity": [{ "numeric": [">=", 7] }]
  }
}
```

*Save as pattern.json and create the rule with `aws events put-rule --name guardduty-high --event-pattern file://pattern.json`.*

The rule targets an SNS topic for humans and a Lambda function that isolates a compromised instance by swapping its security groups for an empty isolation group.

```python
import os

import boto3

ec2 = boto3.client("ec2")
ISOLATION_SG = os.environ["ISOLATION_SG"]


def handler(event, context):
    detail = event["detail"]
    resource = detail["resource"]
    if resource.get("resourceType") != "Instance":
        return {"skipped": detail["type"]}
    instance_id = resource["instanceDetails"]["instanceId"]
    ec2.modify_instance_attribute(InstanceId=instance_id, Groups=[ISOLATION_SG])
    ec2.create_tags(
        Resources=[instance_id],
        Tags=[{"Key": "guardduty-finding", "Value": detail["id"]}],
    )
    return {"isolated": instance_id, "finding": detail["type"]}
```

*The function role needs `ec2:ModifyInstanceAttribute` and `ec2:CreateTags`. The instance keeps running so its disk and memory can still be examined.*

![Automatic response in two rows. First row: a High finding for crypto mining DNS, then an EventBridge rule matching severity 7 or more, in yellow, then a Lambda function that swaps the instance to an isolation security group. Second row: an SNS alert pages the on call engineer, then human follow up to rotate keys and take a snapshot, in yellow, then in black, the incident is contained in minutes, not days.](../images/aws-guardduty/1796033457311-972495999.png)

*Automation buys time. A human still finds the root cause.*

> 💡 **Isolate, do not terminate**
> 
> Terminating a compromised instance feels satisfying but destroys the evidence on its disk and in memory. Isolate it, snapshot its volumes, then investigate. Delete it only when you know how the attacker got in.

---

## 6. Every Account and Every Region

For a single account, this script switches GuardDuty on in every enabled Region and skips Regions that already have a detector.

```bash
#!/usr/bin/env bash
set -euo pipefail

for region in $(aws ec2 describe-regions --query 'Regions[].RegionName' --output text); do
  existing=$(aws guardduty list-detectors --region "$region" --query 'DetectorIds[0]' --output text)
  if [ "$existing" = "None" ]; then
    aws guardduty create-detector --region "$region" --enable \
      --finding-publishing-frequency FIFTEEN_MINUTES > /dev/null
    echo "$region: enabled"
  else
    echo "$region: already on ($existing)"
  fi
done
```

*Run it with an admin profile. `describe-regions` lists only Regions enabled for the account.*

With AWS Organizations, do it once from the top. The management account makes a security account the **delegated administrator** in each Region, and that account turns GuardDuty on for every existing and future member.

```bash
aws guardduty enable-organization-admin-account \
  --region us-east-1 --admin-account-id 222233334444

aws guardduty update-organization-configuration \
  --region us-east-1 --detector-id 4ec1a2b3c4d5e6f708192a3b4c5d6e7f \
  --auto-enable-organization-members ALL
```

*The first command runs in the management account, the second in the delegated admin account. Repeat both per Region.*

---

## 7. Vanya's Incident, Replayed Properly

Two months later a junior engineer leaked a key again, this time in a public GitHub gist. Here is how it went.

1. **Coverage:** GuardDuty ran in every enabled Region of all four accounts, managed from a security account.
2. **Detection:** within minutes of the first `RunInstances` call in us-west-2, GuardDuty raised an anomalous behaviour finding for the IAM user.
3. **Mining spotted:** the new instances started resolving mining pool domains, and a High `CryptoCurrency:EC2/BitcoinTool.B!DNS` finding followed.
4. **Automation:** the EventBridge rule isolated the instances and paged Vanya through SNS.
5. **Human response:** Vanya deactivated the key, snapshotted the volumes, then terminated the instances.
6. **Prevention:** the team added an SCP that denies unused Regions and moved CI to IAM roles instead of long lived keys.

Total extra spend was about ₹2,400 instead of ₹7.4 lakh, and the whole incident was closed before lunch.

---

## 8. Common Myths

**✅ Pros**

- Reality: GuardDuty only detects. You still need EventBridge, Lambda or people to respond.
- Reality: GuardDuty reads its own copy of the logs, so you do not have to enable flow logs first.
- Reality: a detector covers one Region, so attackers love the Regions you never use.
- Reality: it is priced on volume analysed, and a 30 day free trial shows your real cost first.

**❌ Cons**

- Myth: GuardDuty blocks attackers automatically.
- Myth: you must turn on VPC Flow Logs and CloudTrail before GuardDuty works.
- Myth: enabling it in your main Region protects the whole account.
- Myth: GuardDuty is too expensive for a small startup.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Enabling it in one Region only | Attacks in other Regions go unseen | Enable it in every Region, ideally through Organizations |
| Nobody watches findings | High findings sit for days | Route High and Critical to on call through EventBridge |
| Terminating compromised instances at once | Evidence is lost | Isolate and snapshot first |
| Archiving noisy findings by hand | The same noise returns tomorrow | Create a suppression rule with a filter |
| Keeping the six hour default | Repeat activity shows up late | Set FIFTEEN_MINUTES publishing |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does GuardDuty analyse? | CloudTrail events, VPC Flow Logs, DNS logs, plus protection plans |
| Does GuardDuty prevent attacks? | No, it detects; response is EventBridge, Lambda, SNS or people |
| How do you roll it out across 50 accounts? | Delegated admin per Region, auto enable for all members |
| How would you respond to a crypto mining finding? | Isolate, snapshot, find the leaked credential, rotate, prevent |
| GuardDuty vs Inspector? | GuardDuty spots active threats; Inspector finds vulnerabilities |

#### A weak answer and a strong one

> GuardDuty is an AWS security service that finds threats. We enabled it in our account.

> GuardDuty is a regional detective control that reads CloudTrail, VPC Flow Logs and DNS logs. We run it in every Region of every account through a delegated admin, send High findings through EventBridge to SNS and an isolation Lambda, and use suppression rules for known scanners. That setup caught a leaked key in us-west-2 within minutes.

The strong answer shows coverage, response and a real result, which is what interviewers want.

---

## 11. Try This Today

GuardDuty has a 30 day free trial per Region, so this exercise costs nothing if you turn it off afterwards.

- **Enable it:** run `aws guardduty create-detector --enable` in your home Region.
- **Create sample findings:** run `aws guardduty create-sample-findings --detector-id ID --finding-types CryptoCurrency:EC2/BitcoinTool.B!DNS` and read the finding in the console.
- **Wire an alert:** create the EventBridge rule from section 5 with an SNS email target and generate another sample finding.
- **Clean up:** run `aws guardduty delete-detector` if you do not want to keep it after the trial.

---

## 12. Key Takeaways

- GuardDuty is managed threat detection that reads CloudTrail, VPC Flow Logs and DNS logs without you enabling them.
- It detects but does not block, so pair it with EventBridge, Lambda and SNS.
- It is regional, so enable it in every Region and every account through a delegated admin.
- Finding names follow ThreatPurpose:ResourceType/ThreatFamily, with severity from Low to Critical.
- Isolate and snapshot compromised resources before terminating them.
- Next up is **Inspector**, which scans EC2, container images and Lambda for known software vulnerabilities before attackers can use them.
