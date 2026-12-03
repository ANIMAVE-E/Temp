# Trusted Advisor

*AWS › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-trusted-advisor

Yuvan ran DevOps for a direct to consumer ethnic wear brand in Jaipur. Before the Diwali sale the team scaled up hard: extra EC2 instances for a load test, new load balancers for a campaign microsite, and a pile of EBS volumes for database copies. The sale went well. Then the November AWS bill arrived at ₹4.9 lakh, up from ₹3.2 lakh four months earlier, and traffic was already back to normal.

The CFO asked a fair question: what are we paying for? Yuvan opened the EC2 console and saw 74 instances across three regions, many with names like `loadtest-7` and `temp-db-copy`. Checking each one by hand would take days. A senior engineer from another team pointed at a service the company had been paying for through its Business Support plan all along and never opened: AWS Trusted Advisor.

![Map of this topic. At the top is a black header node, Trusted Advisor, pointing to six parts. Six categories, cost, security and more. What you get, which depends on the support plan. Reading a check, OK, warning and error. Cost checks, idle and unused resources. Automation, the API and EventBridge. And interview questions, what they really ask.](../images/aws-trusted-advisor/1796033547633-861467483.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Trusted Advisor Actually Is

> 💡 **In one line**
> 
> AWS Trusted Advisor runs automated checks against your AWS account and flags resources and settings that waste money, weaken security, risk downtime, approach service quotas or break operational best practices, each with a recommended action.

Think of it as a health check that AWS runs for you. It looks at real usage data such as CPU, network traffic, attachments and permissions, compares it with AWS best practices, and gives each check a status. You do not install anything. You open the console, or you call its API.

Trusted Advisor does not change anything by itself. It tells you that 11 instances have been nearly idle for two weeks; you decide whether to stop them. That makes it safe to turn loose on any account, and it also means a report nobody acts on saves nothing.

> Trusted Advisor is the friend who reads your AWS bill and your security settings and says: these five things look wrong.

---

## 2. The Six Categories

Checks are grouped into categories that AWS calls pillars. Here is what each one looks for, with real check names.

| Category | What it looks for | Example checks |
|---|---|---|
| Cost optimization | Money spent on idle, unused or oversized resources | Low Utilization Amazon EC2 Instances, Unassociated Elastic IP Addresses |
| Security | Settings that expose data or accounts | MFA on Root Account, Security Groups - Specific Ports Unrestricted, Exposed Access Keys |
| Fault tolerance | Single points of failure and missing backups | Amazon EBS Snapshots, Amazon RDS Multi-AZ |
| Performance | Resources that may slow down under load | High Utilization Amazon EC2 Instances, CloudFront configuration checks |
| Service limits | Usage close to a service quota | Flags any quota above 80% usage, such as VPCs or Elastic IPs per region |
| Operational excellence | Missing logging, monitoring and hygiene | Checks fed by AWS Security Hub controls and logging settings |

Some checks are built by Trusted Advisor itself, and some are fed in from other services such as AWS Security Hub and AWS Compute Optimizer, so the list grows over time. Check names change occasionally, so treat the console as the source of truth.

---

## 3. What You Get Depends on Your Support Plan

This catches many beginners out. Every account gets Trusted Advisor, but not every check.

| Support level | Checks available | API and automation |
|---|---|---|
| Basic (free) and Developer | Service limit checks and a core set of security checks | Console only for checks |
| Business level and above | The full set across all six categories | Support API, Trusted Advisor API, EventBridge, organizational view |
| Enterprise level | Full set plus Trusted Advisor Priority, curated by the AWS account team | Same, with prioritised recommendations |

The core security checks on free accounts include S3 bucket permissions, open security group ports, IAM use, MFA on the root account and public EBS and RDS snapshots. AWS has been revising support plan names and contents, so check the current AWS Support plans page for exactly which plan unlocks what. Yuvan's company already paid for a Business level plan, so the full cost checks were waiting.

---

## 4. How Trusted Advisor Works

![How Trusted Advisor works, top to bottom. Your account's resources, usage and settings feed into Trusted Advisor checks, highlighted in yellow, which compare them with best practice. Each check gets a status: OK, warning or error. Results reach you three ways: the console and weekly email summary, the Support API for scripts and reports, and EventBridge alerts in us-east-1, highlighted in yellow. All three lead to an action, shown in black: stop, delete or lock down.](../images/aws-trusted-advisor/1796033548554-12310329.png)

*Trusted Advisor finds the problem. You, or your automation, take the action.*

- **Status:** green means no problem detected, yellow means investigation recommended, and red means action recommended. The API calls these ok, warning and error.
- **Refresh:** checks refresh on their own schedule. With a Business level plan you can also refresh a check from the console or API, with a short minimum wait between refreshes.
- **Notifications:** a weekly email summary can go to the billing, operations and security contacts on the account.
- **Organizational view:** with AWS Organizations, the management account can build a report across all member accounts.

---

## 5. Reading the Cost Checks

Each cost check uses clear criteria, and knowing them helps you judge whether a flag is real.

| Check | When it flags a resource | What Yuvan found |
|---|---|---|
| Low Utilization Amazon EC2 Instances | Daily CPU 10% or less and network I/O 5 MB or less on at least 4 of the last 14 days | 11 load test and leftover instances |
| Underutilized Amazon EBS Volumes | Unattached, or almost no IOPS over the last 7 days | 38 volumes from old database copies |
| Idle Load Balancers | No healthy targets or very few requests over the last week | 2 load balancers for the ended campaign |
| Unassociated Elastic IP Addresses | An Elastic IP not attached to a running instance | 6 addresses, each billed hourly |

> **Note**
> 
> Since February 2024 AWS charges for every public IPv4 address, attached or not, so the unassociated Elastic IP check is no longer small change. Six idle addresses cost about 22 US dollars a month for nothing.

---

## 6. Using the API From the Command Line

With a Business level plan, Trusted Advisor results are available through the AWS Support API. Its endpoint lives in `us-east-1`, whichever region your resources use. First, list the cost checks and their IDs:

```bash
aws support describe-trusted-advisor-checks \
  --language en \
  --region us-east-1 \
  --query "checks[?category=='cost_optimizing'].[id,name]" \
  --output text | head -4
```

*Each check has a fixed ID that you pass to the other commands.*

```plaintext
Qch7DwouX1	Low Utilization Amazon EC2 Instances
hjLMh88uM8	Idle Load Balancers
DAvU99Dc4C	Underutilized Amazon EBS Volumes
Z4AUBRNSmz	Unassociated Elastic IP Addresses
```

Then read one check's result. This one lists the idle Elastic IPs. The output is from Yuvan's account; your results will differ.

```bash
aws support describe-trusted-advisor-check-result \
  --check-id Z4AUBRNSmz \
  --language en \
  --region us-east-1 \
  --query 'result.{status:status,flagged:resourcesSummary.resourcesFlagged,items:flaggedResources[].metadata}'
```

```plaintext
{
    "status": "warning",
    "flagged": 6,
    "items": [
        ["ap-south-1", "13.200.41.12"],
        ["ap-south-1", "13.232.118.7"],
        ["ap-south-1", "65.0.92.201"],
        ["ap-south-1", "3.110.54.88"],
        ["us-east-1", "54.164.20.233"],
        ["eu-west-1", "34.247.11.96"]
    ]
}
```

Two of those addresses were in regions the team did not even use, left over from a quick experiment months earlier. AWS also offers a newer Trusted Advisor API, under the `aws trustedadvisor` CLI namespace, that returns recommendations with richer filters. Both work; the Support API is the one you will find in most existing scripts.

---

## 7. A Weekly Savings Report in Python

Yuvan wanted one number for the CFO every Monday. This boto3 script sums the estimated monthly savings across all cost checks that are flagged.

```python
import boto3

client = boto3.client("support", region_name="us-east-1")
checks = client.describe_trusted_advisor_checks(language="en")["checks"]
cost = {c["id"]: c["name"] for c in checks if c["category"] == "cost_optimizing"}
summaries = client.describe_trusted_advisor_check_summaries(checkIds=list(cost))["summaries"]

total = 0.0
for s in summaries:
    if s["status"] not in ("warning", "error"):
        continue
    saving = s.get("categorySpecificSummary", {}).get("costOptimizing", {}).get("estimatedMonthlySavings", 0.0)
    total += saving
    flagged = s["resourcesSummary"]["resourcesFlagged"]
    print(f"{cost[s['checkId']]:<40}{flagged:>5}   ${saving:>9,.2f}")
print(f"{'Estimated monthly savings':<45}   ${total:>9,.2f}")
```

*ta_savings.py. It only reads data, and it needs a role with support:Describe permissions.*

```plaintext
Low Utilization Amazon EC2 Instances       11   $ 1,182.40
Idle Load Balancers                         2   $    34.90
Underutilized Amazon EBS Volumes           38   $   301.12
Unassociated Elastic IP Addresses           6   $    21.90
Estimated monthly savings                       $ 1,540.32
```

About 1,540 US dollars a month, roughly ₹1.3 lakh. That matched the bill jump closely enough for the CFO to approve a clean up sprint the same day.

---

## 8. Alerts on Security Checks

Cost can wait a week. A leaked access key cannot. Trusted Advisor publishes check results to EventBridge in `us-east-1`, so Yuvan created a rule there that sends security warnings to the on call Slack channel:

```json
{
  "source": ["aws.trustedadvisor"],
  "detail-type": ["Trusted Advisor Check Item Refresh Notification"],
  "detail": {
    "status": ["WARN", "ERROR"],
    "check-name": [
      "Exposed Access Keys",
      "Security Groups - Specific Ports Unrestricted",
      "MFA on Root Account"
    ]
  }
}
```

*EventBridge event pattern. The rule must be created in us-east-1, where Trusted Advisor sends its events.*

> 💡 **Trusted Advisor is a starting point, not the whole job**
> 
> Trusted Advisor covers broad, common problems. It does not know that a quiet instance is a standby database that must stay up, and it does not replace AWS Config rules, Security Hub or a proper cost allocation setup with tags. Use it as the weekly sweep that catches the obvious, then go deeper with the dedicated services.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: Trusted Advisor only reports. Nothing is stopped or deleted until you act.
- Reality: free accounts get core security and service limit checks; the full set needs a paid plan.
- Reality: a flagged resource may be intentional, such as a warm standby. Always check with the owner.
- Reality: it complements Config, Security Hub and Cost Explorer instead of replacing them.

**❌ Cons**

- Myth: Trusted Advisor will shut down idle servers automatically.
- Myth: every AWS account gets every Trusted Advisor check for free.
- Myth: if a check is yellow, the resource is definitely waste.
- Myth: with Trusted Advisor you do not need any other governance tools.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting flagged EBS volumes straight away | A volume someone needed is gone for good | Take a snapshot, wait a week, then delete |
| Calling the Support API in ap-south-1 | Requests fail with an endpoint error | Use region us-east-1 for the Support API |
| Looking only at the console once | New waste builds up again within weeks | Automate a weekly report or EventBridge alerts |
| Ignoring service limit warnings | A scale out fails during a sale at 80% to 100% quota | Request quota increases before big events |
| Expecting full checks on a Basic plan | Cost checks look empty or locked | Check your support plan before planning around it |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Trusted Advisor? | Automated best practice checks across cost, security, fault tolerance, performance, quotas and operations |
| Which checks are free? | Service limit checks and core security checks; the full set needs a Business level plan or above |
| How do you automate it? | Support API from us-east-1, the Trusted Advisor API, EventBridge rules, weekly reports |
| Trusted Advisor vs AWS Config? | Broad periodic recommendations versus continuous rule based compliance with history |
| Would you auto delete what it flags? | No; verify with owners, snapshot first, and automate only safe, proven actions |

#### A weak answer and a strong one

> Trusted Advisor is an AWS tool that gives recommendations to save cost and improve security.

> Trusted Advisor runs automated checks in six categories: cost, security, fault tolerance, performance, service limits and operational excellence. Basic accounts get service limit and core security checks; the full set and the API need a Business level plan. I pull cost check summaries from the Support API in us-east-1 into a weekly report, and EventBridge sends security warnings like exposed access keys to Slack. Last quarter that report found idle load test servers and unattached volumes worth about ₹1.3 lakh a month, which we removed after owner review.

The strong answer covers categories, plan limits, automation and a real result with numbers, which is what interviewers remember.

---

## 11. Yuvan's Clean Up, Step by Step

![Yuvan's clean up process in two rows. First row, left to right: cost checks run against a ₹4.9 lakh bill. The flagged list, highlighted in yellow, shows 11 EC2 instances and 38 volumes. Owner review uses the Owner tag and Slack. Second row: snapshot, then delete, and stop idle servers, highlighted in yellow, which leads to the bill going down, shown in black, with about ₹1.3 lakh saved.](../images/aws-trusted-advisor/1796033549652-249802217.png)

*Find, confirm with owners, act safely, then measure the saving.*

1. **Export the flags:** run the savings script and share the list of flagged resources in Slack.
2. **Find owners:** match each resource to its Owner tag and give owners three working days to object.
3. **Act safely:** snapshot EBS volumes before deleting them, stop instances first, then terminate a week later.
4. **Release and remove:** release the 6 Elastic IPs and delete the 2 idle load balancers.
5. **Fix security flags:** close port 3389 that had been left open to 0.0.0.0/0 and enable MFA on the root user.
6. **Keep it clean:** schedule the script every Monday and keep the EventBridge rule for security checks.

The December bill came in at ₹3.6 lakh. The rest of the gap was real growth, and the CFO now gets one Monday message with a single savings number instead of a surprise at month end.

#### Try This Today

- **Open it:** in any AWS account, including a free tier one, open Trusted Advisor from the console search and look at the security and service limits checks.
- **Read one check:** open MFA on Root Account and Security Groups - Specific Ports Unrestricted. Note what each flags and why.
- **Fix something:** if your root user has no MFA, add it now. It is free and it is the most important fix in this lesson.
- **Set notifications:** in Trusted Advisor preferences, add your email for the weekly summary.

---

## 12. Key Takeaways

- Trusted Advisor runs automated best practice checks across six categories and gives each a green, yellow or red status.
- Basic accounts get service limit and core security checks; the full set and the API need a Business level plan or higher.
- Cost checks such as idle EC2, unattached EBS and unassociated Elastic IPs often pay for the support plan by themselves.
- Automate with the Support API in us-east-1, the Trusted Advisor API and EventBridge, and always confirm with owners before deleting.
- Next up is **SQS**, which shows how a managed message queue lets services hand off work reliably without waiting on each other.
