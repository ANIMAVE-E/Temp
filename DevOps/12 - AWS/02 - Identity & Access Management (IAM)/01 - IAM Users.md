# IAM Users

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iam-users

Advik was the only DevOps engineer at a logistics startup in Hyderabad with 14 developers. To keep things moving, the team shared one IAM user called `deploy-admin` with AdministratorAccess. Its console password sat in a pinned Slack message, and its access key lived in a `.env` file that every laptop had a copy of.

On a Saturday in August, someone pushed a side project with that `.env` file to a public GitHub repository. By Monday morning, 40 large compute instances were mining cryptocurrency across four Regions. The bill was about 1,900 US dollars, roughly ₹1.6 lakh. Worse, CloudTrail showed every API call, the attacker's and the team's, under the same name: `deploy-admin`. It took Advik two full days just to separate real work from the attack. This lesson is how Advik rebuilt access so that could never happen again.

![Map of this topic. A black header node reads IAM Users and points to six parts. What a user is, one identity for one person. Access keys, how to create, rotate and retire them. Root, user or role, which one to use. Auditing users with the credential report. Creating users with the CLI and Terraform. And interview questions, what they really ask.](../images/aws-iam-users/1796032793409-8770691.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an IAM User Is

> 💡 **In one line**
> 
> An IAM user is an identity inside one AWS account that represents a single person or application, with its own long term credentials (a console password, access keys or both) and only the permissions you attach to it.

IAM stands for Identity and Access Management. It is a global service, so users are not tied to a Region, and it costs nothing. A new user has **no permissions at all**. It can sign in, if you give it a password, and then do nothing until a policy allows something.

The rule that would have saved Advik is simple: **one identity per person or program, never shared**. Then every action in CloudTrail has a real owner, and removing one person's access never breaks anyone else.

---

## 2. Root User, IAM User or Role?

Every account has three kinds of identity you will meet constantly. Picking the right one is half of IAM.

|  | Root user | IAM user | IAM role |
|---|---|---|---|
| Created by | AWS, at sign up | You | You |
| Credentials | Email and password | Long term: password, access keys | Temporary, issued when assumed |
| Permissions | Everything, cannot be limited inside the account | Only what policies allow | Only what policies allow |
| Best used for | A few account level tasks, such as closing the account | People or tools that truly need long term keys | EC2, Lambda, CI pipelines, cross account access |
| Key prefix | Avoid creating keys at all | AKIA for access key IDs | ASIA for temporary key IDs |

AWS now recommends **IAM Identity Center** for human sign in across many accounts, and **roles** for workloads. IAM users are still common in single account setups, small companies, and for tools outside AWS that cannot use temporary credentials. You will see them in almost every interview and every older account.

---

## 3. Anatomy of an IAM User

![An IAM user called advik.rao, shown in black with its ARN and AIDA unique ID, splits into two yellow parts. Credentials, how it proves who it is, lead to a console password plus an MFA device, and to access keys, at most two, for the CLI and SDK. Permissions, what it is allowed to do, lead to policies that are managed, inline or come through groups, and to an optional permissions boundary that sets an upper limit, shown in grey.](../images/aws-iam-users/1796032794234-622741918.png)

*A user is just an identity. Credentials prove who it is; policies decide what it can do.*

| Limit or fact | Value |
|---|---|
| Users per account (default quota) | 5,000 |
| Access keys per user | 2 |
| Managed policies attached per user | 10 by default, can be raised |
| Groups a user can belong to | 10 |
| MFA devices per user | Up to 8 |
| User name | Up to 64 characters, unique regardless of case |

---

## 4. Creating a User From the CLI

Run these from an admin session. The outputs are from a test account; your IDs and dates will differ.

```bash
aws iam create-user \
  --user-name advik.rao \
  --path /platform/ \
  --tags Key=team,Value=platform
```

*Creates the identity only. No password, no keys, no permissions yet.*

```plaintext
{
    "User": {
        "Path": "/platform/",
        "UserName": "advik.rao",
        "UserId": "AIDA4EXAMPLE7QWERTY12",
        "Arn": "arn:aws:iam::111122223333:user/platform/advik.rao",
        "CreateDate": "2026-11-18T05:42:11+00:00",
        "Tags": [
            {
                "Key": "team",
                "Value": "platform"
            }
        ]
    }
}
```

#### Give the person a console password

```bash
read -rs TEMP_PW
aws iam create-login-profile \
  --user-name advik.rao \
  --password "$TEMP_PW" \
  --password-reset-required
unset TEMP_PW
```

*`read -rs` keeps the password out of your shell history. The user must change it at first sign in.*

```plaintext
{
    "LoginProfile": {
        "UserName": "advik.rao",
        "CreateDate": "2026-11-18T05:44:03+00:00",
        "PasswordResetRequired": true
    }
}
```

The person signs in at `https://111122223333.signin.aws.amazon.com/console`, sets a new password, and should register an MFA device, either an authenticator app or a passkey, from the *Security credentials* tab. In the next topic you will attach permissions through groups instead of directly to each user.

---

## 5. Access Keys: Create, Rotate, Retire

Access keys are for programs, not people. Advik kept exactly one user with keys: `backup-agent`, for a backup tool on an office NAS that runs outside AWS. Its inline policy allows writing to one bucket, and only from the office IP range.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "WriteBackupsFromOffice",
      "Effect": "Allow",
      "Action": ["s3:PutObject", "s3:ListBucket"],
      "Resource": [
        "arn:aws:s3:::hyd-nas-backups",
        "arn:aws:s3:::hyd-nas-backups/*"
      ],
      "Condition": {
        "IpAddress": { "aws:SourceIp": "203.0.113.0/24" }
      }
    }
  ]
}
```

*backup-policy.json: even if this key leaks, it cannot launch instances or be used from outside the office.*

```bash
aws iam create-user --user-name backup-agent
aws iam put-user-policy --user-name backup-agent \
  --policy-name nas-backup --policy-document file://backup-policy.json
aws iam create-access-key --user-name backup-agent
```

```plaintext
{
    "AccessKey": {
        "UserName": "backup-agent",
        "AccessKeyId": "AKIA4EXAMPLEBK7Q2MZD",
        "Status": "Active",
        "SecretAccessKey": "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
        "CreateDate": "2026-11-18T06:02:47+00:00"
    }
}
```

> **Note**
> 
> The secret access key is shown exactly once. Store it straight into the tool's secret store, never in a chat message, a ticket or a Git repository.

![How a request with an access key is checked, in two rows. Top row: the CLI or SDK reads the access key, signs the request with Signature Version 4 including the key ID, and IAM authenticates it by checking that the key is active, highlighted yellow. Bottom row: IAM evaluates the user's policies, where an explicit deny always wins, also yellow, and the result, allow or AccessDenied, is recorded in CloudTrail, shown in black.](../images/aws-iam-users/1796032794966-557498106.png)

*Every API call is signed, authenticated, then authorised against policies.*

#### Check who you are and when a key was used

```bash
aws sts get-caller-identity
```

*Run on the NAS to confirm the tool really uses the backup-agent key.*

```plaintext
{
    "UserId": "AIDA4EXAMPLE9ZXCVBN34",
    "Account": "111122223333",
    "Arn": "arn:aws:iam::111122223333:user/backup-agent"
}
```

```bash
aws iam get-access-key-last-used --access-key-id AKIA4EXAMPLEBK7Q2MZD
```

*Run from an admin session. backup-agent itself has no IAM permissions.*

```plaintext
{
    "UserName": "backup-agent",
    "AccessKeyLastUsed": {
        "LastUsedDate": "2026-11-17T22:10:00+00:00",
        "ServiceName": "s3",
        "Region": "ap-south-1"
    }
}
```

#### Rotate without downtime

The two key limit exists so you can rotate safely: create the new key, switch the tool to it, mark the old one inactive, watch for errors, then delete it.

```bash
aws iam create-access-key --user-name backup-agent
aws iam update-access-key --user-name backup-agent \
  --access-key-id AKIA4EXAMPLEBK7Q2MZD --status Inactive
aws iam delete-access-key --user-name backup-agent \
  --access-key-id AKIA4EXAMPLEBK7Q2MZD
```

*Run the last command only after a few days with no errors. An inactive key can be switched back on; a deleted key cannot.*

---

## 6. Auditing Users With the Credential Report

The credential report is a CSV listing every user, including root, with password, MFA and access key status. It is the fastest way to find shared or forgotten users.

```bash
aws iam generate-credential-report
aws iam get-credential-report --query Content --output text \
  | base64 --decode \
  | cut -d, -f1,4,8,9,11 \
  | column -s, -t
```

*Columns: user, password_enabled, mfa_active, access_key_1_active, access_key_1_last_used_date. Run the first command again if the report is still being generated.*

```plaintext
user                password_enabled  mfa_active  access_key_1_active  access_key_1_last_used_date
<root_account>      not_supported     true        false                N/A
advik.rao           true              true        false                N/A
backup-agent        false             false       true                 2026-11-17T22:10:00+00:00
deploy-admin        true              false       true                 2026-08-18T03:12:00+00:00
```

One glance shows the problem: `deploy-admin` has a password without MFA and an active key. Human users should show MFA true and no keys; program users should show no password.

---

## 7. Users as Code With Terraform

```hcl
resource "aws_iam_user" "advik" {
  name = "advik.rao"
  path = "/platform/"

  tags = {
    team = "platform"
  }
}

resource "aws_iam_user_policy_attachment" "advik_readonly" {
  user       = aws_iam_user.advik.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}
```

*Users in code get reviewed in pull requests, and a removed block removes the user on the next apply.*

Avoid creating access keys in Terraform. The secret ends up in the state file, which is plain JSON.

---

## 8. Advik's Account, Fixed Properly

1. **Contain:** deactivated the leaked key, terminated the mining instances in all four Regions and contacted AWS Support about the charges.
2. **Lock root:** confirmed root had MFA and no access keys.
3. **One user per person:** created 14 named users with temporary passwords and required MFA at first sign in.
4. **One user per tool:** created `backup-agent` with a narrow policy, the only user with an access key.
5. **Move CI off keys:** switched the GitHub Actions pipeline to an IAM role through OIDC, so it never holds a long term key.
6. **Retire the shared user:** deleted `deploy-admin` after a week of seeing no use in the credential report.

Three months later, a developer accidentally deleted a staging queue. CloudTrail named `sneha.k` within a minute, the queue was recreated, and nobody had to guess.

> 💡 **What changed**
> 
> The permissions in the account were roughly the same. What changed was identity: every action now has one owner, people use passwords with MFA, and the single long term key that remains can only do one job from one place.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a new IAM user has zero permissions until a policy allows something.
- Reality: sharing one user hides who did what and makes offboarding impossible.
- Reality: people need passwords and MFA; access keys are for programs that cannot use roles.
- Reality: inside AWS, roles give temporary credentials, which are safer than any user key.

**❌ Cons**

- Myth: creating a user gives it basic access to the account.
- Myth: one shared admin user is fine for a small team.
- Myth: every developer needs their own access keys.
- Myth: an EC2 instance or CI job needs an IAM user to call AWS.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using root for daily work | One mistake or leak exposes everything, including billing | Lock root with MFA and use named users or Identity Center |
| Keys in .env files committed to Git | Leaked keys are abused within minutes | Use roles, or a secret store, and scan repositories |
| Never rotating keys | An old leaked key works for years | Rotate on a schedule using the two key slot |
| No MFA on console users | A phished password is enough to sign in | Require MFA for every human user |
| Deleting a user without checking use | A forgotten script breaks at 2 AM | Deactivate keys first and watch last used dates |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an IAM user? | Identity for one person or program, long term credentials, no permissions by default |
| IAM user vs IAM role? | Long term keys versus temporary credentials; roles for workloads and cross account |
| How do you rotate an access key? | Second key slot, switch, deactivate, monitor last used, delete |
| A key leaked on GitHub. What now? | Deactivate, check CloudTrail by key ID, clean up resources, replace with a role |
| How do you find risky users? | Credential report: MFA off, old keys, unused passwords |

#### A weak answer and a strong one

> An IAM user is a login for AWS. You create one and give it admin access so the person can work.

> An IAM user is an identity for one person or program with long term credentials and no permissions until a policy grants them. I give humans a password with MFA and no keys, and I give programs keys only when they run outside AWS and cannot use a role. At my last company we replaced a shared admin user with named users and moved CI to an OIDC role after a key leaked.

---

## 11. Try This Today

In your own account, about 20 minutes, with no cost because IAM is free:

- **Create:** a user called `lab-reader` with a console password and attach the AWS managed `ReadOnlyAccess` policy.
- **Sign in:** as that user in a private browser window, add an MFA device, and try to stop an instance to see AccessDenied.
- **Audit:** run the credential report command above and read every column for your users.
- **Clean up:** delete the login profile, detach the policy and delete the user with `aws iam delete-user`.

---

## 12. Key Takeaways

- An IAM user is one identity for one person or program, with no permissions until a policy grants them.
- Never share users. Shared identities make CloudTrail useless and offboarding impossible.
- Humans get passwords with MFA; access keys are only for programs that cannot use a role.
- Rotate keys with the second slot, and use the credential report to find risky users.
- Next up is **IAM Groups**, which shows how to give many users the same permissions once instead of one by one.
