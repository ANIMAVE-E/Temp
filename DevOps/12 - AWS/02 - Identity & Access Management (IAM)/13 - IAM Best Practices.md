# IAM Best Practices

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iam-best-practices

Aadhya joined a healthtech startup in Chennai as its first DevOps engineer. The company sold clinic appointment software, and in Aadhya's second week a large hospital chain sent a 120 question security questionnaire. The contract was worth ₹1.8 crore a year, and the answers were due in three weeks. About a third of the questions were about who could access the AWS account and how.

Aadhya spent the first evening just looking. The root user had an active access key created four years earlier. There were 47 IAM users, and 12 of them belonged to people who had left. Nineteen access keys were over a year old, nine users had `AdministratorAccess` attached directly, and a deploy key sat in plain text inside a GitHub repository. Nothing had gone wrong yet, which is exactly why nobody had noticed. This lesson is the checklist Aadhya used to fix it.

![Map of this topic. A black header node, IAM Best Practices, points to six parts. Lock away root, with MFA and no access keys. Humans, using Identity Center and MFA. Workloads, using roles and never stored keys. Clean up old users and keys. Guardrails, with SCPs and policy checks. And interview questions, what they really ask.](../images/aws-iam-best-practices/1796032758668-525649647.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What IAM Best Practices Are

> 💡 **In one line**
> 
> IAM best practices are a short set of habits, such as protecting root, using temporary credentials for people and workloads, granting least privilege and removing what is unused, that keep an AWS account safe as it grows.

None of these practices is clever. Their value comes from doing all of them, every time, from the first day. IAM problems rarely break anything on the day they are created. A shared login or a forgotten key sits quietly for months and becomes an incident only when someone finds it. Here is the checklist, roughly in the order Aadhya worked through it.

| Practice | Why it matters | How to check |
|---|---|---|
| Protect the root user | Root can do everything, including closing the account | get-account-summary: AccountMFAEnabled and AccountAccessKeysPresent |
| Federate humans with temporary credentials | No long term passwords or keys to leak | IAM Identity Center users and permission sets |
| Require MFA for every human | A leaked password alone is not enough | Credential report, mfa_active column |
| Use roles for workloads | No keys in code, CI secrets or AMIs | Search repos and pipelines for AKIA keys |
| Grant least privilege | A mistake or breach stays small | IAM Access Analyzer, last accessed data |
| Remove unused users, roles and keys | Fewer doors for attackers | Credential report, access key last used |
| Add guardrails across accounts | Some actions should be impossible for everyone | SCPs in AWS Organizations |

---

## 2. Lock Away the Root User

The root user is the email address that created the account. It should have MFA, no access keys, and be used only for the few tasks that truly need it, such as changing the account's support plan or closing the account.

```bash
aws iam get-account-summary \
  --query 'SummaryMap.{RootMFA:AccountMFAEnabled,RootKeys:AccountAccessKeysPresent,Users:Users}'
```

*One call shows whether root has MFA, whether root has access keys and how many IAM users exist.*

On Aadhya's account on the first evening, the output looked like this:

```plaintext
{
    "RootMFA": 1,
    "RootKeys": 1,
    "Users": 47
}
```

`RootKeys: 1` means root has at least one access key, which is the most dangerous credential an account can have. Root access keys can only be deleted by signing in as root and opening Security credentials. Aadhya deleted it, registered two security keys for root, and stored the root email password in the company password manager with access for two people.

> **Note**
> 
> If you use AWS Organizations, the management account can centrally manage root access for member accounts and remove their root credentials entirely. That leaves only one root user to protect instead of one per account.

---

## 3. Humans: Federation and Temporary Credentials

AWS now recommends that people sign in through an identity provider and receive temporary credentials, rather than each person getting an IAM user with a password and access keys. On AWS that usually means **IAM Identity Center**, connected to Google Workspace, Microsoft Entra ID, Okta or its own user directory.

- **Users and groups:** come from the company directory, so when someone leaves and HR disables them, AWS access goes with it.
- **Permission sets:** define what a group can do in an account, for example `DeveloperAccess` in dev and `ReadOnlyAccess` in prod.
- **MFA:** is enforced once at the Identity Center sign in, not separately for every user.

For the CLI, engineers configure a profile once and sign in through the browser. No access key is ever stored on the laptop.

```plaintext
[profile clinic-dev]
sso_session = clinicware
sso_account_id = 111122223333
sso_role_name = DeveloperAccess
region = ap-south-1

[sso-session clinicware]
sso_start_url = https://clinicware.awsapps.com/start
sso_region = ap-south-1
sso_registration_scopes = sso:account:access
```

*~/.aws/config written by aws configure sso.*

```bash
aws sso login --profile clinic-dev
aws sts get-caller-identity --profile clinic-dev --query Arn --output text
```

```plaintext
arn:aws:sts::111122223333:assumed-role/AWSReservedSSO_DeveloperAccess_3f2a9c1d8e7b6a54/aadhya@clinicware.in
```

*The role name starts with AWSReservedSSO, which shows the session came from Identity Center. The suffix differs in every account.*

![Two side by side paths that end in the same place. Left path: an engineer on a laptop or browser signs in to IAM Identity Center with MFA, highlighted in yellow, and gets a permission set, which is a role in one account. Right path: a workload such as EC2, Lambda or a CI job uses an IAM role, highlighted in yellow, whose trust policy decides who may use it, and STS issues a session. Both paths lead to a black box: temporary credentials that expire on their own.](../images/aws-iam-best-practices/1796032761401-533768825.png)

*People and workloads both end up with credentials that expire. Nothing long lived is stored anywhere.*

---

## 4. Workloads: Roles, Never Stored Keys

EC2 instances use instance profiles, Lambda functions use execution roles and EKS pods use pod identities or IRSA. CI systems outside AWS, such as GitHub Actions, use OpenID Connect (OIDC) to assume a role without any stored secret. This replaced the deploy key Aadhya found in the repository.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::111122223333:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:clinicware/web:ref:refs/heads/main"
        }
      }
    }
  ]
}
```

*Trust policy on the github-deploy role. Only the main branch of one repository can assume it.*

```yaml
name: deploy
on:
  push:
    branches: [main]
permissions:
  id-token: write
  contents: read
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: arn:aws:iam::111122223333:role/github-deploy
          aws-region: ap-south-1
      - run: aws s3 sync ./build s3://clinicware-web-prod --delete
```

*.github/workflows/deploy.yml. id-token: write lets the job request an OIDC token; there is no AWS secret in the repository at all.*

The `sub` condition is the important line. Without it, any repository on GitHub could request a token for this role. Pin it to your organisation, repository and branch or environment.

---

## 5. Clean Up Old Users and Keys

Unused credentials are pure risk. Aadhya wrote a small script to find every active access key older than 90 days and when it was last used.

```python
from datetime import datetime, timezone

import boto3

iam = boto3.client("iam")
now = datetime.now(timezone.utc)

for page in iam.get_paginator("list_users").paginate():
    for user in page["Users"]:
        name = user["UserName"]
        for key in iam.list_access_keys(UserName=name)["AccessKeyMetadata"]:
            if key["Status"] != "Active":
                continue
            age = (now - key["CreateDate"]).days
            used = iam.get_access_key_last_used(AccessKeyId=key["AccessKeyId"])
            last = used["AccessKeyLastUsed"].get("LastUsedDate")
            last_text = last.date().isoformat() if last else "never"
            if age > 90:
                print(f"{name:<18} {key['AccessKeyId']}  {age:>4} days  last used {last_text}")
```

*stale_keys.py, run with python3 stale_keys.py using read only IAM permissions.*

```plaintext
old-jenkins        AKIA4XQEXAMPLE2JH7DQ   1461 days  last used 2026-11-29
karthik.r          AKIA4XQEXAMPLE7MN3PL    412 days  last used never
reports-cron       AKIA4XQEXAMPLE5TR8WX    389 days  last used 2026-03-02
...
```

*Shortened output from Aadhya's account. Key IDs are examples.*

A key that is old but still used daily, like `old-jenkins`, needs a replacement first: move that job to a role, then remove the key. A key that is never used can go straight away. Deactivate first, wait a week, then delete, so a forgotten job fails loudly instead of silently.

```bash
aws iam update-access-key --user-name karthik.r --access-key-id AKIA4XQEXAMPLE7MN3PL --status Inactive
aws iam delete-access-key --user-name karthik.r --access-key-id AKIA4XQEXAMPLE7MN3PL
```

*Run the second command a week after the first, once nothing has broken.*

---

## 6. Guardrails and Policy Checks

Several layers of policy decide whether a request succeeds. Best practice is to use each layer for its own job instead of putting everything in one huge identity policy.

![Policy layers from top to bottom. An API request, for example s3:DeleteObject on a bucket, passes through a service control policy, the organisation wide ceiling. Then a permissions boundary, the ceiling for one user or role. Then the identity policy, what the role is granted, highlighted in yellow. Then the resource policy, what the bucket allows. At the bottom a black box says the request is allowed only if it is granted and never denied by any layer.](../images/aws-iam-best-practices/1796032759818-492850714.png)

*Identity policies grant access. The other layers set limits that a single mistake cannot cross.*

A service control policy (SCP) applies to every account under an organisational unit, including admins in those accounts. It never grants anything; it only caps. This one stops anyone in member accounts from switching off audit logs or leaving the organisation.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ProtectCloudTrail",
      "Effect": "Deny",
      "Action": ["cloudtrail:StopLogging", "cloudtrail:DeleteTrail", "cloudtrail:UpdateTrail"],
      "Resource": "*"
    },
    {
      "Sid": "DenyLeaveOrganization",
      "Effect": "Deny",
      "Action": "organizations:LeaveOrganization",
      "Resource": "*"
    }
  ]
}
```

Before attaching any new policy, run it through IAM Access Analyzer policy validation. It flags errors, security warnings and suggestions, for free.

```bash
aws accessanalyzer validate-policy \
  --policy-type IDENTITY_POLICY \
  --policy-document file://ci-policy.json \
  --query 'findings[].[findingType,issueCode]' --output text
```

```plaintext
SECURITY_WARNING	PASS_ROLE_WITH_STAR_IN_RESOURCE
```

*The CI policy allowed iam:PassRole on every role. Aadhya narrowed it to the one ECS task role it needed.*

---

## 7. Aadhya's Three Weeks

1. **Day 1:** delete the root access key, add two security keys to root, and store the root password with two named owners.
2. **Days 2 to 4:** turn on IAM Identity Center with Google Workspace, create three permission sets and move all 35 current staff over.
3. **Day 5:** replace the GitHub deploy key with an OIDC role and rotate the leaked key immediately.
4. **Week 2:** deactivate the 12 leavers' users and every unused key, then delete them a week later.
5. **Week 2:** replace directly attached AdministratorAccess with group based permission sets, and run every new policy through Access Analyzer.
6. **Week 3:** write a monthly access review into the team calendar and save the credential report each time as evidence.

When the questionnaire went back, every access question had a clear answer with evidence: zero root keys, MFA for all humans, no long term keys for people, CI using OIDC and a monthly review. The hospital chain's security team asked two follow up questions, both answered in a day, and the ₹1.8 crore contract was signed. The account went from 47 IAM users to 2 break glass users kept for emergencies.

> 💡 **What changed**
> 
> No new tool did the work. Aadhya applied the same handful of habits in order, and the account went from "nothing has gone wrong yet" to something that could be explained and proven to an outside auditor.

---

## 8. Common Myths

**✅ Pros**

- Reality: small teams benefit most, because one leaked key can expose everything in a single account.
- Reality: AdministratorAccess for everyone means every phished laptop is a full account breach.
- Reality: Identity Center is free and removes passwords and keys from most human access.
- Reality: access drifts every month, so reviews have to repeat on a schedule.

**❌ Cons**

- Myth: best practices are only for large enterprises with compliance teams.
- Myth: giving engineers admin access saves time and is fine if you trust them.
- Myth: federation is too complex and expensive for a startup.
- Myth: once IAM is set up correctly, it stays correct.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using root for daily work | Every mistake has unlimited reach | Use Identity Center or an admin role, keep root locked |
| Access keys in code or CI secrets | Keys leak through repos, logs and forks | Use roles, instance profiles and OIDC |
| Attaching policies to individual users | Nobody can tell who has what | Grant through groups or permission sets |
| OIDC trust without a sub condition | Any GitHub repository can assume the role | Pin sub to your repo and branch |
| Deleting keys without deactivating first | A hidden job breaks with no warning | Deactivate, wait a week, then delete |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are your top IAM best practices? | Root locked, federation, MFA, roles for workloads, least privilege, cleanup, guardrails |
| How should humans access AWS? | IAM Identity Center with an IdP, permission sets, temporary credentials |
| How does CI deploy without stored keys? | OIDC provider, AssumeRoleWithWebIdentity, aud and sub conditions |
| How do you find unused access? | Credential report, access key last used, last accessed data, Access Analyzer |
| SCP vs identity policy? | SCP caps every account in an OU and grants nothing; identity policy grants |

#### A weak answer and a strong one

> Do not share passwords, use strong passwords and give people only the access they need.

> I start with root: MFA, no keys, two named owners. People sign in through IAM Identity Center with MFA and get permission sets, so no human has long term keys. Workloads use roles, and CI uses OIDC with the sub pinned to the repo and branch. Every policy goes through Access Analyzer, SCPs stop anyone switching off CloudTrail, and a monthly review removes unused users and keys. At my last company that took us from 47 IAM users to 2 and got us through a hospital client's security review.

---

## 11. Try This Today

All of this uses free features on a personal or free tier account.

- **Check root:** run the get-account-summary command above. Fix any 0 for RootMFA or 1 for RootKeys.
- **Run the report:** generate the credential report and list users with no MFA or keys older than 90 days.
- **Try Identity Center:** enable IAM Identity Center, create one user with a `ReadOnlyAccess` permission set and sign in through the start URL.
- **Validate a policy:** write a policy with `iam:PassRole` on `*`, run `validate-policy`, then fix it until the warning disappears.

---

## 12. Key Takeaways

- Root gets MFA, no access keys and two named owners, and is not used for daily work.
- People sign in through IAM Identity Center and receive temporary credentials, not IAM users with keys.
- Workloads use roles; CI outside AWS uses OIDC with a pinned sub condition.
- Unused users and keys are removed on a schedule: deactivate, wait, then delete.
- SCPs and permissions boundaries set ceilings; Access Analyzer checks every policy before it goes live.
- Next up is **Least Privilege Principle**, which goes deep on the hardest practice in this list: granting exactly what is needed and proving nothing more is left.
