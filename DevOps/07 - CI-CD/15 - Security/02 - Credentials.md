# Credentials

*CI/CD › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-credentials

Anika had joined a logistics startup in Pune as its second DevOps engineer. The company ran 14 services on AWS, and every one of them deployed through GitHub Actions. On a Friday evening, right in the middle of a planned release, all 14 pipelines failed within ten minutes of each other with the same message: `InvalidClientTokenId`. Customers could still use the app, but the release that fixed a billing bug for 3,000 shopkeepers was stuck.

It took three hours to find the cause. Every pipeline used one pair of AWS access keys that belonged to an IAM user called `rahul-admin`. Rahul had left the company the week before, and the offboarding checklist deleted that user. The key was 1,200 days old, had `AdministratorAccess`, and had been pasted into the secrets of 22 repositories. Nobody had chosen that design. It had simply grown. Anika fixed the release by creating a new key that night, and then decided to fix the real problem: what identity the pipelines use, and how long it lives.

![Map of this topic. A black header node called Credentials points to six parts. What a credential is, the identity a pipeline uses. OIDC federation, no stored cloud keys. Kinds of credentials, keys, tokens, SSH and apps. Auditing old keys, by age and last use. Static vs short lived, why lifetime matters. Interview questions, what they really ask.](../images/ci-cd-credentials/1796023120749-456417542.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pipeline Credential Really Is

> 💡 **In one line**
> 
> A pipeline credential is the proof of identity a CI/CD job presents to another system, such as a cloud account, a registry or a server, so that system knows who is calling and what that caller may do.

The previous topic covered how to store a secret safely. This topic asks a different question: **whose identity is the pipeline using, and for how long?** A secret stored perfectly in a vault is still dangerous if it belongs to a person, never expires and can do everything.

Every credential has three properties worth checking. The **owner** is the identity behind it, a person or a machine. The **scope** is what it can touch. The **lifetime** is how long it stays valid if someone copies it. Anika's old key failed all three: owned by one person, admin scope, and no expiry at all.

---

## 2. The Kinds of Credentials a Pipeline Uses

Most pipelines juggle several types at once. Knowing each one by name makes audits much faster.

| Credential type | Typical example | Lifetime | Main risk |
|---|---|---|---|
| Cloud access keys | AWS access key ID and secret key for an IAM user | Until someone deletes it | Leaks stay valid for years |
| Personal access token | A GitHub PAT used to push tags or open PRs | Up to its expiry date, sometimes none | Tied to one person's account and access |
| Service account key | A Google Cloud JSON key file | Until deleted | Long lived file that is easy to copy |
| SSH deploy key | Key pair that lets a job pull one repo or log in to a server | Until removed | Often shared across many jobs |
| Built in job token | GITHUB_TOKEN or CI_JOB_TOKEN | Ends with the job | Too broad if permissions are left wide |
| GitHub App token | Installation token for a bot app | One hour | Low, if the app's permissions are narrow |
| OIDC federated token | JWT exchanged for temporary cloud credentials | Minutes to one hour | Low, if the trust policy is strict |

Notice the pattern. The top of the table is long lived and stored somewhere. The bottom is short lived and created on demand. Good credential design moves your pipelines down this table.

---

## 3. Static vs Short Lived: Why Lifetime Matters

A **static credential** is created once and stored. If it leaks through a build log, a forked PR, a laptop backup or a compromised third party action, the attacker can use it for as long as it exists. In Anika's case that was more than three years.

A **short lived credential** is minted for one job and dies soon after. GitHub's `GITHUB_TOKEN` stops working when the job finishes. AWS temporary credentials from STS carry an expiry time and a session token. Even if one leaks, the window to misuse it is small.

The best version of short lived is **OIDC federation**, also called workload identity federation. The CI platform signs a token that says exactly which repository, branch or environment the job comes from. The cloud provider checks that token against a trust policy you wrote, and hands back temporary credentials. No cloud secret is stored in GitHub at all.

![OIDC flow in two rows. First row: the job starts with id-token write permission, GitHub OIDC signs a JWT, and AWS STS receives an AssumeRoleWithWebIdentity call, highlighted yellow. Second row: the trust policy, where aud and sub must match, highlighted yellow, then temporary keys valid for one hour, then the deploy runs with nothing stored, shown in black.](../images/ci-cd-credentials/1796023121525-347560661.png)

*The job proves where it comes from, and the cloud decides what it may do.*

---

## 4. OIDC Federation From GitHub Actions to AWS

This is the setup Anika moved all 14 services to. It has three parts: register GitHub as an identity provider once per AWS account, create a role with a trust policy, and let the workflow assume it.

#### Step 1: register the provider (once per account)

```bash
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com
```

*The URL is GitHub's OIDC issuer. The client ID is the audience AWS expects inside the token.*

#### Step 2: a trust policy that names one repo and one environment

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
          "token.actions.githubusercontent.com:sub": "repo:shipfast/web:environment:production"
        }
      }
    }
  ]
}
```

*Attach this as the trust policy of a role called gha-deploy-prod. The sub condition is the important line.*

The `sub` claim says where the job came from. `repo:shipfast/web:environment:production` means only jobs in the `shipfast/web` repository that run in the `production` environment can assume this role. A fork, another repo or a feature branch job gets a different `sub` and is refused.

#### Step 3: the workflow

```yaml
name: deploy-prod

on:
  push:
    branches: [main]

permissions:
  contents: read
  id-token: write

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-deploy-prod
          aws-region: ap-south-1
      - run: aws sts get-caller-identity
      - run: aws s3 sync ./dist s3://shipfast-web-prod --delete
```

*id-token: write lets the job request an OIDC token. There is no AWS secret anywhere in this file or in the repo settings.*

In the job log, `aws sts get-caller-identity` proves which identity is active. It looks like this; your account and IDs will differ.

```plaintext
{
    "UserId": "AROAQ3EGRT5KH2XWZ7Q4M:GitHubActions",
    "Account": "123456789012",
    "Arn": "arn:aws:sts::123456789012:assumed-role/gha-deploy-prod/GitHubActions"
}
```

The ARN starts with `assumed-role`, not `user`. That single word tells you the job runs on temporary credentials. `GitHubActions` is the default session name the action sets.

---

## 5. The Same Idea on GitLab, Azure and Google Cloud

Every major CI platform and cloud now supports this pattern. On GitLab CI you request a token with `id_tokens`, and the AWS CLI picks it up through standard environment variables.

```yaml
deploy-prod:
  stage: deploy
  image:
    name: amazon/aws-cli:2.22.0
    entrypoint: [""]
  id_tokens:
    AWS_ID_TOKEN:
      aud: sts.amazonaws.com
  variables:
    AWS_ROLE_ARN: arn:aws:iam::123456789012:role/gitlab-deploy-prod
    AWS_DEFAULT_REGION: ap-south-1
  script:
    - echo "$AWS_ID_TOKEN" > /tmp/web-identity-token
    - export AWS_WEB_IDENTITY_TOKEN_FILE=/tmp/web-identity-token
    - export AWS_ROLE_SESSION_NAME="gitlab-$CI_PIPELINE_ID"
    - aws sts get-caller-identity
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
```

*When AWS_ROLE_ARN and AWS_WEB_IDENTITY_TOKEN_FILE are set, the AWS CLI calls AssumeRoleWithWebIdentity by itself.*

| Cloud | What it is called | Pipeline side |
|---|---|---|
| AWS | IAM OIDC identity provider plus an IAM role | aws-actions/configure-aws-credentials with role-to-assume |
| Azure | Federated identity credential on a Microsoft Entra app or managed identity | azure/login with client-id, tenant-id and subscription-id |
| Google Cloud | Workload Identity Federation pool and provider | google-github-actions/auth with workload_identity_provider |
| Kubernetes | ServiceAccount tokens, short lived and audience bound | Projected token, or cloud federation for the cluster |

> **Note**
> 
> Federation does not remove every secret. A Docker Hub login, a Slack webhook or a payment gateway sandbox key may still need a stored secret. The goal is that the most powerful credentials, your cloud accounts, are never stored.

---

## 6. Auditing the Credentials You Already Have

Before migrating, Anika needed a list of what existed. For AWS, two read only calls tell you the age of every key and when it was last used.

```bash
#!/usr/bin/env bash
set -euo pipefail
user="ci-deploy"
aws iam list-access-keys --user-name "$user" \
  --query 'AccessKeyMetadata[].[AccessKeyId,Status,CreateDate]' --output table
for key in $(aws iam list-access-keys --user-name "$user" --query 'AccessKeyMetadata[].AccessKeyId' --output text); do
  aws iam get-access-key-last-used --access-key-id "$key" \
    --query 'AccessKeyLastUsed.[LastUsedDate,ServiceName]' --output text
done
```

*audit-keys.sh: lists each access key for one IAM user with its creation date, then when and where it was last used.*

Run against an old CI user, the output looks like this; your keys and dates will differ.

```plaintext
--------------------------------------------------------------------
|                          ListAccessKeys                          |
+-----------------------+---------+--------------------------------+
|  AKIAQ3EGRT5KXP7LMN2D |  Active |  2023-08-14T06:21:43+00:00     |
+-----------------------+---------+--------------------------------+
2026-11-27T18:40:12+00:00	s3
```

A key created in August 2023 and used two days ago is live and old. The AWS **credential report** (`aws iam generate-credential-report` then `aws iam get-credential-report`) gives the same information for every IAM user at once as a CSV. On GitHub, the organisation settings list fine grained personal access tokens that have access to org repositories, so you can see who owns each one.

---

## 7. Anika's Migration, Step by Step

Anika could not switch 22 repositories in one night, so the migration ran over two weeks. The order matters: create the new path first, prove it works, and only then remove the old key.

1. **Inventory:** list every IAM user with access keys, every PAT in org repos and every secret name containing KEY or TOKEN.
2. **Register the provider:** add the GitHub OIDC provider to the staging and production AWS accounts.
3. **One role per environment:** `gha-deploy-staging` and `gha-deploy-prod`, each with a trust policy naming exact repos and environments.
4. **Switch one service:** change its workflow to `role-to-assume`, deploy staging, then production, and check `get-caller-identity` in the log.
5. **Roll out:** move the remaining 13 services, two or three per day.
6. **Deactivate, then delete:** set the old key to Inactive, wait a week for anything that breaks, then delete it and remove it from all 22 repos.
7. **Replace the PAT:** the release bot that pushed tags moved to a GitHub App, whose installation tokens expire after one hour.

When the next engineer left the company three months later, the offboarding checklist deleted their accounts and not a single pipeline noticed. That was the real proof that the fix worked.

![Decision flow for choosing a pipeline credential. First question, highlighted yellow: does the target trust OIDC tokens? If yes, use a federated identity with no secret stored at all, shown in black. If no, second question, also yellow: can it issue scoped, expiring tokens? If yes, use a dedicated bot token with narrow scope and short expiry. If no, use a machine user key kept in a vault and rotated often, shown in grey.](../images/ci-cd-credentials/1796023122737-447089239.png)

*Pick the highest option the target system supports.*

> 💡 **Who owns it?**
> 
> Ask this of every credential in your pipelines. If the honest answer is a person's name, the pipeline will break the day that person leaves, and the access will outlive the job they did.

---

## 8. Common Myths

**✅ Pros**

- Reality: a secret in the CI vault is safe at rest, but a leaked copy works anywhere until it expires.
- Reality: OIDC setup takes about an hour per account and removes key rotation work forever.
- Reality: GitHub masks known secret values in logs, but encoded or split copies can slip through.
- Reality: a machine identity per pipeline or environment keeps access working when people leave.

**❌ Cons**

- Myth: once a key is in GitHub secrets, it cannot leak.
- Myth: OIDC federation is only for large enterprises.
- Myth: log masking means printing secrets is harmless.
- Myth: using the team lead's token is fine because they trust the pipeline.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a personal PAT or IAM user | Pipelines break when that person leaves or changes role | Use a GitHub App, bot account or federated role |
| One key for every repo and environment | A leak in one place exposes production everywhere | One identity per environment, ideally per pipeline |
| Trust policy with sub set to repo:org/* | Any repo in the org, including a new test repo, can assume prod | Match exact repo and environment in sub |
| Forgetting id-token: write | The job fails with an error about fetching the OIDC token | Grant it at workflow or job level |
| Deleting the old key on day one | A forgotten cron job or script breaks with no warning | Set it Inactive first, watch, then delete |

---

## 10. Interview Questions on This Topic

Credential questions come up in DevOps, platform and cloud security interviews, often after a question about secrets.

| Question | What a strong answer includes |
|---|---|
| Why avoid long lived keys in CI? | Leak window, no expiry, hard rotation, often over scoped |
| How does OIDC federation work? | Signed JWT from the CI platform, cloud checks aud and sub, returns temporary credentials |
| What is the sub claim used for? | Restricting a role to a specific repo, branch or environment |
| What replaces a personal access token? | GitHub App installation tokens or a dedicated bot account with narrow scope |
| How do you find stale credentials? | Credential report, last used date, key age, and secrets inventory |

#### A weak answer and a strong one

> We keep our AWS keys in GitHub secrets, so they are secure, and we rotate them when needed.

> Our deploy jobs do not store AWS keys at all. GitHub Actions requests an OIDC token, and an IAM role trusts only our repo and the production environment through the sub claim, so STS returns credentials that expire in an hour. The release bot uses a GitHub App instead of a PAT. When I joined, one admin key from an ex employee ran 14 pipelines, and moving to this setup meant offboarding never breaks a deploy again.

The second answer names the mechanism, the exact control that limits it and a real problem it solved. That gives the interviewer good follow up material.

---

## 11. Try This Today

You can build the full OIDC flow for free in about 45 minutes.

- **Create a test repo:** a public or private GitHub repository with an `environment` called `dev`.
- **Set up AWS:** in a free tier account, add the GitHub OIDC provider and a role whose trust policy names `repo:YOUR_USER/YOUR_REPO:environment:dev`. Attach only `ReadOnlyAccess` for now.
- **Write the workflow:** copy the deploy workflow above, keep only the checkout, credentials and `get-caller-identity` steps, and run it.
- **Break it on purpose:** change the environment name in the workflow to `test` and run again. Read the AccessDenied error, then explain in one sentence why it failed.

---

## 12. Key Takeaways

- A pipeline credential has an owner, a scope and a lifetime; check all three.
- Never let a pipeline depend on a person's key or token.
- OIDC federation lets GitHub Actions, GitLab and others get temporary cloud credentials with nothing stored.
- The sub condition in the trust policy decides which repo and environment may assume a role.
- Audit key age and last used dates, and retire old keys by deactivating before deleting.
- Next up is **Least Privilege**, which shows how to cut each of these identities down to exactly the permissions its job needs.
