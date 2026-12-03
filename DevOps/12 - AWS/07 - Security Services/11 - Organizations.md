# Organizations

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-organizations

Kartik joined a logistics SaaS company in Gurugram as its first dedicated DevOps engineer. In four years the company had grown to 120 people and nine AWS accounts. Each one had been opened by a different team lead, with a different company credit card, and two of the root email addresses belonged to people who had already left.

Every month the finance team spent two full days matching nine separate AWS invoices to cost centres. Then a forgotten GPU instance in an old data science account ran in us-west-2 for three weeks and added ₹2.9 lakh to the bill. A week later an enterprise customer's auditor asked a simple question: "Show us that nobody in production can switch off CloudTrail." In nine unconnected accounts, Kartik could not prove it.

The CTO gave Kartik one quarter to bring order. The tool for the job was already free and built into AWS.

![Map of this topic. A black header node, AWS Organizations, points to six parts in a dashed box. What it is, many accounts in one organization. Service control policies, guardrails for accounts. Root, OUs and accounts, the account tree. Other policy types such as RCP, tag and backup policies. Consolidated billing, one bill with shared discounts. And interview questions, what they really ask.](../images/aws-organizations/1796033663353-116517541.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS Organizations Actually Is

> 💡 **In one line**
> 
> AWS Organizations lets you group many AWS accounts under one management account, arrange them in a tree of organizational units, pay for all of them on one consolidated bill, and apply central policies such as service control policies that set the maximum permissions any account can use.

Modern AWS setups use **many accounts on purpose**. An account is the strongest isolation boundary AWS offers: separate IAM, separate quotas, separate blast radius. Production in its own account means a mistake in a dev account cannot delete a production database. Organizations is what makes many accounts manageable instead of chaotic.

Organizations itself has no extra charge. You pay only for the resources inside the accounts.

> One account per environment per team is normal. Nine unconnected accounts with nine credit cards is not.

---

## 2. The Building Blocks: Root, OUs and Accounts

| Part | What it is | Example ID |
|---|---|---|
| Organization | The whole container | o-a1b2c3d4e5 |
| Management account | Creates the org, pays the bill, cannot be restricted by SCPs | 111122223333 |
| Root | Top of the tree; policies here apply to every account | r-ab12 |
| Organizational unit (OU) | A folder of accounts, nested up to five levels under the root | ou-ab12-5k7q9m2x |
| Member account | A normal AWS account that belongs to the org | 444455556666 |

![The account tree from top to bottom. A black management account handles billing and org admin and points to the root, r-ab12, highlighted in yellow, where SCPs start. Under the root, three OUs side by side: the Security OU with log archive and audit accounts, the Workloads OU with prod and staging, and the Sandbox OU with one account per engineer. At the bottom, in yellow, policies inherit downward from root to OU to account.](../images/aws-organizations/1796033664347-181606945.png)

*Design OUs around the policies they need, not around the org chart.*

A common starting layout is a **Security** OU for log archive and audit accounts, a **Workloads** OU split into Prod and NonProd, and a **Sandbox** OU with loose rules and a strict budget. Keep the management account empty of workloads. It exists to run the organization.

---

## 3. Consolidated Billing

Every organization gets one bill paid by the management account, with a line per member account in Cost Explorer.

- **One invoice:** finance matches one bill instead of nine, and can split it by account or cost allocation tag.
- **Shared volume tiers:** usage such as S3 storage and data transfer is added up across accounts, so you reach cheaper tiers sooner.
- **Shared commitments:** Savings Plans and Reserved Instances bought in one account can cover matching usage in others. You can turn sharing off per account.

---

## 4. Building the Structure with the CLI

Organizations is a global service with its endpoint in us-east-1. These commands run in the management account.

```bash
aws organizations create-organization --feature-set ALL
aws organizations list-roots --query 'Roots[].{Id:Id,Policies:PolicyTypes}'
```

*`ALL` enables every feature, including SCPs. The older consolidated billing only mode cannot use policies.*

```plaintext
[
    {
        "Id": "r-ab12",
        "Policies": [
            {
                "Type": "SERVICE_CONTROL_POLICY",
                "Status": "ENABLED"
            }
        ]
    }
]
```

#### Create OUs, bring in accounts

```bash
aws organizations create-organizational-unit --parent-id r-ab12 --name Workloads

aws organizations create-account \
  --email aws-prod@example.com \
  --account-name logistics-prod

aws organizations invite-account-to-organization \
  --target Id=444455556666,Type=ACCOUNT
```

*`create-account` makes a new account. `invite-account-to-organization` brings in an existing one, which must accept the handshake.*

```plaintext
{
    "OrganizationalUnit": {
        "Id": "ou-ab12-5k7q9m2x",
        "Arn": "arn:aws:organizations::111122223333:ou/o-a1b2c3d4e5/ou-ab12-5k7q9m2x",
        "Name": "Workloads"
    }
}
{
    "CreateAccountStatus": {
        "Id": "car-7f3e9a1b2c4d4e6f8a0b1c2d3e4f5a6b",
        "AccountName": "logistics-prod",
        "State": "IN_PROGRESS",
        "RequestedTimestamp": "2026-11-30T10:42:17.311000+05:30"
    }
}
```

Account creation is asynchronous. Check it with `describe-create-account-status`, then use `move-account` to place it in the right OU. A new account created this way gets a role called `OrganizationAccountAccessRole` that admins in the management account can assume.

---

## 5. Service Control Policies: Guardrails

An **SCP** sets the maximum permissions for every IAM user and role in the accounts it applies to, including the account root user. It never grants anything. A request must be allowed by every SCP on the path from root to account and by IAM.

![How a request is evaluated, from top to bottom. An API request, RunInstances in us-west-2, first meets the question do SCPs allow it, checked at the root, every OU and the account, in yellow. If no, it is denied even for account admins, in grey. If yes, the next question is does IAM allow it through identity and resource policies, in yellow. If no, it is denied because no permission was granted, in grey. If yes, it is allowed, in black, because both layers agree.](../images/aws-organizations/1796033665565-747171825.png)

*SCPs set the ceiling. IAM decides what happens under it.*

Here is the SCP Kartik attached to the Workloads OU. It blocks every Region except Mumbai and Hyderabad, leaves global services alone, allows a break glass role, and stops anyone switching off security tools.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyOutsideIndiaRegions",
      "Effect": "Deny",
      "NotAction": [
        "iam:*",
        "organizations:*",
        "sts:*",
        "route53:*",
        "cloudfront:*",
        "shield:*",
        "support:*",
        "budgets:*",
        "ce:*"
      ],
      "Resource": "*",
      "Condition": {
        "StringNotEquals": {
          "aws:RequestedRegion": ["ap-south-1", "ap-south-2"]
        },
        "ArnNotLike": {
          "aws:PrincipalARN": "arn:aws:iam::*:role/BreakGlassAdmin"
        }
      }
    },
    {
      "Sid": "ProtectGuardrails",
      "Effect": "Deny",
      "Action": [
        "organizations:LeaveOrganization",
        "cloudtrail:StopLogging",
        "cloudtrail:DeleteTrail",
        "guardduty:DeleteDetector"
      ],
      "Resource": "*"
    }
  ]
}
```

*`NotAction` exempts global services whose calls go through us-east-1. Without it, IAM and CloudFront would break.*

```bash
aws organizations create-policy \
  --name DenyOutsideIndia \
  --type SERVICE_CONTROL_POLICY \
  --description "Mumbai and Hyderabad only, protect security tools" \
  --content file://deny-regions.json

aws organizations attach-policy \
  --policy-id p-9xk2m7qa \
  --target-id ou-ab12-5k7q9m2x
```

The same setup in Terraform, which is how most teams keep it reviewed:

```hcl
data "aws_organizations_organization" "this" {}

resource "aws_organizations_organizational_unit" "workloads" {
  name      = "Workloads"
  parent_id = data.aws_organizations_organization.this.roots[0].id
}

resource "aws_organizations_policy" "deny_regions" {
  name    = "DenyOutsideIndia"
  type    = "SERVICE_CONTROL_POLICY"
  content = file("${path.module}/deny-regions.json")
}

resource "aws_organizations_policy_attachment" "workloads" {
  policy_id = aws_organizations_policy.deny_regions.id
  target_id = aws_organizations_organizational_unit.workloads.id
}
```

> 💡 **The rule that surprises people**
> 
> SCPs do not apply to the management account at all, and they do not restrict service linked roles. That is one more reason to keep workloads out of the management account: nothing can fence it in.

---

## 6. Other Policy Types and Trusted Services

| Policy type | What it controls |
|---|---|
| Service control policies (SCPs) | Maximum permissions for principals in member accounts |
| Resource control policies (RCPs) | Maximum permissions on resources such as S3 buckets and KMS keys, even for outside callers |
| Declarative policies | Account wide settings for services such as EC2, for example blocking public AMI sharing |
| Tag policies | Allowed tag keys and values, such as CostCentre |
| Backup policies | AWS Backup plans applied across accounts |
| AI services opt out policies | Whether AWS AI services may use your content to improve those services |

Organizations also lets security services work across all accounts. You enable **trusted access** for a service, then register a **delegated administrator** account, so GuardDuty, Security Hub, IAM Identity Center and others are run from a security account instead of the management account.

> **Note**
> 
> IAM can now manage root access centrally for member accounts. You can remove root passwords and keys from member accounts and perform the rare root only tasks from the management account.

---

## 7. Kartik's Organization, Replayed Properly

1. **Create the org** in a fresh, empty management account with all features enabled.
2. **Invite** the nine existing accounts and move each into Security, Workloads or Sandbox.
3. **Fix ownership:** change every root email to a shared team alias and enable centralised root access.
4. **Attach the SCP** to Workloads and a stricter one to Sandbox, testing on one account first.
5. **Delegate** GuardDuty and Security Hub to the security account.
6. **Show the auditor** the attached SCP and a denied `StopLogging` call in CloudTrail.

Billing reconciliation dropped from two days to an hour. When a data scientist later tried to launch GPUs in us-west-2, the call failed with an explicit deny in a service control policy. The auditor signed off in one meeting.

---

## 8. Common Myths

**✅ Pros**

- Reality: an SCP only limits. Users still need IAM policies that allow the action.
- Reality: SCPs never affect the management account, so keep it nearly empty.
- Reality: Organizations is free; only usage inside the accounts costs money.
- Reality: more accounts with good guardrails is safer than one shared account.

**❌ Cons**

- Myth: attaching an Allow SCP gives users permissions.
- Myth: an SCP on the root also locks down the management account.
- Myth: Organizations is a paid enterprise feature.
- Myth: many accounts are harder to secure than one big account.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running workloads in the management account | SCPs cannot restrict them | Keep it for billing and org admin only |
| Attaching a new SCP to the root first | One typo can lock out every account | Test on a sandbox OU, then widen |
| Region deny without NotAction for global services | IAM, CloudFront and support calls break | Exempt global services and add a break glass role |
| Removing the default FullAWSAccess SCP | Everything is implicitly denied | Keep it and add Deny statements |
| Root emails tied to one person | Account recovery fails when they leave | Use a monitored team alias |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use multiple AWS accounts? | Isolation, blast radius, separate quotas and billing |
| What is an SCP and what can it not do? | A permission ceiling; it grants nothing and skips the management account |
| SCP vs RCP? | SCP limits principals; RCP limits resources, including access by outside callers |
| How would you stop teams using unapproved Regions? | Deny SCP on aws:RequestedRegion with NotAction for global services |
| What does consolidated billing give you? | One bill, shared volume tiers, shared Savings Plans and RIs |

#### A weak answer and a strong one

> Organizations is used to manage many AWS accounts together and SCPs give permissions to accounts.

> Organizations groups accounts into OUs under one management account with consolidated billing. SCPs set the maximum permissions in member accounts; they grant nothing and do not apply to the management account. We put a Region deny SCP on our Workloads OU and delegated GuardDuty to a security account, which ended a ₹2.9 lakh surprise in an unused Region.

The weak answer contains a classic error: SCPs do not give permissions. Interviewers listen for exactly that.

---

## 11. Try This Today

Organizations is free, so this costs nothing as long as you launch no resources.

- **Create an org:** from a personal account run `aws organizations create-organization --feature-set ALL`.
- **Add a sandbox:** create a Sandbox OU and a member account with a plus address such as `you+sandbox@gmail.com`, then move it into the OU.
- **Attach a guardrail:** attach the Region deny SCP from section 5 to the Sandbox OU.
- **Test it:** assume `OrganizationAccountAccessRole` in the sandbox and run `aws ec2 describe-instances --region us-west-2`, then the same command with `--region ap-south-1`.

The first call fails with an error like the one below, while the Mumbai call works. Your account ID and session name will differ.

```plaintext
An error occurred (UnauthorizedOperation) when calling the DescribeInstances operation: You are not authorized to perform this operation. User: arn:aws:sts::444455556666:assumed-role/OrganizationAccountAccessRole/lab is not authorized to perform: ec2:DescribeInstances with an explicit deny in a service control policy
```

The words *explicit deny in a service control policy* are the fastest clue when a call fails in an organization. Check the SCPs on the account's OU path before you touch IAM.

---

## 12. Key Takeaways

- Organizations groups accounts under a management account, in OUs under a root, at no extra charge.
- Consolidated billing gives one bill, shared volume tiers and shared Savings Plans.
- SCPs set a permission ceiling for member accounts; they never grant access and skip the management account.
- RCPs, declarative, tag and backup policies extend central control beyond IAM principals.
- Test new SCPs on a sandbox OU and keep workloads out of the management account.
- Next up is **Control Tower**, which builds a ready made multi account landing zone on top of Organizations with guardrails and account vending.
