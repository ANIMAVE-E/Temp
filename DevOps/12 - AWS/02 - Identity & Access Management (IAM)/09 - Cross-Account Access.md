# Cross-Account Access

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cross-account-access

Charvi was the only cloud engineer at an insurtech startup in Pune that sold health policies through banks. The company had four AWS accounts: dev, staging, prod and a shared tooling account where Jenkins ran. Every one of the 14 engineers had a separate IAM user in each account, which meant 56 IAM users, 56 passwords and 38 long lived access keys. The Jenkins server held the prod keys in a plain text file.

Then a partner bank ran a security audit before renewing a ₹2.4 crore contract. The auditors found a prod access key that belonged to an engineer who had left five months earlier. It was still active. They also found that nobody could say who had changed a prod security group the previous week, because three people shared one IAM user for deployments. Charvi got three weeks to fix it, and the fix had a name: cross-account access with IAM roles.

![Map of this topic. A black header node, Cross-Account Access, points to six parts. Why many accounts, blast radius and billing. Switching accounts, CLI profiles. Two ways across, roles and resource policies. Vendors, External ID. Trust plus permissions, both sides agree. And interview questions, what they really ask.](../images/aws-cross-account-access/1796033004654-958717828.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cross-Account Access Means

> 💡 **In one line**
> 
> Cross-account access lets a person, service or vendor in one AWS account use resources in another account, usually by assuming an IAM role there for a short time, so nobody needs a separate user or permanent keys in every account.

Every AWS account is a hard security boundary. By default nothing in account A can touch anything in account B, even when the same company owns both. Cross-account access is how you open a small, controlled door in that boundary. The account that owns the door is the **trusting account**. The account whose people walk through it is the **trusted account**.

The trusting account decides who may come in and what they may do inside. The trusted account decides which of its own people may use the door at all. Both sides have to agree, and that idea confuses most beginners.

---

## 2. Why Companies Split Work Across Many Accounts

Small teams often start with one account for everything, and that breaks down fast. A typo in a dev script can delete a prod table, and one bill hides which team spent what. AWS itself recommends a multi account setup managed with AWS Organizations and AWS Control Tower.

| Reason | What a separate account gives you |
|---|---|
| Blast radius | A mistake or breach in dev cannot reach prod resources |
| Billing | Each account shows its own cost, so teams own their spend |
| Quotas | Service quotas such as EC2 vCPUs are counted per account and Region |
| Compliance | Prod can have stricter rules, logging and fewer people |
| Guardrails | Service control policies can apply different limits per account |

The catch is that people still need to work across these accounts. A deploy pipeline in tooling must update prod. A security team must read logs from every account. That is exactly where cross-account access comes in.

---

## 3. Two Ways Across: Roles and Resource Policies

There are two mechanisms, and good engineers know when to use each.

|  | IAM role (AssumeRole) | Resource based policy |
|---|---|---|
| How it works | Caller swaps to temporary credentials of a role in the other account | Resource owner lists the outside principal directly on the resource |
| Caller keeps own permissions? | No, it acts only as the role during the session | Yes, it keeps its own identity and permissions |
| Works for | Any AWS service and API | Services that support resource policies, such as S3, KMS, SQS, SNS, Lambda, ECR, Secrets Manager |
| Typical use | Deploys, admin work, consoles, vendors | Sharing one bucket, queue or key |
| Audit trail | CloudTrail shows the AssumeRole call and the session name | CloudTrail shows the original caller ARN |

![Decision flow. A black node asks: need something in another account? It leads to a yellow decision: one resource with a resource policy? If yes, for example S3, KMS or SQS, use a resource policy that names the other account. If no, for many services, a second yellow decision asks: is the caller a third party? If no, your own account, use an IAM role with a trust policy and AssumeRole. If yes, a vendor, use an IAM role with an External ID.](../images/aws-cross-account-access/1796033006440-503084196.png)

*Pick the mechanism by asking two questions.*

---

## 4. Setting Up the Role: Both Sides Must Agree

For a role, two policies in two accounts have to say yes. Here Charvi uses account `111111111111` for tooling and `222222222222` for prod.

![Flow in two rows. Top row: Charvi in the tooling account, then an identity policy that allows AssumeRole, then the STS call naming the prod role ARN, highlighted in yellow. Bottom row: the prod trust policy that trusts the tooling account, highlighted in yellow, then temporary keys valid for one hour, then a black node: acts in prod as ProdDeployRole.](../images/aws-cross-account-access/1796033005515-406689362.png)

*AssumeRole works only when the source account allows the call and the target role trusts the source.*

#### Side 1: the trust policy in prod

The trust policy is attached to the role and says who may assume it. Naming the account root means "any principal in 111111111111 that its own admins allow", and the condition forces MFA for those human sessions. The second statement lets the Jenkins role in tooling assume it without MFA, because a server cannot type a code.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::111111111111:root"
      },
      "Action": "sts:AssumeRole",
      "Condition": {
        "Bool": {
          "aws:MultiFactorAuthPresent": "true"
        }
      }
    },
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::111111111111:role/JenkinsRole"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
```

*trust.json: lives on ProdDeployRole in account 222222222222.*

```bash
aws iam create-role --role-name ProdDeployRole --assume-role-policy-document file://trust.json --max-session-duration 3600
aws iam put-role-policy --role-name ProdDeployRole --policy-name ecs-deploy --policy-document file://deploy.json
```

*Run with admin credentials in the prod account. The second command gives the role what it may do once assumed.*

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ecs:UpdateService",
        "ecs:DescribeServices",
        "ecs:RegisterTaskDefinition"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": "iam:PassRole",
      "Resource": "arn:aws:iam::222222222222:role/ecsTaskExecutionRole"
    }
  ]
}
```

*deploy.json: the permission policy. It only allows updating ECS services and passing one task role.*

#### Side 2: the identity policy in tooling

Inside the tooling account, an admin attaches this to the group or role that may deploy. Without it the request is denied in the source account before prod even sees it.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "sts:AssumeRole",
      "Resource": "arn:aws:iam::222222222222:role/ProdDeployRole"
    }
  ]
}
```

*Attached to the Deployers group and to JenkinsRole in account 111111111111.*

> **Note**
> 
> A trust policy that names an account root does not trust everyone in that account. It hands the decision to that account's admins, who grant sts:AssumeRole only to the right people. For extra safety, name a specific role ARN instead of root.

---

## 5. Switching Accounts from the CLI and Console

In the console, open the account menu at the top right, choose **Switch role**, and enter the account ID and role name. On the command line, a profile in `~/.aws/config` does the AssumeRole call for you and refreshes it when it expires.

```plaintext
[profile tooling]
region = ap-south-1

[profile prod-deploy]
role_arn = arn:aws:iam::222222222222:role/ProdDeployRole
source_profile = tooling
role_session_name = charvi
mfa_serial = arn:aws:iam::111111111111:mfa/charvi
region = ap-south-1
```

*~/.aws/config: prod-deploy borrows the tooling identity and assumes the prod role.*

```bash
aws sts get-caller-identity --profile prod-deploy
```

*The quickest way to see which account and role you are really using.*

```plaintext
{
  "UserId": "AROATK7EXAMPLE9XYZ12:charvi",
  "Account": "222222222222",
  "Arn": "arn:aws:sts::222222222222:assumed-role/ProdDeployRole/charvi"
}
```

The ARN starts with `arn:aws:sts` and contains `assumed-role`, which tells you this is a role session, not a user. The session name `charvi` shows up in every CloudTrail event, so the audit question "who changed the security group" finally has an answer. You can also call STS directly:

```bash
aws sts assume-role --role-arn arn:aws:iam::222222222222:role/ProdDeployRole --role-session-name charvi --serial-number arn:aws:iam::111111111111:mfa/charvi --token-code 482913 --profile tooling
```

```plaintext
{
  "Credentials": {
    "AccessKeyId": "ASIATK7EXAMPLE3QWE5",
    "SecretAccessKey": "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
    "SessionToken": "IQoJb3JpZ2luX2VjEXAMPLE...",
    "Expiration": "2026-11-30T10:42:17+00:00"
  },
  "AssumedRoleUser": {
    "AssumedRoleId": "AROATK7EXAMPLE9XYZ12:charvi",
    "Arn": "arn:aws:sts::222222222222:assumed-role/ProdDeployRole/charvi"
  }
}
```

*Shape of the response from AWS CLI v2; the keys here are shortened examples. Note the ASIA prefix, which marks temporary keys.*

---

## 6. Resource Policies and Vendors with an External ID

When the analytics account only needs to read one S3 bucket, a role is more ceremony than you need. A bucket policy can name the outside principal directly.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowAnalyticsAccountRead",
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::333333333333:role/ReportingRole"
      },
      "Action": [
        "s3:GetObject",
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::policyhub-claims-exports",
        "arn:aws:s3:::policyhub-claims-exports/*"
      ]
    }
  ]
}
```

*Bucket policy on policyhub-claims-exports in prod. ReportingRole in 333333333333 can read, and it also needs s3:GetObject in its own identity policy.*

Two details trip people up. If the objects are encrypted with a customer managed KMS key, the key policy must also allow the other account, or reads fail with AccessDenied. And to keep objects owned by the bucket owner, leave S3 Object Ownership on *Bucket owner enforced*, which is the default for new buckets.

#### Vendors and the confused deputy

Monitoring and cost tools often ask you to create a role their AWS account can assume. The risk: the vendor serves thousands of customers from one account. If another customer guesses or learns your role ARN, they could trick the vendor into reading your account. This is called the **confused deputy** problem. The fix is an **External ID**, a value the vendor generates per customer and you put in the trust policy.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::999999999999:root"
      },
      "Action": "sts:AssumeRole",
      "Condition": {
        "StringEquals": {
          "sts:ExternalId": "policyhub-7f3k92"
        }
      }
    }
  ]
}
```

*Trust policy for a vendor role. The vendor must send this exact External ID on every AssumeRole call.*

> 💡 **Why roles beat shared users**
> 
> With a role, nobody holds permanent keys for the target account. Credentials expire in an hour, every session carries a name, and removing access is one change in one place. With shared IAM users, every leaked or forgotten key is a door that never closes.

---

## 7. Charvi's Fix, Step by Step

Charvi rolled the change out in nine working days, one account at a time, dev first.

1. **Keep people in one place:** each engineer kept a single IAM user in tooling with MFA. Users in dev, staging and prod were scheduled for deletion.
2. **Create roles in each target account:** ReadOnlyRole for everyone, DeveloperRole in dev and staging, ProdDeployRole in prod.
3. **Write tight trust policies:** prod roles trusted only the tooling account, required MFA for people and named JenkinsRole as the one exception.
4. **Grant AssumeRole by group:** a Deployers group in tooling with four members could assume ProdDeployRole; everyone else got only ReadOnlyRole.
5. **Move Jenkins to a role:** the Jenkins EC2 instance got an instance profile that could assume ProdDeployRole. The text file with prod keys was deleted and the keys deactivated.
6. **Verify and clean up:** `aws sts get-caller-identity` from every profile, then the old users and all 38 access keys were removed.

At the follow up audit, prod had zero IAM users and zero access keys. Every change in CloudTrail showed a session name like `assumed-role/ProdDeployRole/charvi`. When the next engineer left, Charvi removed one user in one account and access to all four accounts ended at once. The bank renewed the contract.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: the trust policy alone is not enough; the caller's own account must also allow sts:AssumeRole.
- Reality: trusting an account root hands the choice to that account's admins, not to every user in it.
- Reality: a resource policy lets the caller keep its own identity, so it is simpler for sharing one bucket or key.
- Reality: an External ID is not a password; it exists to stop the confused deputy problem with vendors.

**❌ Cons**

- Myth: once prod trusts tooling, anyone in tooling can walk in.
- Myth: naming arn:aws:iam::111111111111:root means the root user is the only one allowed.
- Myth: cross-account always means creating a role.
- Myth: an External ID should be kept as secret as an access key.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Principal set to "*" in a trust policy | Anyone with any AWS account can assume the role | Name the exact account or role ARN |
| Creating IAM users in every account | Keys pile up and leavers keep access | One identity source, roles everywhere else |
| Forgetting the KMS key policy | S3 reads fail with AccessDenied across accounts | Allow the other account in the key policy too |
| Giving the role AdministratorAccess | A leaked session can do anything in prod | Grant only the actions the job needs |
| Vendor role without an External ID | Another customer of the vendor could reach your account | Require sts:ExternalId in the trust policy |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does one account access another? | AssumeRole with a trust policy, or a resource based policy on the resource |
| Which policies must allow AssumeRole? | Trust policy in the target and identity policy in the source |
| Role or bucket policy for sharing S3? | Bucket policy keeps caller identity; role suits many services |
| What is the confused deputy problem? | A vendor tricked into using its access for the wrong customer; External ID fixes it |
| How do you know which role you are using? | aws sts get-caller-identity shows account and assumed role ARN |

#### A weak answer and a strong one

> We create a user in the other account and share the keys with the team that needs access.

> I create a role in the target account with a trust policy naming the source account, require MFA, and give it only the actions it needs. In the source account I allow sts:AssumeRole on that role ARN for one group. People and pipelines switch with a CLI profile and get one hour credentials. For a single S3 bucket I use a bucket policy instead, and for vendors I require an External ID. At my last job this removed every IAM user from prod.

---

## 11. Try This Today

You can practise with two free AWS accounts, or inside one account by trusting your own account ID. Roles and STS calls cost nothing.

- **Create the role:** in the target account, make `LabReadOnly` with a trust policy naming the source account and attach the AWS managed `ReadOnlyAccess` policy.
- **Allow the caller:** in the source account, attach an identity policy that allows `sts:AssumeRole` on that role ARN.
- **Add a profile:** with `role_arn` and `source_profile` in `~/.aws/config`.
- **Prove it:** run `aws sts get-caller-identity --profile lab` and `aws s3 ls --profile lab`, then find the AssumeRole event in CloudTrail Event history.

---

## 12. Key Takeaways

- Each AWS account is a security boundary; cross-account access opens a narrow, controlled door.
- For roles, the trust policy in the target and the identity policy in the source must both allow the call.
- Resource based policies suit sharing one bucket, queue or key, and the caller keeps its own identity.
- Vendor roles should require an External ID to stop the confused deputy problem.
- aws sts get-caller-identity is the first command to run when access looks wrong.
- Next up is **Temporary Credentials**, which explains the short lived keys every AssumeRole call hands out and why they are safer than access keys.
