# IAM

*Security (DevSecOps) › Identity & Access Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-iam

Rehan ran DevOps at a logistics SaaS company in Gurugram that tracked about 9,000 delivery vans for its customers. The AWS setup had grown in a hurry. One IAM user called `jenkins-admin` had `AdministratorAccess` and a pair of access keys that had not changed in 26 months. Jenkins used them, two contractors used them, and so did most of the 12 engineers when they needed something done quickly.

On a Saturday night a junior engineer pushed a debugging Docker image to a public Docker Hub repository. The image still had a `.env` file inside it, and that file held the `jenkins-admin` keys. Within about 40 minutes someone had pulled the image, found the keys and started 64 GPU instances across four regions. The billing alert fired nine hours later, on Sunday morning. By the time Rehan had deactivated the keys and terminated everything, the bill showed about ₹7.4 lakh. Worse, nobody could say who had done what in the account over the last two years, because every action in CloudTrail said the same name: `jenkins-admin`.

![Map of this topic. A black header node labelled IAM points to six parts. What IAM is, who, how and what. Roles, not keys, short lived access. Across clouds, AWS, Azure and GCP. Rehan's leaked key, a costly weekend. How AWS decides, allow or deny. And interview questions, what they really ask.](../images/security-devsecops-iam/1796026155347-710808497.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What IAM Actually Is

> 💡 **In one line**
> 
> Identity and Access Management (IAM) is the system that keeps a record of every identity, verifies the credentials each one presents, and evaluates policies on every request to decide whether that identity may perform that action on that resource.

In the previous topic you met two questions: who are you, and what may you do. IAM is the machinery that answers both, for every human and every program, on every single API call. In AWS, IAM is a global service with no extra charge. It is not something you switch on; every request to every AWS service already goes through it.

IAM has four moving parts, and every cloud has some version of each.

- **Identities (principals):** who can act: people, applications, CI pipelines, other AWS services.
- **Credentials:** how an identity proves itself: a password plus MFA, access keys, or short lived tokens.
- **Policies:** documents that say which actions are allowed or denied on which resources, under which conditions.
- **Evaluation:** the engine that combines all the policies that apply to a request and returns allow or deny.

> IAM is not a feature you configure once. It is the gate every single request walks through.

---

## 2. The Building Blocks in AWS

AWS gives you a small set of identity types. Knowing which one to use for what is most of the skill.

| Identity | What it is | Credentials | Use it for |
|---|---|---|---|
| Root user | The email that created the account | Password plus MFA | Only the few tasks that need root, then lock it away |
| IAM user | A long lived identity inside one account | Password and or access keys | Rare cases like a break glass login or a legacy tool |
| IAM Identity Center user | A workforce identity, often synced from Entra ID or Okta | SSO login, short sessions | Engineers signing in to many accounts |
| IAM group | A collection of IAM users | None, cannot sign in | Giving the same policies to many IAM users |
| IAM role | An identity anyone trusted can assume | Temporary credentials from STS | Apps, EC2, Lambda, CI pipelines, cross account access |

The modern AWS advice is clear. People sign in through **IAM Identity Center** or another identity provider and get temporary credentials. Workloads use **roles**. Long lived access keys are the exception that needs a written reason. Users, groups and roles each get their own topic next in this module.

---

## 3. The Same Idea in Azure and Google Cloud

The names change between clouds, but the shape does not. This table is handy when you join a company that is not on AWS.

|  | AWS | Microsoft Azure | Google Cloud |
|---|---|---|---|
| People | IAM Identity Center or IAM users | Microsoft Entra ID users | Google accounts via Cloud Identity or Workspace |
| Workloads | IAM roles | Managed identities and service principals | Service accounts |
| Permission sets | JSON policies | Role definitions such as Reader, Contributor | Roles such as roles/storage.objectViewer |
| How access is given | Attach policies to identities or resources | Role assignment at a scope | Allow policy binding on org, folder or project |
| Scope hierarchy | Organization, OU, account | Management group, subscription, resource group | Organization, folder, project |

> **Note**
> 
> Kubernetes is different again. It has no user objects at all. It trusts an external system for identity and uses RBAC for permissions, which this module covers in the RBAC topic.

---

## 4. How AWS Decides Allow or Deny

When a request reaches AWS, IAM collects every policy that applies: identity policies, resource policies such as S3 bucket policies, and guardrails such as organization SCPs and permission boundaries. Then it follows three rules.

![Policy evaluation flow from top to bottom. A signed API request carries the principal, the action and the resource. The first check, in yellow, asks whether any applicable policy has an explicit Deny. If yes, the request is denied and nothing can override it. If no, the second check, also yellow, asks whether some policy explicitly allows it and no guardrail blocks it. If no, the result is an implicit deny, the default answer. If yes, the request is allowed and the call goes through, shown in black.](../images/security-devsecops-iam/1796026155978-312355232.png)

*Everything starts as denied. One explicit Deny anywhere beats any number of Allows.*

1. **Default deny:** a brand new role with no policies can do nothing.
2. **Explicit allow:** a policy must say Allow for this action on this resource.
3. **Explicit deny wins:** if any applicable policy says Deny, the answer is Deny, whatever else allows it.

Here is a real identity policy for a website deploy role. It allows exactly what the deploy needs and adds an explicit Deny as a safety net, in case someone later attaches a broader policy to the same role.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DeployWebsite",
      "Effect": "Allow",
      "Action": ["s3:ListBucket", "s3:PutObject", "s3:DeleteObject"],
      "Resource": ["arn:aws:s3:::shipfast-web", "arn:aws:s3:::shipfast-web/*"]
    },
    {
      "Sid": "NeverDeleteTheBucket",
      "Effect": "Deny",
      "Action": ["s3:DeleteBucket", "s3:PutBucketPolicy"],
      "Resource": "arn:aws:s3:::shipfast-web"
    }
  ]
}
```

*deploy-web-policy.json. `ListBucket` works on the bucket ARN, object actions work on `bucket/*`.*

You can test a policy before trusting it. The IAM policy simulator answers "would this be allowed?" without making the real call. On Rehan's account the output looked like this; your ARNs will differ.

```bash
aws iam simulate-principal-policy \
  --policy-source-arn arn:aws:iam::123456789012:role/github-deploy-web \
  --action-names s3:PutObject s3:DeleteBucket ec2:RunInstances \
  --resource-arns 'arn:aws:s3:::shipfast-web/*' \
  --query 'EvaluationResults[].[EvalActionName,EvalDecision]' \
  --output text
```

```plaintext
s3:PutObject	allowed
s3:DeleteBucket	explicitDeny
ec2:RunInstances	implicitDeny
```

---

## 5. Roles and Temporary Credentials

The single biggest IAM improvement most teams can make is replacing long lived access keys with roles. A role has no password and no permanent keys. A trusted caller asks **AWS STS** (Security Token Service) to assume it and gets credentials that expire on their own, by default after one hour for most role sessions.

For CI pipelines, GitHub Actions can prove its identity to AWS with an OIDC token, so no AWS keys are stored in GitHub at all.

![GitHub to AWS flow in two rows. Top row from left to right: a GitHub Actions job runs on a push to main. It gets an OIDC token signed by GitHub, highlighted in yellow. It sends that token to AWS STS with AssumeRoleWithWebIdentity. Bottom row: the role's trust policy, in yellow, checks that the token comes from this repo and this branch. If it matches, STS returns temporary credentials that expire in one hour, shown in black.](../images/security-devsecops-iam/1796026156791-442326014.png)

*No secret is stored in GitHub. A leaked log or image has nothing reusable inside it.*

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:shipfast/tracking-web:ref:refs/heads/main"
        }
      }
    }
  ]
}
```

*The trust policy says who may assume the role. Here, only workflows from the main branch of one repository.*

```yaml
name: deploy-web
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
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-deploy-web
          aws-region: ap-south-1
      - run: aws s3 sync ./dist s3://shipfast-web --delete
```

*.github/workflows/deploy-web.yml. `id-token: write` lets the job request the OIDC token.*

---

## 6. Auditing an Account From the CLI

Once the keys were deactivated, Rehan needed a picture of the whole account before changing anything else. Three read only commands give most of it.

```bash
aws iam get-account-summary --query 'SummaryMap.[Users,Roles,AccountMFAEnabled,AccountAccessKeysPresent]' --output text
aws iam generate-credential-report
aws iam get-credential-report --query Content --output text | base64 --decode | cut -d, -f1,4,8,9,11
```

*The summary counts identities. The credential report lists every IAM user with password, MFA and access key status.*

```plaintext
23	41	1	0
{
    "State": "STARTED",
    "Description": "No report exists. Starting a new report generation task"
}
user,password_enabled,mfa_active,access_key_1_active,access_key_1_last_used_date
<root_account>,not_supported,true,false,N/A
jenkins-admin,false,false,false,2026-11-08T21:14:00+00:00
rehan,true,true,false,N/A
vendor-tms,false,false,true,2025-02-11T06:40:00+00:00
```

Reading it line by line: root has MFA and no access keys, which is good. `AccountAccessKeysPresent` is 0, so root has no keys. `jenkins-admin` has no MFA, and its key, now deactivated, was last used on the night of the attack. `vendor-tms` has a key that has not been used for almost two years, so nobody needs it. If the report was generated only seconds earlier, wait a moment and run `get-credential-report` again.

---

## 7. Rehan's Cleanup, Done Properly

The incident response came first: deactivate the keys, terminate the instances, check CloudTrail for anything else the attacker created. Then came the real fix, spread over three weeks.

1. **Lock the root user:** confirm MFA on root, no root access keys, and store the root login with two named owners.
2. **Move people to SSO:** enable IAM Identity Center, connect it to the company's Google Workspace, and give each engineer their own login with MFA.
3. **Give Jenkins a role:** the Jenkins EC2 instance gets an instance profile, so it receives temporary credentials and stores nothing.
4. **Move GitHub deploys to OIDC:** one role per repository, trusted only from the main branch.
5. **Shrink permissions:** use IAM Access Analyzer and last accessed data to cut each role down to what it actually used.
6. **Add guardrails:** an SCP in AWS Organizations denies EC2 launches outside ap-south-1, and a budget alert fires at 120% of the expected daily spend.
7. **Delete the old user:** after two quiet weeks, `jenkins-admin` and `vendor-tms` are removed.

> 💡 **What changed**
> 
> Three months later, a contractor accidentally pasted Jenkins console output into a public gist. In the old setup that would have been another weekend lost. This time there was nothing to steal: the log held a role session that had already expired, and every action in CloudTrail now showed a real person's name or a named role.

---

## 8. Common Myths

**✅ Pros**

- Reality: IAM is checked on every API call, so it is the main control plane of your cloud security.
- Reality: roles with temporary credentials are the default for workloads and CI today.
- Reality: an explicit Deny cannot be overridden by any Allow.
- Reality: least privilege policies can be built from real usage with Access Analyzer and last accessed data.

**❌ Cons**

- Myth: IAM is a one time setup screen you finish on day one.
- Myth: access keys in a CI secret store are as safe as roles.
- Myth: adding AdministratorAccess to a role that has a Deny will win.
- Myth: writing tight policies is too slow, so admin access is fine for now.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One shared admin user for the team | No accountability, one leak exposes everything | Individual SSO logins and named roles |
| Access keys on the root user | A leak gives total, unrestricted control | Delete root keys, use MFA, lock it away |
| Long lived keys in CI or images | Keys leak through logs, images and laptops | Roles, instance profiles and OIDC federation |
| Using wildcards like s3:* on * | One bug can wipe or expose every bucket | Name exact actions and resource ARNs |
| Never reviewing unused access | Old users and keys pile up silently | Monthly credential report and Access Analyzer review |

---

## 10. Interview Questions on This Topic

IAM questions come up in almost every cloud or DevOps interview, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| What is IAM? | Identities, credentials, policies and an evaluation engine on every request |
| IAM user vs IAM role? | Long lived credentials vs temporary STS credentials assumed by trusted callers |
| How does AWS evaluate policies? | Default deny, explicit allow needed, explicit deny always wins |
| How should CI access AWS? | OIDC federation to a role with a tight trust policy, no stored keys |
| Access keys leaked. What now? | Deactivate, check CloudTrail, clean up resources, then remove the need for keys |

#### A weak answer and a strong one

> IAM is where you create users and give them permissions. I usually give admin access so nothing breaks.

> IAM keeps every identity and evaluates policies on every API call: default deny, explicit allow, and explicit deny always wins. I keep people on SSO through IAM Identity Center and workloads on roles, so credentials are temporary. For GitHub Actions I use OIDC with a trust policy pinned to the repo and branch. After a leaked key once cost us a weekend, we removed every long lived key and added SCP guardrails.

The strong answer explains how IAM decides, shows modern practice with roles and SSO, and proves experience with a real incident and what changed afterwards.

---

## 11. Try This Today

Everything here works on an AWS free tier account at no cost, because IAM itself is free.

- **Check your root:** in the console, confirm root has MFA and no access keys. Then stop using root for daily work.
- **Read your report:** in CloudShell, run the credential report commands from section 6 and note any user without MFA or with an old key.
- **Test a policy:** create a role with the deploy policy from section 4 and run `simulate-principal-policy` for three actions.
- **Try OIDC:** add the GitHub OIDC provider in IAM, create a role with the trust policy above, and run the workflow on a test repository that syncs a tiny HTML file to a free tier S3 bucket.

---

## 12. Key Takeaways

- IAM keeps identities, checks their credentials and evaluates policies on every single API call.
- AWS starts from default deny, needs an explicit Allow, and lets an explicit Deny override everything.
- People should sign in through SSO; workloads and CI should use roles with temporary credentials.
- Long lived access keys are the most common way cloud accounts get hijacked, so remove them wherever you can.
- Credential reports, the policy simulator and Access Analyzer show what access exists and what is really used.
- Next up is **Users**, which looks closely at human identities: how to create, secure, review and remove them.
