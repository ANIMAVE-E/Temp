# Temporary Credentials

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-temporary-credentials

Aarav was a backend engineer at a cloud kitchen startup in Hyderabad that ran 12 food brands out of 40 kitchens. On a Saturday night at 11:40 PM, an intern pushed a small menu service to a public GitHub repository. The `.env` file went with it, and inside sat an access key starting with `AKIA` that had admin rights on the company's only AWS account.

Bots that scan GitHub found it within minutes. By 1 AM there were 64 large instances mining cryptocurrency across six Regions. AWS emailed a warning about an exposed key, but nobody read email that late. Aarav woke up to a billing alert at 7 AM, killed the key, and spent the weekend terminating instances. The damage was ₹4.1 lakh, and the key had been created two years earlier and never rotated. The founder asked one question on Monday: "Why do we have keys that live forever?"

![Map of this topic. A black header node, Temporary Credentials, points to six parts. Three parts and expiry, ASIA key, secret and token. Pipelines, GitHub OIDC. Servers, instance metadata. Credential chain, who wins and how refresh works. People, Identity Center login. And interview questions, what they really ask.](../images/aws-temporary-credentials/1796033156641-487220688.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Temporary Credentials Are

> 💡 **In one line**
> 
> Temporary credentials are short lived AWS keys, an access key ID, a secret key and a session token, that AWS STS issues for a role or federated user and that stop working on their own after minutes or hours.

Every AWS API call is signed with a key. A long term access key belongs to an IAM user and works until someone deletes it. A temporary credential belongs to a **session**. Something asked AWS Security Token Service (STS) for it, STS checked who was asking, and it handed back keys with an expiry time printed on them.

That expiry is the whole point. A leaked temporary key is a problem for an hour or so, not for two years. And because servers, pipelines and people can all get fresh temporary keys automatically, nobody needs to store a permanent key anywhere.

---

## 2. Long-Term Keys vs Temporary Credentials

|  | Long term access key | Temporary credentials |
|---|---|---|
| Key ID prefix | AKIA | ASIA |
| Parts | Access key ID and secret | Access key ID, secret and session token |
| Belongs to | An IAM user | A role session or federated session |
| Lifetime | Until deleted | Usually 15 minutes to 12 hours |
| Rotation | Manual, often forgotten | Automatic, tools fetch new ones |
| If leaked | Works until someone notices | Stops working at expiry |

All three parts must travel together. Tools read them from these environment variables:

```bash
aws configure export-credentials --profile kitchen-dev --format env
```

*AWS CLI v2 prints the current session's keys as export lines. Handy for tools that only read environment variables.*

```plaintext
export AWS_ACCESS_KEY_ID=ASIAQX7EXAMPLE4KD2M
export AWS_SECRET_ACCESS_KEY=9fJx0EXAMPLEsecretKEYvalue/Qp2LmN8rT
export AWS_SESSION_TOKEN=IQoJb3JpZ2luX2VjEXAMPLE...
export AWS_CREDENTIAL_EXPIRATION=2026-11-30T14:05:11+00:00
```

*Example output with shortened values; yours will differ.*

Two errors you will see often. Forget the session token and AWS rejects the key. Use the keys after expiry and AWS says so plainly.

```plaintext
An error occurred (InvalidClientTokenId) when calling the GetCallerIdentity operation: The security token included in the request is invalid.

An error occurred (ExpiredToken) when calling the GetCallerIdentity operation: The security token included in the request is expired
```

*First error: ASIA key sent without its session token. Second error: the session has expired.*

---

## 3. Where Temporary Credentials Come From

You rarely ask STS for keys by hand. AWS services do it for you.

![Three sources sit side by side at the top: EC2 or ECS with a role on the server, an engineer running aws sso login, and GitHub Actions with an OIDC token. All three lead down to AWS STS, highlighted in yellow, which checks the role trust. STS returns temporary credentials: an ASIA key, a secret and a session token. These lead to a black node: they expire on their own and tools refresh them.](../images/aws-temporary-credentials/1796033157955-881699111.png)

*Servers, people and pipelines all end up with the same kind of short lived key.*

| Where code runs | How it gets temporary credentials | Typical lifetime |
|---|---|---|
| EC2 instance | Instance profile role, served by instance metadata | A few hours, rotated automatically |
| ECS task | Task role, served by the container credentials endpoint | Rotated automatically |
| Lambda function | Execution role, injected as environment variables | Managed by Lambda, refreshed for you |
| EKS pod | EKS Pod Identity or IAM roles for service accounts | Rotated automatically |
| Engineer laptop | IAM Identity Center with aws sso login | 1 to 12 hours, set on the permission set |
| CI pipeline | OIDC token swapped through AssumeRoleWithWebIdentity | 1 hour by default |

---

## 4. On EC2: The Instance Metadata Service

When an EC2 instance has an IAM role attached through an instance profile, the instance metadata service at `169.254.169.254` hands out that role's temporary keys. The AWS SDKs and CLI read them automatically. Here is what they do under the hood, using IMDSv2, which needs a session token first.

```bash
#!/usr/bin/env bash
set -euo pipefail
base="http://169.254.169.254/latest"
token=$(curl -sS -X PUT "$base/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
role=$(curl -sS -H "X-aws-ec2-metadata-token: $token" "$base/meta-data/iam/security-credentials/")
curl -sS -H "X-aws-ec2-metadata-token: $token" "$base/meta-data/iam/security-credentials/$role"

```

*show-role-creds.sh: run on the instance itself. Passes shellcheck.*

```plaintext
{
  "Code": "Success",
  "LastUpdated": "2026-11-30T08:14:02Z",
  "Type": "AWS-HMAC",
  "AccessKeyId": "ASIAQX7EXAMPLE4KD2M",
  "SecretAccessKey": "9fJx0EXAMPLEsecretKEYvalue/Qp2LmN8rT",
  "Token": "IQoJb3JpZ2luX2VjEXAMPLE...",
  "Expiration": "2026-11-30T14:38:41Z"
}
```

*On an Amazon Linux 2023 instance with a role attached the output looks like this; values here are shortened examples.*

AWS makes new credentials available before the old ones expire, so a long running app never sees a gap as long as it lets the SDK fetch them. Make IMDSv2 mandatory so a server side request forgery bug cannot simply GET the keys:

```bash
aws ec2 modify-instance-metadata-options --instance-id i-0a1b2c3d4e5f67890 --http-tokens required --http-endpoint enabled
```

---

## 5. For People: IAM Identity Center

Engineers should not hold access keys either. With IAM Identity Center, each person signs in through a browser and the CLI caches temporary keys for the role chosen in a permission set.

```plaintext
[profile kitchen-dev]
sso_session = kitchenco
sso_account_id = 444455556666
sso_role_name = DeveloperAccess
region = ap-south-1

[sso-session kitchenco]
sso_start_url = https://kitchenco.awsapps.com/start
sso_region = ap-south-1
sso_registration_scopes = sso:account:access
```

*~/.aws/config: created by aws configure sso, or written by hand.*

```bash
aws sso login --profile kitchen-dev
aws s3 ls --profile kitchen-dev
```

```plaintext
Attempting to automatically open the SSO authorization page in your default browser.
Successfully logged into Start URL: https://kitchenco.awsapps.com/start
2025-03-14 10:22:41 kitchenco-menu-site
2025-06-02 18:05:13 kitchenco-order-exports
```

*Typical AWS CLI v2 output after approving the login in the browser.*

When the session ends, the next command fails with a clear message and the engineer runs `aws sso login` again. Leaving the company means disabling one identity, and every account access ends with it.

---

## 6. For Pipelines: GitHub Actions with OIDC

The cleanest fix for CI is to store no AWS secret in GitHub at all. GitHub issues a signed OIDC token for each job, and AWS swaps it for temporary keys if the role's trust policy accepts that repository and branch.

```yaml
name: deploy-menu-site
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
          role-to-assume: arn:aws:iam::444455556666:role/GitHubDeployRole
          aws-region: ap-south-1
      - run: aws sts get-caller-identity
      - run: aws s3 sync ./dist s3://kitchenco-menu-site --delete

```

*.github/workflows/deploy.yml: passes actionlint and yamllint. The id-token: write permission lets the job request an OIDC token.*

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::444455556666:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:kitchenco/menu-site:ref:refs/heads/main"
        }
      }
    }
  ]
}
```

*Trust policy on GitHubDeployRole. Only the main branch of kitchenco/menu-site can assume it.*

> **Note**
> 
> The sub condition is the real security control. A trust policy that accepts repo:kitchenco/* lets every repository in the organisation deploy, and one that skips the condition entirely is far worse.

---

## 7. How Tools Find and Refresh Credentials

The CLI and SDKs look for credentials in a fixed order and stop at the first match. Most "why is it using the wrong account" bugs come from forgetting this.

![Credential lookup order in two rows. Top row: 1, environment variables starting with AWS_. 2, profile settings for a role or SSO. 3, the shared credentials and config files in ~/.aws. Bottom row: 4, container credentials from the ECS task role. 5, instance metadata for the EC2 role, highlighted in yellow. Then a black node: first match wins and the rest are ignored.](../images/aws-temporary-credentials/1796033158887-648623851.png)

*A simplified view of the AWS CLI v2 lookup order. A stray environment variable beats everything else.*

Tools that use these providers also refresh. The SDK notices that expiry is near and fetches new keys from the same source. Problems start when code copies keys once into a static client and keeps it for hours.

#### Cutting off a session early

You cannot delete a temporary key. If one leaks, open the role in the IAM console and use **Revoke active sessions**. IAM adds an inline policy named `AWSRevokeOlderSessions` that denies every action for sessions issued before that moment. New sessions keep working.

> 💡 **Why short lived wins**
> 
> Security teams cannot promise that a key will never leak. They can promise that a leaked key will be useless soon. Temporary credentials turn a two year problem into a one hour problem.

---

## 8. Aarav's Fix, Step by Step

1. **Inventory:** the IAM credential report showed 17 active access keys, 9 of them older than a year.
2. **Servers first:** each EC2 app got an instance profile role, IMDSv2 was made required, and the keys were removed from `.env` files.
3. **People next:** IAM Identity Center was enabled with two permission sets, ReadOnly and Developer, both with a 4 hour session.
4. **Pipelines:** GitHub Actions moved to OIDC with a trust policy pinned to each repository's main branch. Repository secrets for AWS were deleted.
5. **Switch off:** remaining keys were deactivated for a week to catch anything still using them, then deleted.
6. **Guardrail:** the AWS Config managed rule access-keys-rotated flags any access key older than 90 days.

Two months later a junior engineer accidentally printed the environment in a CI log, session token and all. Aarav checked the expiry in the log: 47 minutes left. By the time the security channel finished discussing it, the keys were already dead. Long term keys in the account: zero.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: temporary keys still need least privilege, because they can do real damage before they expire.
- Reality: instance profiles, task roles and OIDC all refresh keys without any code from you.
- Reality: you can revoke role sessions early with Revoke active sessions.

**❌ Cons**

- Myth: temporary keys are harmless, so the role can have admin rights.
- Myth: short lived keys mean writing your own refresh logic everywhere.
- Myth: a leaked session is out of your control until it expires.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying ASIA keys without the session token | Every call fails with InvalidClientTokenId | Always set AWS_SESSION_TOKEN too |
| Old AWS_ACCESS_KEY_ID left in the shell | It silently beats your profile and hits the wrong account | Run unset, then aws sts get-caller-identity |
| Building a client once with fixed keys | Jobs fail with ExpiredToken after an hour | Let the SDK provider refresh credentials |
| Leaving IMDSv1 enabled | An SSRF bug can read the role keys | Set http-tokens to required |
| OIDC trust without a sub condition | Any repository can assume the deploy role | Pin repo and branch in the condition |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Long term vs temporary credentials? | AKIA vs ASIA, session token, expiry, no manual rotation |
| How does an app on EC2 get credentials? | Instance profile role, IMDSv2, SDK fetches and refreshes |
| How do you give CI access without secrets? | OIDC provider, AssumeRoleWithWebIdentity, sub condition |
| A temporary key leaked. What now? | Revoke active sessions on the role, then find the cause |
| Why does a script hit the wrong account? | Credential chain order, stray environment variables |

#### A weak answer and a strong one

> Temporary credentials are keys that expire, so they are more secure than normal keys.

> Temporary credentials come from STS: an ASIA key ID, a secret and a session token with an expiry. EC2 gets them through the instance profile and IMDSv2, people through IAM Identity Center, and GitHub Actions through OIDC, so nobody stores a permanent key. If one leaks, I revoke active sessions on the role. In my last team this took us from 17 access keys to zero.

---

## 11. Try This Today

- **Check your keys:** run `aws iam list-access-keys` and note any key starting with AKIA.
- **Launch a free tier instance:** attach a role with `AmazonS3ReadOnlyAccess`, then run the IMDSv2 script above and read the Expiration field.
- **Prove there are no keys:** run `aws s3 ls` on the instance with no `~/.aws` folder at all; it works through the role.
- **Break it on purpose:** export an ASIA key without the session token and read the error, then unset it.

---

## 12. Key Takeaways

- Temporary credentials have three parts, an ASIA key ID, a secret and a session token, plus an expiry.
- EC2, ECS, Lambda, EKS, Identity Center and GitHub OIDC all hand out temporary keys automatically.
- Tools look for credentials in a fixed order, and the first match wins.
- Let the SDK refresh credentials instead of copying keys into code.
- Revoke active sessions on a role when a temporary key leaks.
- Next up is **STS**, which looks at the service that issues every one of these keys, its API calls, session limits and session policies.
