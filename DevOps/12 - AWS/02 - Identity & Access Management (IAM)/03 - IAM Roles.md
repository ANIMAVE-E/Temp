# IAM Roles

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iam-roles

Yuvan ran infrastructure for an online test prep company in Pune with about 3 lakh students. The setup had grown fast: 14 EC2 servers, a Jenkins box, a few GitHub Actions pipelines and a nightly job that built score reports. Every one of them talked to AWS with the same access key, owned by an IAM user called `svc-app`. The key lived in `/etc/app/aws.env` on each server and in three CI secret stores.

Rotating that key was a full evening of work. The last time, Yuvan missed one server, and on a results day the video upload worker failed for 25 minutes while about 4,000 students waited. Then a bank that wanted to sell the company's courses sent a security questionnaire, and one line stopped the deal worth ₹40 lakh a year: *How many long lived access keys exist in production, and how old is the oldest?* The honest answer was 9 keys, the oldest 611 days old. This lesson is how Yuvan got that number to zero with IAM roles.

![Map of this topic. A black header node reads IAM Roles and points to six parts. What a role is, an identity with no password and no keys. Two policies, trust and permissions. Assuming a role, where STS issues short lived keys. EC2 and CI roles, through instance profiles and OIDC. Cross account, one login for many accounts. And interview questions, what they really ask.](../images/aws-iam-roles/1796032976999-510377641.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an IAM Role Is

> 💡 **In one line**
> 
> An IAM role is an AWS identity with permissions but no password and no long lived access keys; a trusted person, service or workload assumes it and receives temporary credentials that expire on their own.

An IAM user belongs to one person or one app forever, and its access keys stay valid until someone deletes them. A role is different. Nobody logs in *as* a role. Something that the role trusts asks AWS for a session, and AWS Security Token Service (STS) hands back three things: an access key ID that starts with `ASIA`, a secret key and a session token. By default a session lasts one hour, and you can raise the role's maximum to anything up to 12 hours.

A leaked copy of expiring keys is useful for hours, not 611 days, and nobody rotates anything by hand. That is the whole reason roles exist.

> Users are for people who log in. Roles are for everything else, and for people who need extra access for a short time.

---

## 2. Two Policies Make a Role: Trust and Permissions

Every role carries two separate policies, and beginners mix them up all the time.

![Structure of one IAM role. A black node reads IAM role, report-runner-role. It points to two yellow nodes. The trust policy says who may assume it, and below it a white node shows the principal ec2.amazonaws.com. The permissions policy says what it may do, and below it a white node shows the allowed action s3:GetObject on the reports bucket.](../images/aws-iam-roles/1796032978533-677700781.png)

*The trust policy decides who can become the role. The permissions policy decides what the role can do.*

#### The trust policy

Also called the assume role policy. It names the **principal** allowed to call `sts:AssumeRole`. Here only the EC2 service may assume the role, which is what you want for a server.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "Service": "ec2.amazonaws.com" },
      "Action": "sts:AssumeRole"
    }
  ]
}
```

*`ec2-trust.json`: the EC2 service is the only principal that can assume this role.*

#### The permissions policy

This is a normal IAM policy. The nightly report job only needs to read one bucket, so that is all it gets.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::testprep-reports"
    },
    {
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::testprep-reports/*"
    }
  ]
}
```

*`reports-read.json`: list the bucket and read its objects, nothing else.*

Both must line up. A perfect permissions policy is useless if the trust policy names the wrong principal, and a correct trust policy with no permissions gives a session that can do nothing.

---

## 3. How Assuming a Role Works

Whether the caller is a server, a pipeline or a person, the flow is the same.

![Flow of assuming a role in two rows. Top row: the caller, which can be an EC2 instance, a CI job or a person, calls STS AssumeRole, which checks the trust policy, and STS returns temporary keys, an ASIA access key, a session token and an expiry time. Bottom row: the caller makes an API call signed with the session keys, AWS runs a policy check against the role's permissions, and the result, allowed or denied, is logged in CloudTrail.](../images/aws-iam-roles/1796032979745-375609315.png)

*Two checks happen: the trust policy when the session starts, the permissions policy on every call.*

You can do it by hand with the AWS CLI. Yuvan used this to test a read only role in the production account:

```bash
aws sts assume-role \
  --role-arn arn:aws:iam::210987654321:role/AuditReadOnly \
  --role-session-name yuvan-audit \
  --duration-seconds 3600
```

*`--role-session-name` shows up in CloudTrail, so make it say who or what is calling.*

The CLI prints JSON like this; the keys below are shortened examples.

```plaintext
{
    "Credentials": {
        "AccessKeyId": "ASIATESTEXAMPLE4QZ7B",
        "SecretAccessKey": "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
        "SessionToken": "IQoJb3JpZ2luX2VjEJr//////////wEaCmFwLXNvdXRoLTEi...",
        "Expiration": "2026-11-30T11:42:17+00:00"
    },
    "AssumedRoleUser": {
        "AssumedRoleId": "AROATESTEXAMPLE7HD2K4:yuvan-audit",
        "Arn": "arn:aws:sts::210987654321:assumed-role/AuditReadOnly/yuvan-audit"
    }
}
```

Notice the ARN: `assumed-role/AuditReadOnly/yuvan-audit`. Every call made with these keys is recorded under the role *and* the session name, so an audit can tell the nightly job apart from an engineer.

---

## 4. Roles for EC2: Instance Profiles

A server cannot call AssumeRole with keys it does not have. EC2 solves this with an **instance profile**, a small container that carries one role onto an instance. When you create a role for EC2 in the console, AWS makes an instance profile with the same name for you. In the CLI you create it yourself:

```bash
aws iam create-role --role-name report-runner-role \
  --assume-role-policy-document file://ec2-trust.json
aws iam create-policy --policy-name ReportsReadOnly \
  --policy-document file://reports-read.json
aws iam attach-role-policy --role-name report-runner-role \
  --policy-arn arn:aws:iam::123456789012:policy/ReportsReadOnly
aws iam create-instance-profile --instance-profile-name report-runner-role
aws iam add-role-to-instance-profile \
  --instance-profile-name report-runner-role --role-name report-runner-role
aws ec2 associate-iam-instance-profile --instance-id i-0a1b2c3d4e5f67890 \
  --iam-instance-profile Name=report-runner-role
```

*Create the role, give it permissions, wrap it in an instance profile and attach that to a running instance.*

On the instance, the credentials come from the Instance Metadata Service at `169.254.169.254`. With IMDSv2 you first get a session token, then ask which role is attached. The AWS CLI and every AWS SDK do this for you automatically.

```bash
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/iam/security-credentials/
echo
aws sts get-caller-identity
```

On an Amazon Linux 2023 instance with the role attached, the output looks like this; your IDs will differ.

```plaintext
report-runner-role
{
    "UserId": "AROATESTEXAMPLE9KM3PQ:i-0a1b2c3d4e5f67890",
    "Account": "123456789012",
    "Arn": "arn:aws:sts::123456789012:assumed-role/report-runner-role/i-0a1b2c3d4e5f67890"
}
```

The session name is the instance ID, so CloudTrail shows exactly which server made each call. Lambda uses the same idea through an **execution role** trusted by `lambda.amazonaws.com`, and ECS gives each task its own **task role**.

> **Note**
> 
> The SDK credential chain checks environment variables before the instance role. If an old `AWS_ACCESS_KEY_ID` is still exported on the server, the app silently keeps using the old user key. Remove it, or the role never takes effect.

---

## 5. Roles for CI: GitHub Actions With OIDC

Pipelines were Yuvan's other big source of keys. GitHub Actions can prove its identity to AWS with a short lived OpenID Connect (OIDC) token, so no AWS secret needs to be stored in GitHub at all. First, register GitHub as an identity provider in the account, once:

```bash
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com
```

Then create a role whose trust policy accepts tokens from that provider, but only for one repository and one branch:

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
          "token.actions.githubusercontent.com:sub": "repo:testprep/reports-site:ref:refs/heads/main"
        }
      }
    }
  ]
}
```

*`github-trust.json`: the `sub` condition pins the role to the main branch of one repository.*

The workflow asks GitHub for an OIDC token and exchanges it for role credentials:

```yaml
name: deploy-reports-site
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
          role-to-assume: arn:aws:iam::123456789012:role/gha-deploy-reports
          aws-region: ap-south-1
      - run: aws sts get-caller-identity
      - run: aws s3 sync ./site s3://testprep-reports-site --delete
```

*`id-token: write` lets the job request the OIDC token. Without it the credentials step fails.*

The same web identity idea powers Kubernetes on AWS: EKS gives pods roles through IAM Roles for Service Accounts (IRSA) or the newer EKS Pod Identity, and servers outside AWS can use IAM Roles Anywhere with X.509 certificates.

---

## 6. Cross Account Roles and the Kinds of Roles

Most companies now run several AWS accounts, such as dev, staging and prod. Instead of an IAM user in each, people sign in once and assume a role in the other account. The role in the prod account trusts the ops account, and the identity in the ops account also needs permission to call `sts:AssumeRole` on that role ARN. Both sides must allow it.

The CLI does the AssumeRole call for you when a profile names a role. Yuvan's `~/.aws/config`:

```plaintext
[sso-session testprep]
sso_start_url = https://testprep.awsapps.com/start
sso_region = ap-south-1
sso_registration_scopes = sso:account:access

[profile ops]
sso_session = testprep
sso_account_id = 123456789012
sso_role_name = OpsEngineer
region = ap-south-1

[profile prod-readonly]
role_arn = arn:aws:iam::210987654321:role/AuditReadOnly
source_profile = ops
region = ap-south-1
```

*Sign in through IAM Identity Center as `ops`, then `prod-readonly` assumes a role in the prod account on top of it.*

```bash
aws sso login --profile ops
aws sts get-caller-identity --profile prod-readonly
```

```plaintext
{
    "UserId": "AROATESTEXAMPLE7HD2K4:botocore-session-1796024537",
    "Account": "210987654321",
    "Arn": "arn:aws:sts::210987654321:assumed-role/AuditReadOnly/botocore-session-1796024537"
}
```

Assuming one role from another role is called **role chaining**, and AWS caps a chained session at one hour no matter what the role's maximum is. When a third party such as a monitoring vendor needs a role in your account, add an `sts:ExternalId` condition to the trust policy so nobody else can trick the vendor into using it. This is the confused deputy problem.

| Kind of role | Who assumes it | Typical example |
|---|---|---|
| Service role | An AWS service acting for you | EC2 instance profile, Lambda execution role, ECS task role |
| Service linked role | One specific AWS service, permissions set by AWS | AWSServiceRoleForAutoScaling |
| Cross account role | Identities in another AWS account | Ops account reading the prod account |
| Web identity role | Workloads with an OIDC token | GitHub Actions, EKS IRSA |
| Workforce role | People signing in through SAML or IAM Identity Center | Engineers logging in through Okta or Microsoft Entra ID |
| Roles Anywhere | Servers outside AWS with X.509 certificates | An on premises build server |

---

## 7. Yuvan's Rollout, Step by Step

Yuvan spread the change over two weeks, away from results days.

1. **Inventory:** download the IAM credential report and list every active access key with its age and last use.
2. **Servers first:** create one role per app with only the S3 buckets and queues it uses, attach the instance profiles, and delete the keys from `/etc/app/aws.env`.
3. **Verify:** run `aws sts get-caller-identity` on each server and confirm it prints an `assumed-role` ARN.
4. **Pipelines:** add the GitHub OIDC provider, one role per repository, and remove the AWS secrets from GitHub.
5. **Jenkins:** the Jenkins EC2 instance got its own role, so its credentials plugin no longer stored keys.
6. **Deactivate, then delete:** set the old `svc-app` key to Inactive for a week, watch CloudTrail for failures, then delete the user.

> 💡 **What changed**
> 
> The apps did not change a single line of code. The SDKs already looked for role credentials; Yuvan only stopped giving them static keys. The next questionnaire answer was zero long lived keys in production, and the bank deal went through.

---

## 8. Common Myths

**✅ Pros**

- Reality: roles are for people too, through Identity Center and cross account access.
- Reality: AWS refreshes instance credentials automatically before they expire.
- Reality: a role only does what its permissions policy allows; trust alone grants nothing.
- Reality: switching to roles usually needs no code change, because SDKs find role credentials on their own.

**❌ Cons**

- Myth: roles are only for EC2 instances and Lambda functions.
- Myth: temporary credentials mean your app breaks every hour.
- Myth: if a role trusts you, you get full access to the account.
- Myth: moving from access keys to roles means rewriting the application.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving old keys exported on servers | The SDK uses environment keys before the role | Remove AWS_ACCESS_KEY_ID and deactivate the old key |
| Trusting "AWS": "*" in a trust policy | Any AWS account could try to assume the role | Name the exact account, role or service |
| GitHub trust without a sub condition | Workflows from other repositories may get in | Pin sub to the repository and branch |
| Forgetting iam:PassRole | Launching EC2 with the role fails with AccessDenied | Allow iam:PassRole on that one role ARN |
| Creating a role in the CLI and stopping there | EC2 has no instance profile to attach | Run create-instance-profile and add-role-to-instance-profile |
| Asking for 12 hours in a role chain | The call fails because chaining caps at 1 hour | Request 3600 seconds or less when chaining |

---

## 10. Interview Questions on This Topic

Roles come up in almost every AWS DevOps interview, often right after a question about access keys.

| Question | What a strong answer includes |
|---|---|
| What is the difference between an IAM user and a role? | Long lived credentials versus temporary STS credentials, who uses each |
| What are the two policies on a role? | Trust policy for who can assume, permissions policy for what it can do |
| How does an app on EC2 get credentials? | Instance profile, IMDSv2, SDK credential chain, automatic refresh |
| How do you give a CI pipeline AWS access safely? | OIDC provider, AssumeRoleWithWebIdentity, sub condition, no stored secrets |
| What is the confused deputy problem? | A third party tricked into using its access for someone else; fix with ExternalId |

#### A weak answer and a strong one

> A role is like a user but for services. You attach it to EC2 so it can access S3.

> A role is an identity with no long lived credentials. Its trust policy says who can assume it, and STS returns keys that expire, one hour by default. On EC2 the role travels in an instance profile and the SDK reads it through IMDSv2. In my last project I replaced nine static keys with instance roles and GitHub OIDC roles pinned to one branch, then deactivated the old keys and watched CloudTrail before deleting them.

---

## 11. Try This Today

IAM is free, so this costs nothing beyond a free tier eligible instance for a few minutes.

- **Create the role:** in the IAM console choose Create role, trusted entity AWS service, use case EC2, and attach `AmazonS3ReadOnlyAccess`.
- **Launch and attach:** start a free tier eligible Amazon Linux 2023 instance and pick the role under Advanced details, IAM instance profile.
- **Check the identity:** connect with EC2 Instance Connect and run `aws sts get-caller-identity` and `aws s3 ls`. No `aws configure` needed.
- **Break it on purpose:** detach the role in the console and run `aws s3 ls` again to see the credentials error, then terminate the instance.

---

## 12. Key Takeaways

- An IAM role has permissions but no password and no long lived keys; STS issues temporary credentials when it is assumed.
- The trust policy controls who can assume a role, and the permissions policy controls what the session can do.
- EC2 gets roles through instance profiles and IMDSv2; Lambda and ECS use execution and task roles.
- GitHub Actions and EKS can assume roles with OIDC tokens, so no AWS secrets are stored in CI.
- Cross account roles, ExternalId and session names keep access clear and auditable.
- Next up is **IAM Policies**, which takes apart the JSON documents that decide every allow and deny in AWS.
