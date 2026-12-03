# Permission Errors

*CI/CD › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-permission-errors

Laksh was the only DevOps engineer at a logistics SaaS company in Pune. About 40 repositories on GitHub built and deployed through GitHub Actions to AWS, including the backend that 1.2 lakh delivery drivers used every morning. On a Thursday night the security team finished an audit and changed one organisation setting: the default `GITHUB_TOKEN` would now be read only. Nobody told the developers.

By 9:30 the next morning, 31 pipelines were red. The orders API release could not create its tag and failed with `403 Resource not accessible by integration`. Its deploy job, which a teammate had moved behind a `production` environment for approvals that same week, now said *Not authorized to perform sts:AssumeRoleWithWebIdentity*. A third repo failed with `Permission denied` and exit code 126. In the Slack thread someone wrote, "Just set permissions to write-all and give the role AdministratorAccess, we will clean up later." Laksh had seen "later" before, and decided to fix it properly instead.

![Map of this topic. A black header node reads Permission Errors and points to six parts. Who, what, where, reading the error. Cloud roles, the OIDC trust policy. Where they happen, the five gates. Files and clusters, exit code 126 and RBAC. GITHUB_TOKEN, the 403 error. And interview questions, what they really ask.](../images/ci-cd-permission-errors/1796025412266-536782995.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Permission Error Really Is

> 💡 **In one line**
> 
> A permission error in CI/CD is a pipeline step being refused because the identity it runs as, whether a runner user, a CI token, a cloud role or a cluster account, is not allowed to perform one specific action on one specific resource.

Permission errors feel random, but they are the most precise errors a pipeline gives you. The system that refused you usually tells you exactly **who** asked, **what** they tried to do and **where**. A permission error also means the security model is working. The goal is never to make the error go away by granting everything. The goal is to grant the one missing permission.

They also tend to arrive in waves, right after something changes: an org setting, a new environment, a rotated role, a cluster upgrade or a file committed from Windows. When many pipelines fail at once with access errors, first ask what changed in the last 24 hours.

---

## 2. Where Permissions Can Fail in a Pipeline

A typical deploy job passes through several identities, one after another. Each one is a separate gate with its own rules.

![The chain of identities in a deploy job, in two rows. Top row: the runner user, which needs access to files and the docker socket. Then GITHUB_TOKEN, which controls access to the repo, packages and pull requests. Then the OIDC token, highlighted in yellow, which needs the id-token write permission. Bottom row: the cloud IAM role, highlighted in yellow, which needs both a trust policy and a permission policy. Then cluster RBAC, a Role and a RoleBinding. Finally, in black, the deploy succeeds when every layer allows the action.](../images/ci-cd-permission-errors/1796025413021-321286605.png)

*A green deploy needs every gate to say yes. The error message tells you which gate said no.*

| Layer | Typical error text | Where to fix it |
|---|---|---|
| Runner and files | Permission denied, exit code 126 | File mode in Git, runner user groups |
| GITHUB_TOKEN | 403 Resource not accessible by integration | permissions block in the workflow |
| OIDC to cloud | Not authorized to perform sts:AssumeRoleWithWebIdentity | IAM role trust policy conditions |
| Cloud API | AccessDenied, not authorized to perform ecr:PutImage | Permission policy on the role |
| Kubernetes | Error from server (Forbidden): cannot patch resource | Role and RoleBinding in the namespace |
| Secrets in fork PRs | Secret is empty, login fails | Run trusted steps only on push or merge |

---

## 3. Reading the Error: Who, What, Where

Every good permission fix starts by pulling three facts out of the error. If you cannot name all three, keep reading the log before you change anything.

![A debugging flow in two rows. Top row: a denied error such as 403, AccessDenied or exit code 126. Then, in yellow, who is acting, the token, role or user. Then which action, the exact verb that was denied. Bottom row: which resource, such as a repo, an ARN or a namespace. Then, in yellow, grant only that permission at the smallest scope. Then, in black, rerun and verify the pipeline is green.](../images/ci-cd-permission-errors/1796025413738-96385808.png)

*Identity, action, resource. Then grant the smallest thing that fixes it.*

Here is a real shaped AWS error from a push to Amazon ECR. It contains all three facts in one line.

```plaintext
denied: User: arn:aws:sts::123456789012:assumed-role/gha-orders-deploy/GitHubActions
is not authorized to perform: ecr:InitiateLayerUpload
on resource: arn:aws:ecr:ap-south-1:123456789012:repository/orders-api
because no identity-based policy allows the ecr:InitiateLayerUpload action
```

- **Who:** the assumed role `gha-orders-deploy`, in a session named `GitHubActions`.
- **What:** `ecr:InitiateLayerUpload`, the first step of pushing an image layer.
- **Where:** the `orders-api` repository in `ap-south-1`.

When the error does not say who, ask the system. In AWS, add a step that prints the identity the job really has.

```bash
aws sts get-caller-identity
```

```plaintext
{
    "UserId": "AROAEXAMPLEID12345678:GitHubActions",
    "Account": "123456789012",
    "Arn": "arn:aws:sts::123456789012:assumed-role/gha-orders-deploy/GitHubActions"
}
```

---

## 4. GITHUB_TOKEN Permissions and the 403

GitHub Actions gives every job a short lived `GITHUB_TOKEN`. Its default scope comes from the organisation or repository setting under *Actions, General, Workflow permissions*. Newer organisations default to read only, and many security teams switch older ones too, which is exactly what hit Laksh.

The fix is to declare permissions in the workflow. The important rule: once you set a `permissions` block, every scope you do not list becomes `none`, apart from metadata read. So list everything the job needs, and set it per job so a build job never holds write access it does not use.

```yaml
name: release

on:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  tag:
    runs-on: ubuntu-latest
    permissions:
      contents: write
    steps:
      - uses: actions/checkout@v4
      - name: Create release
        env:
          GH_TOKEN: ${{ github.token }}
        run: gh release create "v1.8.${{ github.run_number }}" --generate-notes

  deploy:
    needs: tag
    runs-on: ubuntu-latest
    environment: production
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-orders-deploy
          aws-region: ap-south-1
      - name: Check identity
        run: aws sts get-caller-identity
      - name: Push image and deploy
        run: ./scripts/deploy.sh
```

*Read only at the top, then each job asks for exactly what it needs. `contents: write` lets the tag job create a release. `id-token: write` lets the deploy job request an OIDC token for AWS.*

Without `contents: write`, the release step fails like this in the job log:

```plaintext
HTTP 403: Resource not accessible by integration (https://api.github.com/repos/acme/orders-api/releases)
Error: Process completed with exit code 1.
```

| Job needs to | Permission to add |
|---|---|
| Push commits, tags or create releases | contents: write |
| Comment on or label pull requests | pull-requests: write |
| Push images to GitHub Container Registry | packages: write |
| Get cloud credentials through OIDC | id-token: write |
| Upload code scanning results | security-events: write |

> **Note**
> 
> Pull requests from forks always get a read only GITHUB_TOKEN and no repository secrets. Dependabot pull requests are treated the same way. A step that needs secrets will fail there by design, so run it on push to main or after merge instead.

---

## 5. Cloud Roles Through OIDC

Modern pipelines do not store long lived cloud keys. The job asks GitHub for an OIDC token, and AWS swaps it for temporary credentials if the role's **trust policy** matches the token's claims. Two things must be true: the job has `id-token: write`, and the trust policy matches the `sub` claim exactly.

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
          "token.actions.githubusercontent.com:sub": "repo:acme/orders-api:environment:production"
        }
      }
    }
  ]
}
```

*The trust policy for `gha-orders-deploy`. Only jobs in the production environment of acme/orders-api can assume it.*

This is where Laksh's second failure came from. The old trust policy allowed `repo:acme/orders-api:ref:refs/heads/main`. When a job uses `environment: production`, GitHub sets the `sub` claim to `repo:acme/orders-api:environment:production` instead of the branch form. The strings no longer matched, so AWS refused:

```plaintext
Run aws-actions/configure-aws-credentials@v4
Error: Could not assume role with OIDC: Not authorized to perform sts:AssumeRoleWithWebIdentity
```

Passing the trust policy only proves the job may *become* the role. What the role may *do* is a separate permission policy. For pushing to one ECR repository, this is enough:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "ecr:GetAuthorizationToken",
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "ecr:BatchCheckLayerAvailability",
        "ecr:InitiateLayerUpload",
        "ecr:UploadLayerPart",
        "ecr:CompleteLayerUpload",
        "ecr:PutImage",
        "ecr:BatchGetImage"
      ],
      "Resource": "arn:aws:ecr:ap-south-1:123456789012:repository/orders-api"
    }
  ]
}
```

*`GetAuthorizationToken` does not support resource level scoping, so it uses `*`. Everything else is limited to one repository.*

---

## 6. Runner, File and Docker Socket Errors

Some permission errors have nothing to do with tokens. They come from the Linux user the runner process runs as.

#### Exit code 126: the script is not executable

```plaintext
/home/runner/work/_temp/3f1c9a2e.sh: line 1: ./scripts/deploy.sh: Permission denied
Error: Process completed with exit code 126.
```

Exit code 126 means the file was found but could not be executed. It usually happens when the script was created on Windows, or the executable bit was never committed. Git stores that bit, so fix it in Git, not with a `chmod` inside the pipeline.

```bash
git ls-files -s scripts/deploy.sh
git update-index --chmod=+x scripts/deploy.sh
git commit -m "Make deploy script executable"
git ls-files -s scripts/deploy.sh
```

*Mode `100644` is a normal file. `100755` is executable.*

```plaintext
100644 8d3f1b7c0a9e4f2d6b5c1a7e3f9d2c4b6a8e0f13 0	scripts/deploy.sh
[main 4be91a2] Make deploy script executable
 1 file changed, 0 insertions(+), 0 deletions(-)
 mode change 100644 => 100755 scripts/deploy.sh
100755 8d3f1b7c0a9e4f2d6b5c1a7e3f9d2c4b6a8e0f13 0	scripts/deploy.sh
```

#### The Docker socket on a self hosted runner

```plaintext
permission denied while trying to connect to the Docker daemon socket at unix:///var/run/docker.sock
```

The runner user is not in the `docker` group. Add it, then restart the runner service so the new group membership is picked up. Remember that access to the Docker socket is effectively root on that machine, so keep such runners for trusted repositories only.

```bash
sudo usermod -aG docker runner
cd /home/runner/actions-runner && sudo ./svc.sh stop && sudo ./svc.sh start
id runner
```

```plaintext
uid=1001(runner) gid=1001(runner) groups=1001(runner),988(docker)
```

---

## 7. Kubernetes RBAC Forbidden Errors

The last gate is the cluster. On Amazon EKS with access entries, the IAM role is mapped into Kubernetes and its permissions come from RBAC. A missing rule looks like this:

```plaintext
Error from server (Forbidden): deployments.apps "orders-api" is forbidden: User "arn:aws:sts::123456789012:assumed-role/gha-orders-deploy/GitHubActions" cannot patch resource "deployments" in API group "apps" in the namespace "prod"
```

Again: who, what verb, which resource, which namespace. Check it from the pipeline before you change anything:

```bash
kubectl auth can-i patch deployments -n prod
kubectl auth can-i delete deployments -n prod
```

```plaintext
no
no
```

Then give the CI group a namespaced Role, not cluster admin:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: ci-deployer
  namespace: prod
rules:
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "watch", "patch"]
  - apiGroups: ["apps"]
    resources: ["replicasets"]
    verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: ci-deployer
  namespace: prod
subjects:
  - kind: Group
    name: ci-deployers
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: ci-deployer
  apiGroup: rbac.authorization.k8s.io
```

*The access entry for `gha-orders-deploy` puts it in the Kubernetes group `ci-deployers`. This Role lets it update deployments and watch rollouts in `prod` only.*

---

## 8. Laksh's Morning, Fixed Properly

Instead of write-all and AdministratorAccess, Laksh worked through the three failures one at a time. All 31 pipelines were green by 12:40, about three hours after the first red build.

1. **Find what changed:** the org audit log showed the workflow permissions setting flipped to read only at 9:04 PM the night before.
2. **Group the failures:** 27 repos failed with 403 on tags, releases or PR comments, 3 failed on OIDC and 1 failed with exit code 126.
3. **Fix the 403s:** a pull request to each repo added `contents: read` at the top and job level `contents: write` or `pull-requests: write` only where needed.
4. **Fix OIDC:** updated the trust policy `sub` to the `environment:production` form, so only approved production runs could assume the role.
5. **Fix the script:** `git update-index --chmod=+x` on the deploy script, committed once.
6. **Prevent repeats:** added a short section to the team runbook and a reusable workflow template with permissions already set.

> 💡 **What changed**
> 
> The security team's setting stayed exactly as it was. Laksh made every workflow say what it needs, so the next audit can tighten things further without breaking a single pipeline. The shortcut in Slack would have hidden 31 errors and created one large risk.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a permission error tells you the exact identity, action and resource to fix.
- Reality: job level permissions keep build jobs read only and limit damage from a bad dependency.
- Reality: OIDC trust conditions are strings, and one wrong claim blocks the whole deploy.
- Reality: a namespaced Role with four verbs is enough for most deploy jobs.

**❌ Cons**

- Myth: permission errors are random and a rerun usually fixes them.
- Myth: write-all is fine because the token only lives for one job.
- Myth: if the role has the right policy, the trust policy does not matter.
- Myth: CI needs cluster admin to deploy to Kubernetes.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting write-all or AdministratorAccess | A leaked token or bad action can do anything | Grant the one action the error names |
| Setting permissions but forgetting id-token | OIDC login fails because unlisted scopes become none | List every scope the job uses |
| Using chmod +x inside the pipeline | Every repo and job repeats a hidden workaround | Commit the executable bit with git update-index |
| Copying a trust policy from another repo | The sub claim matches the wrong repo or branch | Match repo, branch or environment exactly |
| Rerunning red jobs again and again | Same identity, same denial, wasted runner minutes | Read who, what and where, then fix once |

---

## 10. Interview Questions on This Topic

Permission errors are a favourite scenario question because they show whether you fix things safely or just quickly.

| Question | What a strong answer includes |
|---|---|
| A GitHub Actions step fails with 403 Resource not accessible by integration. Why? | GITHUB_TOKEN lacks a scope; add it at job level; forks get read only |
| OIDC role assumption fails after adding an environment. Why? | The sub claim changes to the environment form; update the trust policy |
| What does exit code 126 mean? | Found but not executable; fix the mode in Git |
| How do you debug a Kubernetes Forbidden error from CI? | Read user, verb, resource, namespace; kubectl auth can-i; namespaced Role |
| How do you keep CI permissions least privilege? | Read only default, job level scopes, OIDC instead of keys, scoped policies |

#### A weak answer and a strong one

> When I get a permission error I give the pipeline admin access so it works, and later we can reduce it.

> I read the error for three things: the identity, the action and the resource. For a 403 from GITHUB_TOKEN I add the one scope at job level. For AssumeRoleWithWebIdentity I compare the token's sub claim with the trust policy, because environments change it. I check with get-caller-identity or kubectl auth can-i, grant the smallest permission, and rerun once.

The strong answer shows a method, names real tools and treats security as part of the fix.

---

## 11. Try This Today

Reproduce and fix a GITHUB_TOKEN 403 in a free public repository in about 20 minutes.

- **Create:** a public test repo and a workflow with `permissions: contents: read` and a step that runs `gh release create v0.0.1 --generate-notes` with `GH_TOKEN` set to `github.token`.
- **Watch it fail:** push to main and find the 403 line in the job log. Write down who, what and where.
- **Fix it:** add `contents: write` only on that job, push again and confirm the release appears.
- **Bonus:** commit a shell script without the executable bit, call it as `./run.sh`, see exit code 126, then fix it with `git update-index --chmod=+x`.

---

## 12. Key Takeaways

- A permission error names an identity, an action and a resource. Find all three before changing anything.
- Pipelines cross several gates: runner user, GITHUB_TOKEN, OIDC trust, cloud policy and Kubernetes RBAC.
- Once you set a permissions block, unlisted scopes become none, so list every scope the job needs.
- OIDC failures are usually a trust policy whose sub claim does not match the repo, branch or environment.
- Exit code 126 means not executable; fix the mode in Git, not with chmod in every run.
- Next up is **Deployment Failures**, which covers what to do when the pipeline gets all its permissions but the release itself goes wrong.
