# Control Tower

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-control-tower

Charvi joined the platform team of a digital lending company in Pune as its third DevOps engineer. In three years the company had grown from one AWS account to 14, each created by hand whenever a team asked. Nobody had the full picture. Some accounts had CloudTrail turned on, some did not. Two had root access keys that nobody could explain. The finance team paid for all of them on one bill and had stopped asking questions.

Then two things happened in the same month. A forgotten sandbox account ran up a bill of ₹4.2 lakh because someone had launched GPU instances in `us-east-1`, a Region the company never used, and left them running for 19 days. A week later the RBI audit team asked for one year of API logs from every account that touched customer data. Charvi needed six working days to collect logs from 11 accounts and had to admit that three accounts had no logs at all. The CTO asked a simple question: how do we make sure this never happens again, for every new account, without Charvi checking each one by hand?

![Map of this topic. A black header node labelled Control Tower points to six parts. The landing zone: Organizations, OUs and accounts. Controls: preventive, detective and proactive. Shared accounts: Log Archive and Audit. Account Factory: new accounts in minutes. AFT and drift: Terraform and repair. Interview questions: what they really ask.](../images/aws-control-tower/1796033569809-91593964.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS Control Tower Is

> 💡 **In one line**
> 
> AWS Control Tower is a managed service that sets up and governs a secure multi account AWS environment, called a landing zone, on top of AWS Organizations, and keeps every account inside it under the same logging, access and policy rules.

You already met **AWS Organizations**, which groups accounts into organizational units (OUs) and applies service control policies. Organizations gives you the building blocks. Control Tower is the opinionated blueprint that uses those blocks for you: it creates the OUs, the shared logging and audit accounts, the organization wide CloudTrail trail, the AWS Config setup and a single sign on portal, and then watches all of it for drift.

Control Tower does not replace Organizations, IAM or AWS Config. It orchestrates them. Every SCP it creates is a normal SCP, and every detective control is a normal AWS Config rule, so the familiar tools still work when you debug.

---

## 2. The Landing Zone and Its Accounts

When you set up Control Tower in the management account, it builds a landing zone in your chosen home Region. For an Indian company that is usually `ap-south-1` (Mumbai), with `ap-south-2` (Hyderabad) often added as a second governed Region.

![Landing zone structure from top to bottom. The management account, in black, runs Control Tower, Organizations and billing. Under it are three parts in one row: the Security OU, highlighted in yellow and created by Control Tower; IAM Identity Center, which gives one login for all accounts; and the Workloads OU for your application accounts. Under the Security OU sit the Log Archive and Audit accounts for central logs and security tooling. Under the Workloads OU sit prod, staging and dev accounts, which inherit controls from the OU.](../images/aws-control-tower/1796033572016-839864489.png)

*The management account stays almost empty. Real work happens in member accounts.*

- **Management account:** the account that owns the organization and pays the bill. Keep workloads out of it, because SCPs never apply to the management account.
- **Security OU:** created by Control Tower. It holds two shared accounts.
- **Log Archive account:** receives CloudTrail logs and AWS Config history from every governed account into one S3 bucket with a retention period you choose.
- **Audit account:** gets cross account roles so the security team can inspect any account, and receives notifications about compliance changes. Many teams also make it the delegated admin for GuardDuty and Security Hub.
- **IAM Identity Center:** optional but common. People log in once and pick the account and permission set they need, instead of holding IAM users in 14 accounts.
- **Additional OUs:** you create OUs like Workloads or Sandbox and register them so the baseline reaches every account inside.

---

## 3. Controls: Preventive, Detective and Proactive

A control (older docs and blog posts call them guardrails) is a rule applied to an OU and inherited by every account in it. Each control has a **behaviour** and a **guidance** level.

| Behaviour | How it is implemented | When it acts | Example |
|---|---|---|---|
| Preventive | Service control policies, and newer resource control policies | Blocks the API call before it happens | Disallow deleting the Log Archive bucket |
| Detective | AWS Config rules | Finds non compliant resources after they exist | Detect S3 buckets that allow public read |
| Proactive | CloudFormation Hooks | Checks resources in a template before CloudFormation creates them | Require encryption on new RDS instances |

Guidance tells you how strongly AWS suggests a control. **Mandatory** controls are always on and protect the landing zone itself, for example stopping member accounts from changing the CloudTrail trail. **Strongly recommended** controls are best practice, such as blocking root user access keys. **Elective** controls cover specific needs, such as denying certain services. One very popular setting is **Region deny**, which blocks most API calls outside your governed Regions. It would have stopped the ₹4.2 lakh GPU bill in Charvi's story.

> **Note**
> 
> Region deny exempts global services such as IAM, Organizations and parts of billing that only work from specific Regions. Read the exemption list before you turn it on, and test it on a sandbox OU first.

---

## 4. Working With Control Tower From the CLI

The console is fine for the first setup, but repeatable work belongs in the CLI or code. These commands run from the management account with an admin role. The outputs below are from a landing zone in `ap-south-1`; your ARNs, IDs and version will differ.

#### See the landing zone and its health

```bash
aws controltower list-landing-zones --region ap-south-1
aws controltower get-landing-zone \
  --landing-zone-identifier arn:aws:controltower:ap-south-1:111122223333:landingzone/1A2B3C4D5E6F7G8H \
  --query 'landingZone.{version:version,status:status,drift:driftStatus.status,latest:latestAvailableVersion}'
```

*`driftStatus` tells you whether someone changed the landing zone outside Control Tower.*

```plaintext
{
    "version": "3.3",
    "status": "ACTIVE",
    "drift": "IN_SYNC",
    "latest": "3.3"
}
```

#### Turn on a control for an OU

```bash
aws controltower enable-control \
  --control-identifier arn:aws:controltower:ap-south-1::control/AWS-GR_RESTRICT_ROOT_USER_ACCESS_KEYS \
  --target-identifier arn:aws:organizations::111122223333:ou/o-a1b2c3d4e5/ou-ab12-cd34ef56
```

*The control is applied to the whole Workloads OU, so every current and future account in it inherits the rule.*

```plaintext
{
    "arn": "arn:aws:controltower:ap-south-1:111122223333:enabledcontrol/MZ8Q2X6K1T9R4V7B",
    "operationIdentifier": "8f2d61c4-3b7e-4a90-b5d2-6c1e0f9a7b33"
}
```

```bash
aws controltower get-control-operation \
  --operation-identifier 8f2d61c4-3b7e-4a90-b5d2-6c1e0f9a7b33 \
  --query 'controlOperation.{type:operationType,status:status}'
```

*Enabling a control is asynchronous. Poll the operation until it finishes.*

```plaintext
{
    "type": "ENABLE_CONTROL",
    "status": "SUCCEEDED"
}
```

#### The landing zone manifest

Since landing zone version 3.0 you can create and update the landing zone through the `create-landing-zone` and `update-landing-zone` APIs with a JSON manifest. Keeping this file in Git makes the setup reviewable.

```json
{
  "governedRegions": [
    "ap-south-1",
    "ap-south-2"
  ],
  "organizationStructure": {
    "security": {
      "name": "Security"
    },
    "sandbox": {
      "name": "Sandbox"
    }
  },
  "centralizedLogging": {
    "accountId": "222233334444",
    "configurations": {
      "loggingBucket": {
        "retentionDays": 365
      },
      "accessLoggingBucket": {
        "retentionDays": 3650
      }
    },
    "enabled": true
  },
  "securityRoles": {
    "accountId": "333344445555"
  },
  "accessManagement": {
    "enabled": true
  }
}
```

*Two governed Regions, a Security and a Sandbox OU, one year of central logs, and IAM Identity Center turned on.*

---

## 5. Account Factory and Account Factory for Terraform

**Account Factory** is how new accounts enter the landing zone. In the console it appears as a product in AWS Service Catalog. You give an account name, an email address, an OU and an SSO user, and in roughly 20 to 30 minutes you get a new account that already has CloudTrail, Config, the standard roles and every control of its OU.

Teams that live in Git prefer **Account Factory for Terraform** (AFT), an AWS maintained Terraform module deployed once into a dedicated AFT management account. After that, a new account is a pull request.

![Account vending flow in two rows. First row: an account request is raised as a pull request in the AFT repo, then Account Factory, highlighted in yellow, creates the account in the right OU, then the baseline is applied with CloudTrail and Config. Second row: controls are inherited, highlighted in yellow, including SCPs, Config rules and hooks, and finally the account is ready, in black, and the team gets SSO access.](../images/aws-control-tower/1796033573739-962186838.png)

*From pull request to a governed account without anyone clicking through consoles.*

```hcl
module "payments_prod" {
  source = "./modules/aft-account-request"

  control_tower_parameters = {
    AccountEmail              = "aws-payments-prod@lendco.in"
    AccountName               = "payments-prod"
    ManagedOrganizationalUnit = "Workloads"
    SSOUserEmail              = "charvi@lendco.in"
    SSOUserFirstName          = "Charvi"
    SSOUserLastName           = "Kulkarni"
  }

  account_tags = {
    team        = "payments"
    environment = "prod"
    cost_center = "CC-104"
  }

  change_management_parameters = {
    change_requested_by = "Charvi Kulkarni"
    change_reason       = "Separate production account for the payments service"
  }

  custom_fields = {}

  account_customizations_name = "payments"
}
```

*One account request in the AFT repo. Merging it triggers the AFT pipelines that call Account Factory.*

`account_customizations_name` points to a folder of Terraform that runs inside the new account after it is created, for example a VPC with fixed CIDR ranges or a budget alarm. Global customizations run in every account, account customizations only in the accounts that name them.

---

## 6. Extra Policies With Customizations for Control Tower

Built in controls do not cover every company rule. **Customizations for Control Tower** (CfCT) is an AWS solution that deploys your own SCPs and CloudFormation stacks to OUs whenever accounts are added. Its config lives in a `manifest.yaml`.

```yaml
region: ap-south-1
version: 2021-03-15
resources:
  - name: deny-leave-organization
    description: Member accounts cannot leave the organization
    resource_file: policies/deny-leave-org.json
    deploy_method: scp
    deployment_targets:
      organizational_units:
        - Workloads
        - Sandbox
```

*`deploy_method: scp` attaches the policy file to both OUs. CfCT also supports `stack_set` for CloudFormation templates.*

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyLeaveOrg",
      "Effect": "Deny",
      "Action": "organizations:LeaveOrganization",
      "Resource": "*"
    }
  ]
}
```

*policies/deny-leave-org.json, a plain SCP.*

---

## 7. Drift and How to Repair It

Drift means someone changed something Control Tower manages without going through Control Tower. Common causes are editing or detaching a Control Tower SCP in the Organizations console, moving an account between OUs directly in Organizations, or deleting the AWSControlTowerExecution role inside a member account.

1. **Notice it:** the Control Tower dashboard shows a drift warning, and the Audit account receives a notification through SNS.
2. **Find the cause:** check CloudTrail in the Log Archive account for the API call that changed the SCP or moved the account.
3. **Landing zone drift:** use *Reset* in landing zone settings, or `aws controltower reset-landing-zone`, to put shared resources back.
4. **OU or account drift:** re-register the OU or update the account in Account Factory so the baseline is applied again.
5. **Prevent it:** make all OU moves and policy changes through Control Tower, AFT or CfCT, and limit who can use the management account.

> 💡 **The rule that saves you**
> 
> Treat the management account like a bank locker. Very few people, MFA on everything, no workloads, and every change through Control Tower or code. Most drift comes from someone being helpful in the wrong console.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: Control Tower uses normal SCPs and Config rules you can inspect and audit.
- Reality: an existing organization can be governed by registering OUs and enrolling accounts.
- Reality: it gives a strong baseline, and you still need GuardDuty, Security Hub and good IAM.
- Reality: you pay for what it creates, mainly AWS Config, CloudTrail and S3 storage.

**❌ Cons**

- Myth: Control Tower is a black box that hides how policies work.
- Myth: you need a brand new organization to use it.
- Myth: once Control Tower is on, the environment is fully secure.
- Myth: a landing zone is free to run at any scale.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running workloads in the management account | SCPs do not apply there, so controls protect nothing | Keep the management account for billing and governance only |
| Editing Control Tower SCPs directly | The landing zone drifts and updates can fail | Change controls through Control Tower and add custom SCPs with CfCT |
| Turning on Region deny without testing | Global services or a needed Region break for every team | Test on a Sandbox OU and check the exemption list first |
| Using personal emails for accounts | Root recovery is lost when that person leaves | Use team aliases such as aws-payments-prod@ for every account |
| Ignoring AWS Config cost | Busy accounts record many items and the bill grows | Review Config recording and costs per account each month |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Control Tower vs Organizations? | Organizations gives OUs and SCPs; Control Tower builds a governed landing zone with them and checks drift |
| Which accounts does a landing zone create? | Log Archive and Audit in the Security OU, plus the existing management account |
| Preventive vs detective vs proactive? | SCPs block, Config rules detect, CloudFormation Hooks check before creation |
| How do you vend accounts at scale? | Account Factory, or AFT with Git pull requests and customizations |
| What is drift and how do you fix it? | Out of band changes; reset the landing zone or re-register the OU |

#### A weak answer and a strong one

> Control Tower is an AWS service that gives you guardrails for your accounts so they are secure.

> Control Tower sets up a landing zone on top of Organizations: a Security OU with Log Archive and Audit accounts, an organization trail, AWS Config and Identity Center. Controls are SCPs, Config rules or CloudFormation Hooks applied per OU. We vend accounts with AFT, so a new account is a reviewed pull request, and Region deny stopped a costly mistake in a Region we never use.

---

## 10. Charvi's Landing Zone, Six Weeks Later

Charvi did not try to fix all 14 accounts in one weekend. Control Tower was set up in the management account with `ap-south-1` and `ap-south-2` as governed Regions. New Workloads and Sandbox OUs were registered, Region deny went on after a week of testing in Sandbox, and the old accounts were enrolled one OU at a time. Two accounts that nobody owned were closed.

When the RBI auditors came back, Charvi shared read access to one S3 bucket in the Log Archive account with 12 months of CloudTrail logs from every account. Twenty minutes instead of six days. New accounts now arrive through AFT pull requests in about 30 minutes, already locked to Indian Regions, with root access keys blocked and logging on from the first minute.

---

## 11. Try This Today

Setting up a real landing zone needs a management account and can create AWS Config charges, so practise safely.

- **Read the catalog:** in any account, open the Control Tower console and browse the Controls library. Filter by behaviour and note three preventive and three detective controls.
- **Draw your OUs:** sketch a landing zone for a company you know: which OUs, which accounts, which Regions to govern.
- **Write an account request:** copy the AFT example above, change it for a staging account and run `terraform fmt` on it.
- **If you have a spare organization:** set up Control Tower in a brand new test organization with one governed Region, enrol a sandbox account and turn on one elective control. Delete the landing zone and close accounts afterwards to stop Config charges.

---

## 12. Key Takeaways

- Control Tower builds and governs a landing zone on top of AWS Organizations.
- The Security OU holds Log Archive for central logs and Audit for security access.
- Controls are preventive (SCPs), detective (Config rules) or proactive (CloudFormation Hooks), applied per OU.
- Account Factory and AFT vend new accounts that are governed from the first minute.
- Make changes through Control Tower or code, never by hand in the Organizations console, or the landing zone drifts.
- Next up is **CloudHSM**, which gives you dedicated, single tenant hardware security modules for keys that only your team can use.
