# Credential Management

*Security (DevSecOps) › CI/CD Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-credential-management

Vanya joined a health tech company in Hyderabad as its second platform engineer. In the first week, a security questionnaire from a hospital client asked a simple thing: list every credential your CI/CD system uses, who owns it and when it was last rotated. Vanya opened the AWS console and found an IAM user called `jenkins-deploy` with one access key. It was created in October 2021, it had `AdministratorAccess`, and it was pasted into 23 Jenkins jobs and four GitHub repositories.

Then it got worse. A contractor who had left eight months earlier had full admin on that Jenkins server, so they could have copied the key at any time. Rotating it meant updating 23 jobs by hand, and nobody knew which of them were still in use. The first attempt broke the nightly billing export for 4,000 clinics, and the team rolled back at 1 AM. The questionnaire was due in ten days.

![Map of this topic. A black header node reads Credential Management and points to a dashed box with six parts. Pipeline credentials, keys, tokens and deploy keys. OIDC federation, no stored cloud keys. The lifecycle, create to revoke. Scoping roles, one repo and one environment. Finding old keys, credential reports and last used dates. Interview questions, what they really ask.](../images/security-devsecops-credential-management/1796026405464-370559365.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Credential Management Means in CI/CD

> 💡 **In one line**
> 
> Credential management is deciding which identity each pipeline uses, giving it only the access it needs for as short a time as possible, and being able to rotate or revoke it at any moment without breaking anything.

A **credential** is anything that proves who the pipeline is: a cloud access key, a container registry token, an SSH deploy key, a GitHub token, a kubeconfig. A **secret** is the wider term that also covers database passwords and API keys used by the app itself. This topic is about the pipeline's own identity. The next one covers how secrets reach a running job.

Good credential management answers four questions for every pipeline: who is this identity, what can it do, how long does it live, and who can turn it off. If you cannot answer them in a minute, you have Vanya's problem.

> The safest credential is the one that does not exist until the job starts and stops working when the job ends.

---

## 2. The Credentials a Pipeline Uses

| Credential | Typical use | Better option today |
|---|---|---|
| AWS access key and secret key | Deploying to AWS from CI | OIDC role with temporary credentials |
| Azure service principal secret | Deploying to Azure | Workload identity federation on an app registration or managed identity |
| GCP service account JSON key | Deploying to Google Cloud | Workload Identity Federation |
| GitHub personal access token | Cross repo checkout, releases | A GitHub App with installation tokens that expire in one hour |
| Registry password | Pushing images | Cloud registry login through the OIDC role, or a scoped robot account |
| SSH private key | Deploying to a VM | SSM Session Manager or short lived SSH certificates |

Notice the pattern in the last column. Every better option swaps a long lived secret that someone has to copy and store for a short lived credential issued on demand. All three big clouds and GitHub, GitLab, Azure DevOps, Bitbucket and CircleCI support this kind of federation.

---

## 3. The Credential Lifecycle

Every credential goes through the same six stages. Most incidents happen because a team handles the first two and forgets the last two.

![Credential lifecycle in two rows. Top row from left: Create, one per pipeline. Scope, highlighted yellow, one repo and few actions. Store, in a vault or nothing at all. An arrow leads to the bottom row: Use, short lived at runtime. Rotate, highlighted yellow, automatic and scheduled. Revoke in black, when unused or leaked.](../images/security-devsecops-credential-management/1796026406250-521603006.png)

*Create and scope get attention. Rotate and revoke are where teams usually fail.*

- **Create:** one identity per pipeline, never a person's account. If an engineer leaves, nothing should break.
- **Scope:** the exact actions on the exact resources, for one repository and one environment.
- **Store:** in a secret manager if it must exist at all. With OIDC there is nothing to store.
- **Use:** fetched at runtime and never written to disk, logs or artifacts.
- **Rotate:** on a schedule by automation, so it is boring and not a 1 AM rollback.
- **Revoke:** the moment it is unused, leaked, or its owner changes teams.

---

## 4. Finding the Credentials You Already Have

You cannot manage what you have not listed. On AWS, the IAM credential report shows every user, their access keys and when each key was last used. This read only script prints every active first access key with its rotation and last used dates.

```bash
#!/usr/bin/env bash
set -euo pipefail

until [ "$(aws iam generate-credential-report --query State --output text)" = "COMPLETE" ]; do
  sleep 2
done

aws iam get-credential-report --query Content --output text | base64 --decode > report.csv

awk -F, 'NR > 1 && $9 == "true" { print $1, $10, $11 }' report.csv | sort -k2
```

*Columns 9, 10 and 11 of the report are access_key_1_active, access_key_1_last_rotated and access_key_1_last_used_date. The script passes shellcheck.*

On an account like Vanya's the output looks like this; your users and dates will differ.

```plaintext
jenkins-deploy 2021-10-04T06:12:45+00:00 2026-11-27T09:14:00+00:00
gitlab-runner-old 2022-03-17T11:40:02+00:00 N/A
reports-cron 2024-06-02T08:20:11+00:00 2026-11-29T23:00:04+00:00
```

`N/A` in the last column means the key has never been used, so it can be deactivated today. For a single key, check where it was last used before you touch it.

```bash
aws iam get-access-key-last-used --access-key-id AKIAIOSFODNN7EXAMPLE
```

```plaintext
{
    "UserName": "jenkins-deploy",
    "AccessKeyLastUsed": {
        "LastUsedDate": "2026-11-27T09:14:00+00:00",
        "ServiceName": "s3",
        "Region": "ap-south-1"
    }
}
```

CloudTrail adds the detail: filter on that access key ID and you will see every API call and source IP, which tells you which Jenkins jobs really depend on it.

---

## 5. Replacing Stored Keys With OIDC

With OpenID Connect, the CI platform becomes an identity provider. The job asks GitHub for a signed token that says which repo, branch and environment it is running in. AWS checks that token against a trust policy and hands back credentials that expire on their own.

![OIDC flow from top to bottom. A deploy job that has id-token write permission. The GitHub OIDC provider signs a token containing the repo and environment. AWS STS receives it through AssumeRoleWithWebIdentity. A trust policy check, highlighted yellow, requires the aud and sub claims to match. At the bottom in black, temporary credentials that expire within one hour.](../images/security-devsecops-credential-management/1796026406874-693620612.png)

*No access key is stored anywhere. The trust policy decides which workflows may assume the role.*

Here is the Terraform Vanya used for one service. It registers GitHub as an identity provider and creates a role that only the `production` environment of one repository can assume.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:carenest/billing-api:environment:production"]
    }
  }
}

resource "aws_iam_role" "billing_api_deploy" {
  name                 = "gh-billing-api-prod-deploy"
  assume_role_policy   = data.aws_iam_policy_document.trust.json
  max_session_duration = 3600
}
```

*Passes `terraform fmt` and `terraform validate` with AWS provider 6.x. The role's permission policy, limited to ECR push and one ECS service, is attached separately.*

The workflow side is short. The job asks for `id-token: write` and names the role.

```yaml
jobs:
  deploy:
    runs-on: ubuntu-24.04
    environment: production
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: aws-actions/configure-aws-credentials@a03048d87541d1d9fcf2ecf528a4a65ba9bd7838
        with:
          role-to-assume: arn:aws:iam::111122223333:role/gh-billing-api-prod-deploy
          role-session-name: billing-api-${{ github.run_id }}
          aws-region: ap-south-1
      - run: aws sts get-caller-identity
```

*`role-session-name` puts the run ID into CloudTrail, so every API call traces back to one workflow run.*

```plaintext
{
    "UserId": "AROAEXAMPLEROLEID1234:billing-api-11893422051",
    "Account": "111122223333",
    "Arn": "arn:aws:sts::111122223333:assumed-role/gh-billing-api-prod-deploy/billing-api-11893422051"
}
```

---

## 6. Scoping: The sub Claim Does the Real Work

The `sub` claim in the token describes where the job runs. Your trust policy should match it as tightly as possible.

| sub value in the trust policy | Who can assume the role | Verdict |
|---|---|---|
| repo:carenest/billing-api:environment:production | Only jobs in that repo using the production environment | Best for deploys |
| repo:carenest/billing-api:ref:refs/heads/main | Any job in that repo running on main | Good for build roles |
| repo:carenest/billing-api:* | Any branch or pull request in that repo | Too broad for production |
| repo:carenest/* | Every repo in the organisation | Avoid |
| No sub condition | Any GitHub repository in the world | Never do this |

> **Note**
> 
> A trust policy without a sub condition lets any public GitHub repository assume your role. Search your account for roles that trust `token.actions.githubusercontent.com` and confirm every one of them has an exact sub condition.

---

## 7. When a Static Credential Cannot Be Avoided

Some tools still need a long lived token: an old on premises Jenkins, a third party SaaS API, a vendor registry. Then contain it.

- **Use a GitHub App, not a personal token:** installation tokens are scoped to chosen repos and expire after one hour.
- **If you must use a PAT:** make it fine grained, limited to the repos it needs, with an expiry date.
- **Machine identity:** create a dedicated service account owned by a team, never by a person.
- **One credential per pipeline and environment:** so revoking the staging token never breaks production.
- **Automated rotation:** for example AWS Secrets Manager rotation with a Lambda function, covered in the Secret Rotation topic.
- **Alerts:** turn on GitHub secret scanning with push protection so a token pasted into code is blocked before it lands.

---

## 8. Vanya's Cleanup

Vanya did not rotate the shared key again. Vanya removed the need for it, one pipeline at a time.

1. **List:** ran the credential report and a CloudTrail query on the key ID, which showed only 9 of the 23 jobs had called AWS in 90 days.
2. **Delete the dead:** disabled the 14 unused jobs and deactivated the never used `gitlab-runner-old` key.
3. **Federate:** created one OIDC role per service and environment with Terraform, each limited to its own ECR repository and ECS service.
4. **Migrate:** moved the 9 live pipelines to GitHub Actions with `id-token: write`, two per day, checking each deploy.
5. **Deactivate, then delete:** set the old key to inactive for one week, watched for errors, then deleted it and the `jenkins-deploy` user.
6. **Prevent a repeat:** added an AWS Config rule that flags access keys older than 90 days.

The questionnaire went back on day nine. The answer to "when was it last rotated" became "every deploy, because each credential lives for under an hour". When the hospital's auditor asked to see it, Vanya opened CloudTrail and showed a session name with the exact workflow run ID.

> 💡 **Why it worked**
> 
> Rotation hurt because one credential had 23 owners and no record of who used it. Giving each pipeline its own short lived identity made rotation automatic and made revoking one pipeline's access a one line change.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: OIDC removes the stored secret completely, so there is nothing to leak from CI settings.
- Reality: least privilege roles per pipeline are a few lines of Terraform each.
- Reality: a key used from an unknown IP still works until it is revoked, however strong it looks.
- Reality: deactivating first and deleting a week later makes rotation safe.

**❌ Cons**

- Myth: encrypted CI secrets are just as good as OIDC.
- Myth: one admin key for all pipelines is simpler to manage.
- Myth: a long random key is safe however old it is.
- Myth: rotation always breaks production.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a person's own keys in CI | Pipelines break when they leave, and access outlives them | Dedicated machine identity owned by a team |
| One credential shared by many pipelines | Rotation becomes a risky big bang change | One role per pipeline and environment |
| AdministratorAccess on the deploy role | A leaked job token can take over the account | Grant only the actions and resources the deploy needs |
| Wildcard sub like repo:org/* | Any repo or branch can assume the production role | Match the exact repo and environment |
| Deleting an old key first | Unknown dependants fail at 1 AM | Check last used, deactivate, wait, then delete |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does your pipeline authenticate to the cloud? | OIDC federation, temporary credentials, trust policy on sub and aud |
| How do you find unused credentials? | IAM credential report, last used data, CloudTrail by key ID |
| How would you rotate a key used by many jobs? | Map dependants, migrate one by one, deactivate before delete |
| PAT or GitHub App for automation? | GitHub App: repo scoped, one hour tokens, not tied to a person |
| What goes in an OIDC trust policy? | Federated principal, AssumeRoleWithWebIdentity, aud equals sts.amazonaws.com, exact sub |

#### A weak answer and a strong one

> We store the AWS keys as encrypted secrets in Jenkins and change them every year.

> Each pipeline has its own identity. On GitHub Actions we use OIDC, so the deploy job gets a one hour role whose trust policy only matches our repo's production environment, and its permissions cover one ECR repo and one ECS service. Where a static token is unavoidable it is a GitHub App or a scoped robot account in a secret manager with automated rotation. I also run the IAM credential report monthly to catch old keys.

The strong answer names the mechanism, shows how tightly it is scoped and covers the exception case honestly.

---

## 11. Try This Today

Set up keyless deploys from GitHub to AWS in about 40 minutes. IAM roles and OIDC providers cost nothing.

- **Create the provider:** in IAM, add an OpenID Connect identity provider with URL `https://token.actions.githubusercontent.com` and audience `sts.amazonaws.com`.
- **Create a role:** with a trust policy matching `repo:YOUR_USER/YOUR_REPO:ref:refs/heads/main` and only `s3:ListAllMyBuckets` permission.
- **Add a workflow:** with `id-token: write`, `configure-aws-credentials` and a step that runs `aws s3 ls`.
- **Break it on purpose:** push the same workflow on another branch and read the *Not authorized to perform sts:AssumeRoleWithWebIdentity* error. That failure is your trust policy working.

---

## 12. Key Takeaways

- Every pipeline should have its own identity, owned by a team and never by a person.
- Prefer OIDC federation: credentials appear when the job starts and expire on their own.
- Scope the trust policy with an exact sub claim, ideally repo plus environment.
- Find old credentials with the IAM credential report, last used data and CloudTrail.
- Rotate safely by mapping dependants, deactivating first and deleting later.
- Next up is **Secret Injection**, which shows how the secrets a job still needs reach it at runtime without landing in code, logs or images.
