# Roles

*Security (DevSecOps) › Identity & Access Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-roles

Esha was the only DevOps engineer at a logistics startup in Hyderabad that tracked about 4,000 delivery vans. Deployments ran from GitHub Actions, and the pipeline talked to AWS with an access key that belonged to an IAM user called `ci-deployer`. The key was two years old, had `AdministratorAccess`, and was pasted into the secrets of eleven repositories. Everyone knew it was not ideal. Nobody had time to change it.

Then a developer copied a working `.env` file into a public test repository on a Saturday afternoon. Automated scanners found the key within minutes. By the time AWS emailed about an exposed key and Esha woke up to the alerts, someone had launched 40 large GPU instances in a region the company never used. Six hours of crypto mining cost ₹3.8 lakh. Rotating the key took ten minutes, but updating eleven repositories and finding every place that used it took the whole weekend. Esha promised never to store a long lived AWS key in a pipeline again. The tool that makes that promise possible is the **role**.

![Map of this topic. A black header node labelled Roles points to six parts. What a role is, an identity without stored keys. Roles for machines, EC2, Lambda, pods and pipelines. Two policies, trust and permissions. Esha's OIDC fix, GitHub Actions with zero keys. Assuming a role, STS and session tokens. And interview questions, what they really ask.](../images/security-devsecops-roles/1796024227393-365912995.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Role Actually Is

> 💡 **In one line**
> 
> A role is an identity with permissions but no password or long lived keys of its own; a trusted user, service or pipeline assumes it and receives temporary credentials that expire on their own.

In the previous topic, groups gave permissions to people through standing membership. A role works differently. Nobody is a permanent member of a role. Instead, someone or something *assumes* it for a while, does the work and the credentials run out. In AWS the AWS Security Token Service, called **STS**, hands out those temporary credentials.

Roles solve two problems at once. Machines like EC2 instances, Lambda functions and CI pipelines get access without anyone storing a key. People can switch into extra access, such as production admin, only when they need it and only for a limited time.

> A leaked key that expires in an hour is an incident. A leaked key that never expires is a disaster.

---

## 2. The Two Policies Every Role Has

Every AWS role carries two separate policies, and most role mistakes come from mixing them up.

|  | Trust policy | Permissions policy |
|---|---|---|
| Answers the question | Who may assume this role? | What may the role do once assumed? |
| Key element | Principal, such as a service, account or OIDC provider | Action and Resource |
| Typical action | sts:AssumeRole or sts:AssumeRoleWithWebIdentity | s3:PutObject, ecs:UpdateService and so on |
| Where it lives | Inside the role itself, one per role | Managed or inline policies attached to the role |
| If it is too loose | Strangers or the wrong repo can become the role | The role can do far more than its job |

Both checks must pass. A pipeline that the trust policy allows still cannot delete a database if the permissions policy does not allow it. A powerful permissions policy is useless to anyone the trust policy does not name.

---

## 3. How Assuming a Role Works

![Assume role flow in two rows. Top row from left to right: a caller, which can be a user, service or pipeline, sends an AssumeRole request to AWS STS, highlighted in yellow, and STS runs a trust policy check asking whether this caller is allowed. Bottom row: temporary credentials, made of a key, a secret and a session token, highlighted in yellow, are then used for AWS API calls limited to the role's permissions, shown in black.](../images/security-devsecops-roles/1796024228344-823591958.png)

*STS checks the trust policy first, then hands out credentials that carry only the role's permissions.*

- **Temporary access keys:** start with `ASIA`, while long lived user keys start with `AKIA`. Spotting an AKIA key in a pipeline is a quick sign that something should become a role.
- **Session duration:** a role's maximum session is 1 hour by default and can be raised to 12 hours. The shortest session you can request is 15 minutes.
- **Role chaining:** assuming a second role using credentials from a first role limits the new session to 1 hour, whatever the role allows.
- **Session name:** each session carries a name you choose, which shows up in CloudTrail so you can tell who did what through a shared role.

---

## 4. Assuming a Role From the CLI

Esha's teammates use a read only production role for debugging. The outputs below are from a test account; your IDs, keys and times will differ.

```bash
aws sts assume-role \
  --role-arn arn:aws:iam::123456789012:role/prod-readonly \
  --role-session-name esha-debug \
  --duration-seconds 3600
```

*Returns a key, a secret, a session token and an expiry time.*

```plaintext
{
    "Credentials": {
        "AccessKeyId": "ASIA4XKZ7QEXAMPLE3QF",
        "SecretAccessKey": "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
        "SessionToken": "IQoJb3JpZ2luX2VjEXAMPLE...",
        "Expiration": "2026-11-30T10:42:17+00:00"
    },
    "AssumedRoleUser": {
        "AssumedRoleId": "AROA4XKZ7QEXAMPLEROLE:esha-debug",
        "Arn": "arn:aws:sts::123456789012:assumed-role/prod-readonly/esha-debug"
    }
}
```

Copying three values into environment variables gets old fast. A named profile in `~/.aws/config` lets the CLI assume the role for you and refresh it when it expires.

```plaintext
[profile prod-readonly]
role_arn = arn:aws:iam::123456789012:role/prod-readonly
source_profile = default
mfa_serial = arn:aws:iam::111122223333:mfa/esha
duration_seconds = 3600
role_session_name = esha-debug
```

*`mfa_serial` makes the CLI ask for an MFA code before assuming the role.*

```bash
aws sts get-caller-identity --profile prod-readonly
```

```plaintext
{
    "UserId": "AROA4XKZ7QEXAMPLEROLE:esha-debug",
    "Account": "123456789012",
    "Arn": "arn:aws:sts::123456789012:assumed-role/prod-readonly/esha-debug"
}
```

> **Note**
> 
> Run aws sts get-caller-identity whenever access behaves strangely. It answers the first debugging question, which identity am I right now, and needs no permissions at all.

---

## 5. Roles for Machines

Almost every AWS compute service has a built in way to hand a role to your code. The SDKs find those credentials automatically, so the application never sees a stored key.

| Where code runs | How it gets a role | Trusted principal |
|---|---|---|
| EC2 instance | Instance profile, credentials served by the instance metadata service | ec2.amazonaws.com |
| Lambda function | Execution role set on the function | lambda.amazonaws.com |
| ECS task | Task role in the task definition | ecs-tasks.amazonaws.com |
| EKS pod | EKS Pod Identity or IAM roles for service accounts | pods.eks.amazonaws.com or the cluster OIDC provider |
| GitHub Actions, GitLab CI | OIDC token exchanged for role credentials | The CI platform's OIDC provider |

On EC2, require IMDSv2 for the metadata service. It needs a session token for every metadata request, which blocks a common attack where a vulnerable web app is tricked into fetching the instance's role credentials.

---

## 6. Esha's Fix: GitHub Actions With OIDC

GitHub can issue a signed OIDC token to each workflow run. AWS can trust that token, check which repository and branch it came from, and return role credentials. No key is stored anywhere, so there is nothing to leak.

![GitHub OIDC flow in two rows. Top row from left to right: a GitHub job with id-token write permission requests an OIDC token, highlighted in yellow, which names the repository and branch. The token goes to AWS STS, which checks the aud and sub claims. Bottom row: STS returns one hour credentials for the deploy-tracker-api role, highlighted in yellow, and the deploy runs with no stored keys anywhere, shown in black.](../images/security-devsecops-roles/1796024229103-987362796.png)

*The pipeline proves who it is with a short lived token instead of a stored secret.*

#### The trust policy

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
          "token.actions.githubusercontent.com:sub": "repo:example-org/tracker-api:ref:refs/heads/main"
        }
      }
    }
  ]
}
```

*Only the main branch of one repository can assume this role. Without the `sub` condition, any GitHub repository in the world could try.*

If the job uses a GitHub environment, the `sub` claim becomes `repo:example-org/tracker-api:environment:production` instead, so match whatever your workflow really sends.

#### The workflow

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
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/deploy-tracker-api
          aws-region: ap-south-1
          role-session-name: gha-tracker-api-${{ github.run_id }}
      - run: aws sts get-caller-identity
      - run: aws s3 sync ./dist s3://tracker-api-artifacts/releases/${{ github.sha }}/
```

*`id-token: write` lets the job request the OIDC token. The session name puts the run ID into CloudTrail.*

#### The same role in Terraform

```hcl
resource "aws_iam_role" "deploy_tracker_api" {
  name                 = "deploy-tracker-api"
  max_session_duration = 3600
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com" }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:example-org/tracker-api:ref:refs/heads/main"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "deploy_artifacts" {
  role       = aws_iam_role.deploy_tracker_api.name
  policy_arn = "arn:aws:iam::123456789012:policy/TrackerApiDeploy"
}
```

*The trust policy lives in the role. The permissions come from a separate, narrow TrackerApiDeploy policy.*

Esha rolled this out one repository at a time over two weeks, giving each repository its own role with only the permissions that service needed. Then the old `ci-deployer` key was deactivated, and after a quiet week the user was deleted.

> 💡 **What changed**
> 
> Three months later a contractor's laptop was stolen with a full copy of every repository on it. Esha checked the repositories and found nothing to rotate, because there were no AWS keys in them. Each pipeline role could only be assumed from its own repository's main branch on GitHub's runners, and each session expired within an hour.

---

## 7. Roles in Azure, Google Cloud and Kubernetes

Be careful with the word role across platforms. In AWS a role is an identity you assume. In Azure, Google Cloud and Kubernetes, a role is a named set of permissions that you grant to some identity.

| Platform | What role means there | Closest thing to an AWS role |
|---|---|---|
| AWS | An identity assumed for temporary credentials | The role itself |
| Azure | A role definition like Reader or Contributor, granted by a role assignment | Managed identity, system or user assigned |
| Google Cloud | A permission set like roles/viewer, granted in an IAM binding | Service account, ideally used through impersonation or workload identity federation |
| Kubernetes | A Role or ClusterRole listing allowed verbs on resources | ServiceAccount, the identity a pod runs as |

The idea underneath is the same everywhere: workloads should get short lived credentials from the platform, not long lived secrets from a file.

---

## 8. Common Myths

**✅ Pros**

- Reality: a role has no long lived credentials, so there is nothing permanent to leak or rotate.
- Reality: people should use roles too, for production access, break glass admin and switching between accounts.
- Reality: the trust policy decides who can assume a role, so a loose one is as dangerous as a leaked key.
- Reality: OIDC federation works with GitHub, GitLab, Bitbucket and most modern CI systems.

**❌ Cons**

- Myth: a role is just an IAM user with a different name.
- Myth: roles are only for EC2 instances and Lambda functions.
- Myth: only the permissions policy matters for security.
- Myth: CI pipelines need stored access keys to reach AWS.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| OIDC trust policy without a sub condition | Other repositories can try to assume the role | Pin the exact repo and branch or environment |
| One admin role shared by every pipeline | One compromised repo can change everything | Give each service its own narrow role |
| Raising max session to 12 hours by default | Stolen session credentials stay useful all day | Keep sessions short and raise only when needed |
| Generic session names like session1 | CloudTrail cannot show who acted | Put a person or run ID in the session name |
| Leaving IMDSv1 enabled on EC2 | A server side request forgery bug can expose role credentials | Require IMDSv2 on every instance |

---

## 10. Interview Questions on This Topic

Roles appear in nearly every AWS and DevSecOps interview, usually with a CI/CD follow up.

| Question | What a strong answer includes |
|---|---|
| Role vs user? | No long lived credentials, assumed through STS, temporary keys that expire |
| Trust policy vs permissions policy? | Who can assume the role versus what the role can do; both must allow |
| How does an EC2 app get AWS access? | Instance profile, credentials from the metadata service, IMDSv2 required |
| How should CI deploy to AWS? | OIDC federation, AssumeRoleWithWebIdentity, sub condition pinned to repo and branch |
| What is role chaining? | Assuming a role from another role's session, limited to 1 hour |

#### A weak answer and a strong one

> A role is like a user that AWS services use. You attach policies to it and the service gets access.

> A role is an identity with no long lived credentials. Its trust policy says who can assume it, its permissions policy says what it can do, and STS returns temporary keys that expire. I use instance profiles for EC2, Pod Identity for EKS and OIDC for GitHub Actions, with the sub claim pinned to the repo and branch. At my last company that let us delete an admin access key that sat in eleven repositories.

The strong answer separates the two policies, names real mechanisms for machines and ends with a concrete result.

---

## 11. Try This Today

Everything here fits in the AWS free tier. IAM and STS have no charge.

1. Create a role called lab-readonly with a trust policy that allows your own account, and attach `ReadOnlyAccess`.
2. Run `aws sts assume-role` with session name lab-test and confirm the AccessKeyId starts with ASIA.
3. Add a `[profile lab-readonly]` block to `~/.aws/config` and run `aws sts get-caller-identity --profile lab-readonly`.
4. Try `aws s3 mb s3://some-new-bucket-name --profile lab-readonly` and read the AccessDenied message.
5. Open CloudTrail Event history and find the AssumeRole event with your session name, then delete the role.

---

## 12. Key Takeaways

- A role is an identity without long lived credentials; STS issues temporary keys that expire.
- The trust policy controls who can assume a role, the permissions policy controls what it can do.
- Machines should always get roles: instance profiles, execution roles, Pod Identity and OIDC for CI.
- Pin OIDC trust policies to the exact repository and branch, and keep sessions short.
- In Azure, Google Cloud and Kubernetes, role means a permission set, not an identity.
- Next up is **Policies**, which opens up the JSON documents behind every group and role and shows how AWS decides allow or deny.
