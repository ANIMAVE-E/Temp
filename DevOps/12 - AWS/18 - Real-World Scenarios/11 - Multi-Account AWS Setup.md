# Multi-Account AWS Setup

*AWS › Real-World Scenarios*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-multi-account-aws-setup

Kartik was the only DevOps engineer at a logistics startup in Gurugram that tracked about 22,000 shipments a day. Everything lived in one AWS account: production, staging, the data team's experiments and a dozen forgotten test servers. There were 140 EC2 instances, and the monthly bill was close to ₹38 lakh. When the CFO asked how much the tracking product cost compared to the analytics work, nobody could answer.

Then came a Tuesday afternoon. A new intern wrote a cleanup script to terminate instances tagged `env=test`. Six production instances had been copied from a test AMI months earlier and still carried that tag. The script terminated them, the tracking API went down for 47 minutes, and delivery partners across North India could not update parcel status. The intern had done nothing unusual. The account simply gave everyone the power to touch everything.

This lesson shows how Kartik split one risky account into a proper multi-account setup in about four weeks, and why almost every serious AWS user ends up there.

![Map of this topic. At the top is a black header node, Multi-Account AWS Setup, pointing to a dashed box with six parts. Why one account fails, blast radius and bills, in yellow. Guardrails with SCPs, limits no one can bypass, in yellow. Organizations and OUs, the account tree. Single sign on with IAM Identity Center. Control Tower, a landing zone in hours. And interview questions, what they really ask, in grey.](../images/aws-multi-account-aws-setup/1796034153568-636487928.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Multi-Account Setup Means

> 💡 **In one line**
> 
> A multi-account AWS setup puts each workload and environment in its own AWS account, groups those accounts into organizational units under AWS Organizations, applies guardrails centrally with policies, and lets people sign in once through IAM Identity Center.

An AWS account is the strongest isolation boundary AWS gives you. IAM policies inside one account can be written carefully, but a single mistake in a policy, a leaked access key or a careless script still reaches everything in that account. A separate account means separate resources, separate quotas, separate bills and a separate blast radius.

AWS Organizations ties those accounts together. One **management account** owns the organization and pays the single consolidated bill. Member accounts sit inside **organizational units** (OUs), and policies attached to an OU apply to every account under it.

---

## 2. Why One Account Stops Working

| Problem | In one shared account | With separate accounts |
|---|---|---|
| Blast radius | A dev script can terminate prod | Dev credentials cannot even see prod |
| Cost tracking | Depends on perfect tagging | Each account is its own line on the bill |
| Service quotas | A load test eats prod's EC2 limit | Quotas are per account |
| Compliance audits | Auditors review everything | Scope the audit to prod accounts |
| Access control | Hundreds of complex IAM conditions | Simple rule: who can enter which account |

Accounts cost nothing to create. You pay only for what runs inside them, so splitting is a design decision, not a budget one.

---

## 3. Designing the Account Tree

Kartik followed the OU layout AWS recommends in its multi-account guidance and kept it small.

![Organization structure. At the top is the management account, in black, used only for billing and Organizations. It points to a dashed box of four organizational units. Security OU with the log archive and audit accounts, in yellow. Infrastructure OU with network and shared services accounts. Workloads OU with prod and nonprod accounts, in yellow. Sandbox OU for experiments with capped budgets.](../images/aws-multi-account-aws-setup/1796034154754-714047889.png)

*Four OUs and about nine accounts cover most growing companies.*

| Account | OU | What lives there |
|---|---|---|
| Management | Root | Organizations, billing, nothing else |
| Log Archive | Security | Organization CloudTrail and Config logs in locked S3 buckets |
| Audit | Security | Delegated admin for GuardDuty and Security Hub, read only access everywhere |
| Network | Infrastructure | Transit Gateway, shared VPCs, Route 53 zones |
| shipments-prod | Workloads/Prod | Tracking API, RDS, production data |
| shipments-dev | Workloads/NonProd | Development and staging |
| analytics-prod | Workloads/Prod | Data pipelines and warehouse |
| sandbox-per-team | Sandbox | Free experiments with an AWS Budgets alert |

> **Note**
> 
> Never run workloads in the management account. Service control policies do not apply to it, so it is the one account your guardrails cannot protect.

---

## 4. Building It With the CLI

Kartik first created the OUs and accounts with the AWS CLI from the management account, to understand each piece before automating. The IDs below are examples.

```bash
aws organizations list-roots --query 'Roots[0].Id' --output text
aws organizations create-organizational-unit --parent-id r-ab12 --name Workloads
```

*Find the root ID, then create an OU under it.*

```plaintext
r-ab12
{
    "OrganizationalUnit": {
        "Id": "ou-ab12-3kd9x7qp",
        "Arn": "arn:aws:organizations::111122223333:ou/o-7hq2m4zx1c/ou-ab12-3kd9x7qp",
        "Name": "Workloads"
    }
}
```

```bash
aws organizations create-account \
  --email aws+shipments-prod@example.com \
  --account-name shipments-prod
aws organizations describe-create-account-status \
  --create-account-request-id car-4f0d2b8e9a1c4e7b8d3f6a5c2b1e0d9f
```

*Each account needs a unique email. Creation is asynchronous, so you poll the status.*

```plaintext
{
    "CreateAccountStatus": {
        "Id": "car-4f0d2b8e9a1c4e7b8d3f6a5c2b1e0d9f",
        "AccountName": "shipments-prod",
        "State": "SUCCEEDED",
        "AccountId": "222233334444"
    }
}
```

A new account comes with a role called `OrganizationAccountAccessRole` that the management account can assume. Once single sign on works, keep that role for emergencies only.

---

## 5. Guardrails With Service Control Policies

A **service control policy** (SCP) sets the maximum permissions for every principal in the accounts it covers, including the account root user. It never grants anything; an action still needs an IAM allow. If an SCP denies it, no IAM policy in that account can bring it back.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyLeavingOrg",
      "Effect": "Deny",
      "Action": "organizations:LeaveOrganization",
      "Resource": "*"
    },
    {
      "Sid": "ProtectCloudTrail",
      "Effect": "Deny",
      "Action": [
        "cloudtrail:StopLogging",
        "cloudtrail:DeleteTrail",
        "cloudtrail:UpdateTrail"
      ],
      "Resource": "*"
    },
    {
      "Sid": "OnlyIndianRegions",
      "Effect": "Deny",
      "NotAction": [
        "iam:*",
        "organizations:*",
        "sts:*",
        "route53:*",
        "cloudfront:*",
        "support:*",
        "budgets:*",
        "ce:*"
      ],
      "Resource": "*",
      "Condition": {
        "StringNotEquals": {
          "aws:RequestedRegion": ["ap-south-1", "ap-south-2"]
        }
      }
    }
  ]
}
```

*baseline-guardrails.json: no leaving the organization, no turning off CloudTrail, and no resources outside Mumbai and Hyderabad. Global services are excluded through NotAction.*

```bash
aws organizations create-policy --type SERVICE_CONTROL_POLICY \
  --name baseline-guardrails --description "Org wide guardrails" \
  --content file://baseline-guardrails.json
aws organizations attach-policy --policy-id p-9xk2l7ab --target-id ou-ab12-3kd9x7qp
```

*Create the policy and attach it to the Workloads OU. Test new SCPs on the Sandbox OU first.*

The policy above is an example. Before attaching a region deny policy, check which global services your teams use, because a missing entry in `NotAction` can block them. AWS also offers **resource control policies**, which put similar central limits on resources such as S3 buckets and KMS keys.

---

## 6. One Login for Every Account

Creating IAM users in nine accounts would bring back the old mess. **IAM Identity Center** gives each engineer one login. Admins map groups to accounts through **permission sets**, and Identity Center creates matching roles in each account.

![Access flow from top to bottom. First row: the engineer signs in with aws sso login, then IAM Identity Center, in yellow, checks the group and permission set. Second row: a temporary role is assumed in the target account, then the SCP check, in yellow, applies the region, CloudTrail and leave organization rules. At the bottom, in black, the API call is allowed or denied with a reason.](../images/aws-multi-account-aws-setup/1796034155888-719624241.png)

*Every request passes both the permission set and the SCPs of the account it lands in.*

```plaintext
[sso-session company]
sso_start_url = https://d-9067a1b2c3.awsapps.com/start
sso_region = ap-south-1
sso_registration_scopes = sso:account:access

[profile shipments-prod]
sso_session = company
sso_account_id = 222233334444
sso_role_name = ReadOnlyAccess
region = ap-south-1

[profile shipments-dev]
sso_session = company
sso_account_id = 555566667777
sso_role_name = DeveloperAccess
region = ap-south-1
```

*~/.aws/config on Kartik's laptop: one sso-session, one profile per account and role.*

```bash
aws sso login --sso-session company
aws sts get-caller-identity --profile shipments-prod
```

*Log in once in the browser, then use any profile. Credentials are short lived.*

```plaintext
{
    "UserId": "AROAVHX3EXAMPLE7QK2M:kartik@example.com",
    "Account": "222233334444",
    "Arn": "arn:aws:sts::222233334444:assumed-role/AWSReservedSSO_ReadOnlyAccess_0a1b2c3d4e5f6a7b/kartik@example.com"
}
```

The role name starting with `AWSReservedSSO_` tells you the session came from Identity Center, and there are no long lived access keys on the laptop at all.

---

## 7. Control Tower: The Shortcut Most Teams Take

Doing all of this by hand works, but **AWS Control Tower** sets up a landing zone for you. It creates the Security OU with Log Archive and Audit accounts, an organization wide CloudTrail trail, AWS Config and, by default, IAM Identity Center. Its **controls** come in three kinds: preventive (SCPs and similar policies), detective (AWS Config rules) and proactive (CloudFormation hooks that check resources before they are created). New accounts come from **Account Factory** with the baseline already applied.

1. **Prepare:** pick a home region (Kartik used ap-south-1) and unique emails for the Log Archive and Audit accounts.
2. **Launch the landing zone:** from the Control Tower console in the management account; setup can take up to about an hour.
3. **Create OUs:** Infrastructure, Workloads with Prod and NonProd children, and Sandbox.
4. **Enable controls:** start with the strongly recommended ones, then add region deny.
5. **Vend accounts:** create shipments-prod and the others through Account Factory.
6. **Wire access:** map Identity Center groups to permission sets per account.
7. **Migrate:** move workloads gradually, starting with the least risky ones.

> 💡 **What changed**
> 
> The intern's script still exists and still runs. It now runs with DeveloperAccess in shipments-dev, where production instances simply do not exist. Kartik did not have to write a single clever IAM condition to make that safe.

---

## 8. Common Myths

**✅ Pros**

- Reality: accounts are free; you pay only for resources inside them.
- Reality: Identity Center gives one login and short lived credentials for all accounts.
- Reality: even a three person team benefits from separate prod, dev and log accounts.
- Reality: SCPs only limit; they never grant permissions on their own.

**❌ Cons**

- Myth: more accounts means a bigger AWS bill.
- Myth: engineers will juggle nine passwords and nine sets of keys.
- Myth: multi-account is only for large enterprises.
- Myth: attaching an SCP gives users access to services.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Workloads in the management account | SCPs do not protect it, and its admins control everything | Keep it for billing and Organizations only |
| Attaching new SCPs at the root first | One typo blocks every team at once | Test on Sandbox, then NonProd, then Prod |
| Personal emails for account roots | Access is lost when the person leaves | Use team aliases with MFA on every root user |
| IAM users in every account | Long lived keys spread and leak | Use IAM Identity Center permission sets |
| Too many OUs on day one | Policies become hard to reason about | Start with Security, Infrastructure, Workloads, Sandbox |
| Logs stored in the workload account | An attacker deletes the trail they left | Send logs to a locked Log Archive account |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use multiple AWS accounts? | Blast radius, quotas, billing clarity, simpler access and audit scope |
| What is an SCP and what can it not do? | Maximum permissions for an OU or account; it never grants and does not apply to the management account |
| What does Control Tower create? | Landing zone, Security OU with Log Archive and Audit, org trail, Config, controls, Account Factory |
| How do engineers access many accounts? | IAM Identity Center, permission sets, aws sso login, no IAM users |
| How would you design an OU structure? | Security, Infrastructure, Workloads split Prod and NonProd, Sandbox, policies per OU |

#### A weak answer and a strong one

> We use different accounts for dev and prod so things stay separate.

> We run AWS Organizations through Control Tower with four OUs. Prod and NonProd workloads sit in separate accounts, logs go to a locked Log Archive account, and an SCP blocks regions outside ap-south-1 and ap-south-2 and any CloudTrail changes. Engineers use Identity Center, so there are no IAM users. After a script terminated prod instances in our single account, this design made that class of mistake impossible.

The strong answer names the structure, the guardrails, the access model and the real incident that motivated it.

---

## 11. Try This Today

You can practise the core pieces at no cost in about 40 minutes, because Organizations, SCPs and Identity Center have no charge.

- **Enable:** AWS Organizations in a personal account you control, which becomes the management account.
- **Create:** a Sandbox OU and one member account with an email alias such as `you+sandbox@gmail.com`.
- **Attach:** an SCP to the Sandbox OU that denies `ec2:RunInstances` outside one region.
- **Test:** sign in to the member account and try to launch an instance in another region; read the explicit deny message.
- **Clean up:** remove the SCP, and close the member account if you no longer need it.

A month after the outage, Kartik's setup had nine accounts in four OUs. The CFO's question finally had an answer: the tracking product cost ₹24 lakh a month and analytics ₹9 lakh, with the rest in shared networking and logging. And the intern, now a full time hire, had a sandbox to break.

---

## 12. Key Takeaways

- An AWS account is the strongest isolation boundary, so split workloads and environments into accounts.
- AWS Organizations groups accounts into OUs and gives one consolidated bill.
- SCPs set maximum permissions, never grant, and do not apply to the management account.
- IAM Identity Center replaces IAM users with one login and short lived roles.
- Control Tower builds the landing zone, log archive, audit account and controls for you.
- Next up is **Security Best Practices**, which builds on this account structure with least privilege, encryption, detection and response across your AWS estate.
