# Least Privilege

*CI/CD › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-least-privilege

Reyansh worked on the platform team of an HR and payroll software company in Hyderabad. About 1,800 companies ran their monthly salary process on it, so production held bank account numbers for roughly 2.4 lakh employees. In March 2025 a popular third party GitHub Action, `tj-actions/changed-files`, was compromised, and repositories that used it printed their CI secrets into build logs. Reyansh's team did not use that action, but the news made the CTO ask a simple question in standup: if one of our actions turned bad tomorrow, what could it do?

Reyansh spent two days finding out, and the answer was uncomfortable. The deploy role that GitHub Actions assumed had `AdministratorAccess` on the production AWS account. The repo's `GITHUB_TOKEN` had write access to everything because the repo was created in 2021 under the old default. The Kubernetes service account used for deploys was bound to `cluster-admin`. The pipeline only ever uploaded a website to S3 and updated one deployment, yet a single compromised step could have read every payroll database secret. The fix was not a new tool. It was a principle.

![Map of this topic. A black header node called Least Privilege points to six parts. What it means, only what the job needs. Kubernetes RBAC, with no secret access. The CI token, GITHUB_TOKEN scopes. Finding real usage, from last accessed data. Cloud roles, exact actions and ARNs. Interview questions, what they really ask.](../images/ci-cd-least-privilege/1796023331086-498997539.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Least Privilege Means in a Pipeline

> 💡 **In one line**
> 
> Least privilege means every identity a pipeline uses gets only the exact actions, on the exact resources, for the exact time its job needs, and nothing more.

The previous topic gave each pipeline its own identity with short lived credentials. That answers *who* the pipeline is. Least privilege answers *what that identity is allowed to do*. Both matter: a temporary credential with admin rights is still admin for the hour it lives.

The idea is about **blast radius**. You assume that one day a dependency, a third party action, a runner or a developer's laptop will be compromised. Least privilege decides how much damage that can do. If the deploy job can only write to one S3 bucket, an attacker who hijacks it can only write to one S3 bucket.

---

## 2. Where Pipelines Get Too Much Power

Excess access hides in several layers, and each one needs its own fix.

| Layer | Typical over grant | Least privilege version |
|---|---|---|
| CI job token | GITHUB_TOKEN with write access to everything | permissions: {} at the top, then per job grants |
| Cloud role | AdministratorAccess or s3:* on * | Named actions on named ARNs |
| Kubernetes | Service account bound to cluster-admin | Role in one namespace with a few verbs |
| Environments | One role for staging and production | Separate roles, production behind approval |
| Third party actions | Pinned to a moving tag like @v4 | Pinned to a full commit SHA, given only needed inputs |
| Runners | Self hosted runner shared by every repo | Runner groups per team, ephemeral runners |

Reyansh found problems in five of these six layers. The sections below fix the three biggest ones.

---

## 3. Locking Down the CI Token

Every GitHub Actions job gets an automatic `GITHUB_TOKEN`. Repositories and organisations created after February 2023 default it to read only, but older ones often still grant read and write. Never rely on the default. Set it in the workflow.

```yaml
name: ci

on:
  pull_request:
  push:
    branches: [main]

permissions: {}

jobs:
  test:
    runs-on: ubuntu-latest
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683
      - run: npm ci && npm test

  release:
    if: github.ref == 'refs/heads/main'
    needs: test
    runs-on: ubuntu-latest
    permissions:
      contents: write
    steps:
      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683
      - run: gh release create "v1.${{ github.run_number }}" --generate-notes
        env:
          GH_TOKEN: ${{ github.token }}
```

*permissions: {} removes everything at workflow level. Each job then asks only for what it uses.*

- **permissions: {}:** the token starts with no scopes at all for every job in this file.
- **test job:** only `contents: read`, enough to check out code. Tests from a pull request cannot push or comment.
- **release job:** `contents: write` to create a release, and only on `main` after tests pass.
- **SHA pinning:** `actions/checkout@11bd719...` is the full commit for v4.2.2. A moving tag like `@v4` can be repointed by whoever controls that repo, which is how the 2025 incident spread.

> **Note**
> 
> Set the organisation default too. In GitHub organisation settings under Actions, choose read repository contents and packages permissions for the workflow token, so new repos start safe.

---

## 4. A Cloud Role That Can Only Deploy

The website deploy runs `aws s3 sync ./dist s3://peoplehub-web-prod --delete` and then clears the CloudFront cache. That needs exactly four actions. Here is the whole permissions policy Reyansh attached to `gha-deploy-prod` in place of `AdministratorAccess`.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ListSiteBucket",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::peoplehub-web-prod"
    },
    {
      "Sid": "WriteSiteFiles",
      "Effect": "Allow",
      "Action": ["s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::peoplehub-web-prod/*"
    },
    {
      "Sid": "InvalidateCdn",
      "Effect": "Allow",
      "Action": "cloudfront:CreateInvalidation",
      "Resource": "arn:aws:cloudfront::123456789012:distribution/E2QWRUHAPOMQZL"
    }
  ]
}
```

*ListBucket applies to the bucket ARN. PutObject and DeleteObject apply to objects, so they use bucket/*.*

To understand why this blocks everything else, look at how AWS evaluates a request. Anything not explicitly allowed is denied by default.

![How AWS evaluates a pipeline request, top to bottom. The pipeline calls AWS with s3:DeleteBucket on prod. First check, highlighted yellow: is there an explicit deny that matches? If yes, the request is denied and nothing can override it, shown in grey. If no, second check, also yellow: is there an explicit allow where action and resource match? If yes, the request is allowed and goes through, shown in black. If no, it gets an implicit deny, the default answer, shown in grey.](../images/ci-cd-least-privilege/1796023332103-103223532.png)

*No allow means no access. Least privilege uses this default instead of fighting it.*

You can prove the policy works before any deploy, using the IAM policy simulator from the CLI. This only reads policies; it does not touch the bucket.

```bash
aws iam simulate-principal-policy \
  --policy-source-arn arn:aws:iam::123456789012:role/gha-deploy-prod \
  --action-names s3:PutObject s3:DeleteObject s3:DeleteBucket iam:CreateUser \
  --resource-arns arn:aws:s3:::peoplehub-web-prod/index.html \
  --query 'EvaluationResults[].[EvalActionName,EvalDecision]' --output text
```

The result looks like this:

```plaintext
s3:PutObject	allowed
s3:DeleteObject	allowed
s3:DeleteBucket	implicitDeny
iam:CreateUser	implicitDeny
```

The two actions the job uses are allowed. Deleting the bucket or creating a backdoor IAM user is denied, even though the job runs in the production account.

---

## 5. Kubernetes: A Deployer That Cannot Read Secrets

The payroll API runs on Kubernetes in a namespace called `payroll`. The CI job only needs to update the image of one deployment and watch the rollout. So instead of `cluster-admin`, it gets a namespaced Role.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: ci-deployer
  namespace: payroll
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: deployer
  namespace: payroll
rules:
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "watch", "patch"]
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: ci-deployer
  namespace: payroll
subjects:
  - kind: ServiceAccount
    name: ci-deployer
    namespace: payroll
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: deployer
```

*A Role and RoleBinding live in one namespace. A ClusterRoleBinding would grant the same rules everywhere.*

`patch` is what `kubectl set image` uses, and `watch` lets `kubectl rollout status` follow the rollout. Secrets are not listed, so they are denied. Check it with `kubectl auth can-i`, which an admin can run while impersonating the service account.

```bash
SA=system:serviceaccount:payroll:ci-deployer
kubectl auth can-i patch deployments -n payroll --as="$SA"
kubectl auth can-i get secrets -n payroll --as="$SA"
kubectl auth can-i patch deployments -n billing --as="$SA"
```

```plaintext
yes
no
no
```

The deployer can update deployments in `payroll`, cannot read a single secret, and cannot touch the `billing` namespace at all.

---

## 6. Finding What a Pipeline Really Uses

The hard part of least privilege is knowing what to allow. Guessing leads either to broken deploys or to quietly adding `*` again. AWS records which services each role has called, for up to 400 days, and you can read it from the CLI.

```bash
aws iam generate-service-last-accessed-details \
  --arn arn:aws:iam::123456789012:role/gha-deploy-prod
aws iam get-service-last-accessed-details --job-id JOB_ID_FROM_ABOVE \
  --query 'ServicesLastAccessed[?LastAuthenticated!=`null`].[ServiceNamespace,LastAuthenticated]' \
  --output text
```

*The first command starts a report and returns a JobId. The second reads it and keeps only services that were actually used.*

For the old admin deploy role, the report showed this; your services and dates will differ.

```plaintext
cloudfront	2026-11-28T10:14:22+00:00
ecr	2026-11-29T07:02:51+00:00
s3	2026-11-29T07:03:40+00:00
```

A role allowed to call every AWS service had used three of them in more than a year. IAM Access Analyzer can go one step further and generate a starting policy from CloudTrail activity, which you then trim by hand. The loop below is how the policy stays small over time.

![Least privilege loop in two rows. First row: start empty with no permissions. Run in staging and read the AccessDenied errors. Add one action on one resource, highlighted yellow. Second row: simulate to see allowed or denied. Review quarterly and drop unused access, highlighted yellow. The result is the smallest role with a small blast radius, shown in black.](../images/ci-cd-least-privilege/1796023332933-991436671.png)

*Grow access from zero using real errors, then prune it on a schedule.*

---

## 7. Reyansh's Cleanup, Step by Step

Reyansh made the changes over one sprint, staging first, so no payroll run was ever at risk.

1. **Token first:** add `permissions: {}` to every workflow and grant per job, then set the org default to read only.
2. **Pin actions:** replace every `@vN` tag with a full commit SHA, and let Dependabot raise PRs to update them.
3. **Split roles:** `gha-deploy-staging` and `gha-deploy-prod`, the second trusted only from the `production` environment with required reviewers.
4. **Write the small policy:** start from the last accessed report, add named actions and ARNs, and simulate before switching.
5. **Swap the binding:** remove the `cluster-admin` ClusterRoleBinding and apply the namespaced Role, then confirm with `kubectl auth can-i`.
6. **Schedule a review:** a calendar reminder every quarter to rerun the last accessed report and delete what is unused.

Two months later an external security firm ran a test where they assumed the deploy job was fully compromised. They could upload files to one bucket and patch one deployment. They could not read a single secret, list a database or create a user. The CTO's standup question finally had a good answer.

> 💡 **A useful test**
> 
> For every identity in your pipeline, ask: if an attacker controlled this for one hour, what is the worst thing they could do? If the honest answer scares you, the identity has too much access.

---

## 8. Common Myths

**✅ Pros**

- Reality: a few hours of policy writing per pipeline saves you from a breach that would cost far more.
- Reality: short lived credentials still need narrow scope, because one hour of admin is plenty for an attacker.
- Reality: AccessDenied errors in staging are useful, they tell you exactly which action to add.
- Reality: third party actions run with your job's token and secrets, so their access is your access.

**❌ Cons**

- Myth: least privilege slows teams down too much to be worth it.
- Myth: OIDC solved security, so admin roles are fine now.
- Myth: a broad role avoids failed deploys, so it is the safer choice.
- Myth: a popular action from the Marketplace is safe to give anything.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting broad, planning to tighten later | Later never comes, and * stays for years | Start from zero and add what errors ask for |
| Scoping actions but leaving Resource as * | The job can write to every bucket in the account | Name the exact bucket, table or distribution ARN |
| Using ClusterRoleBinding for a deploy job | The service account gets the rules in every namespace | Use a Role and RoleBinding in one namespace |
| Same role for pull request and main builds | Untrusted PR code can reach production access | PR jobs get read only, deploy jobs run on main |
| Never reviewing access | Old permissions pile up as features change | Quarterly last accessed review and cleanup |

---

## 10. Interview Questions on This Topic

This principle appears in DevOps, SRE and cloud security interviews, usually as a scenario.

| Question | What a strong answer includes |
|---|---|
| What is least privilege? | Minimum actions on minimum resources for minimum time, to limit blast radius |
| How do you restrict GITHUB_TOKEN? | permissions: {} at the top, per job grants, org default read only |
| How do you know what a role needs? | Last accessed data, CloudTrail, Access Analyzer policy generation, staging errors |
| Role vs ClusterRole in Kubernetes? | Role is namespaced; ClusterRole is cluster wide or reused via RoleBinding |
| A deploy job is compromised. What limits damage? | Narrow role, separate prod role, no secret read, SHA pinned actions |

#### A weak answer and a strong one

> Least privilege means giving users only the access they need. We follow it by not giving everyone admin.

> For pipelines I treat every identity separately. The GITHUB_TOKEN starts at permissions: {} with per job grants. The deploy role allows four S3 and CloudFront actions on one bucket and one distribution, which I verify with simulate-principal-policy. In Kubernetes the deployer has a namespaced Role with get, list, watch and patch on deployments and nothing on secrets. Every quarter I rerun the last accessed report and remove what is unused.

The strong answer covers the token, the cloud and the cluster, shows how access is tested, and explains how it stays small over time.

---

## 11. Try This Today

Both exercises are free and take about 30 minutes each.

- **GitHub:** open any workflow you own, add `permissions: {}` at the top and the smallest per job permissions, push, and fix whatever fails.
- **Kubernetes:** start a local cluster with `kind create cluster`, apply the RBAC file above, and run the three `kubectl auth can-i` checks.
- **AWS free tier:** create a role with the S3 policy above for your own test bucket, then run `simulate-principal-policy` for four actions and explain each result.
- **Reflect:** write down the worst thing each identity could do if stolen, before and after your changes.

---

## 12. Key Takeaways

- Least privilege limits blast radius: assume a step will be compromised and decide how little it can do.
- Start GITHUB_TOKEN at permissions: {} and grant per job.
- Cloud roles should name exact actions and exact resource ARNs, verified with the policy simulator.
- In Kubernetes, deploy jobs get a namespaced Role with a few verbs and no access to secrets.
- Use last accessed data and regular reviews so access stays small as the system changes.
- Next up is **Dependency Scanning**, which checks the open source libraries your build pulls in for known vulnerabilities before they reach production.
