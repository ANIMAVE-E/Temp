# Environment Separation

*CI/CD › Environment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-environment-separation

Charvi was the only DevOps engineer at a diagnostics startup in Ahmedabad that let people book home sample collection for blood tests. The GitHub repository for the booking API had twelve repository secrets, including `DB_URL_STAGING` and `DB_URL_PROD`. Every workflow, on every branch, could read every one of them. It had never caused a problem, so nobody had thought about it.

Then a developer copied the deploy workflow to run integration tests on a feature branch. The editor autocompleted `secrets.DB_URL_PROD` instead of the staging one. The tests passed, and their cleanup step truncated the `appointments` table on the production database. Restoring from the nightly snapshot took 2 hours and 10 minutes, and about 3,100 bookings made since midnight had to be typed back in by the call centre from SMS confirmations. Nothing in that workflow was malicious. It simply had a path to production that it never should have had. Charvi's task for the next sprint was to remove that path for good.

![Map of this topic. At the top is Environment Separation. Below it are six parts: the idea, each environment has its own keys. Scoped secrets, the same name with a new value. One workflow, with jobs tied to an environment. Protection rules, branches and reviewers. Cloud and cluster, an OIDC role and RBAC. And interview questions, what they really ask.](../images/ci-cd-environment-separation/1796034184127-375679093.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment Separation Means

> 💡 **In one line**
> 
> Environment separation means every environment such as dev, staging and production gets its own configuration, its own secrets and its own access rules inside the CI/CD system and the cloud, so a job can only ever reach the environment it was explicitly allowed to deploy to.

The previous topic gave you one parameterized pipeline that can deploy anywhere. That is powerful, and it is exactly why separation matters. If one pipeline can target production, then the only thing standing between a test job and the production database is how the secrets and permissions are scoped.

Separation answers three questions for every environment: *which values does it use*, *who and what may deploy to it*, and *which credentials does a job receive when it does*. At Charvi's company the honest answer to all three was "everything, anyone, all of them".

> A secret that every job can read is not a production secret. It is a shared password with a production label.

---

## 2. What Gets Separated

| Layer | Shared setup (risky) | Separated setup |
|---|---|---|
| Secrets | Repository secrets like `DB_URL_PROD` visible to all jobs | Environment secrets named `DB_URL`, one value per environment |
| Variables | Hardcoded in the workflow or one big .env file | Environment variables such as `REPLICAS` per environment |
| Who can deploy | Anyone who can push | Required reviewers on production, self review blocked |
| From where | Any branch, including forks of the workflow | Production accepts only `main` or release tags |
| Cloud credentials | One long lived access key for all | One OIDC role per environment, trust tied to the environment name |
| Cluster access | One kubeconfig with cluster admin | A service account per namespace with a namespaced Role |
| Config files | One file with if statements | `values-staging.yaml`, `values-production.yaml` |

None of this needs separate repositories or separate pipeline files. It is the same pipeline, with the CI/CD platform and the cloud deciding what each job is allowed to touch.

---

## 3. Environments and Scoped Secrets in GitHub

In GitHub Actions an **environment** is a named object in the repository settings. It holds its own secrets and variables and its own protection rules. The key trick is to use the *same secret name* in every environment, so the workflow never mentions production explicitly.

![How one repository is split into environments. At the top in black is the repository booking-api with one workflow file. It points to three environments side by side: dev, with its own DB_URL and open access. Staging, with its own DB_URL and main only. And production in yellow, with its own DB_URL and guarded. Production leads to protection rules, main branch and two reviewers, in yellow. That leads to prod secrets released only to an approved job, in black.](../images/ci-cd-environment-separation/1796034184813-144774597.png)

*Each environment holds its own DB_URL. Only production adds a gate in front of it.*

Charvi created the environments and moved the secrets with the GitHub CLI. These commands need admin rights on the repository.

```bash
gh api --method PUT repos/labbook/booking-api/environments/staging
gh api --method PUT repos/labbook/booking-api/environments/production --input env-production.json
gh api --method POST repos/labbook/booking-api/environments/production/deployment-branch-policies -f name=main -f type=branch
gh secret set DB_URL --env staging < staging-db-url.txt
gh secret set DB_URL --env production < prod-db-url.txt
gh variable set DEPLOY_ROLE_ARN --env production --body arn:aws:iam::111122223333:role/booking-deploy-prod
gh secret list --env production
```

*Create two environments, restrict production to the main branch, then store one DB_URL in each.*

```json
{
  "wait_timer": 0,
  "prevent_self_review": true,
  "reviewers": [
    { "type": "Team", "id": 7421903 }
  ],
  "deployment_branch_policy": {
    "protected_branches": false,
    "custom_branch_policies": true
  }
}
```

*env-production.json: a team must approve, the person who triggered the run cannot approve it, and only listed branches may deploy.*

The last command prints the secret names, never the values. Your times will differ.

```plaintext
NAME    UPDATED
DB_URL  less than a minute ago
```

Reading the secret from a file with `<` keeps the value out of your shell history. After that, Charvi deleted `DB_URL_PROD` and `DB_URL_STAGING` from the repository secrets so no job without an environment can see either.

---

## 4. One Workflow, Jobs Bound to Environments

Now each deploy job names its environment, and `secrets.DB_URL` resolves to that environment's value. The test job names no environment, so it gets no database URL at all.

```yaml
name: release

on:
  push:
    branches: [main]

permissions:
  contents: read
  id-token: write

jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - run: npm ci
      - run: npm test

  staging:
    needs: test
    runs-on: ubuntu-24.04
    environment: staging
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ vars.DEPLOY_ROLE_ARN }}
          aws-region: ap-south-1
      - run: ./deploy.sh staging
        env:
          DB_URL: ${{ secrets.DB_URL }}

  production:
    needs: staging
    runs-on: ubuntu-24.04
    environment:
      name: production
      url: https://book.example.in
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ vars.DEPLOY_ROLE_ARN }}
          aws-region: ap-south-1
      - run: ./deploy.sh production
        env:
          DB_URL: ${{ secrets.DB_URL }}
```

*The staging and production jobs look almost identical. The environment key is what makes them reach different places.*

- **Same names, different values:** `vars.DEPLOY_ROLE_ARN` and `secrets.DB_URL` come from whichever environment the job is bound to.
- **A job without an environment:** sees only repository level secrets, which are now empty of database URLs.
- **Gate before secrets:** the production job pauses with a *Waiting for review* banner, and its secrets are not handed to a runner until a reviewer approves.
- **Branch policy:** a copy of this job on a feature branch is rejected by the production environment before it starts.

---

## 5. Tying Cloud Credentials to the Environment

GitHub secrets are one half. The other half is what the cloud accepts. With OIDC, each job gets a short lived token whose `sub` claim includes the environment name when the job is bound to one. The AWS role for production trusts only that exact value.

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
          "token.actions.githubusercontent.com:sub": "repo:labbook/booking-api:environment:production"
        }
      }
    }
  ]
}
```

*Trust policy of the booking-deploy-prod role. A token from any other environment or any branch job is refused.*

![Path a production deploy job takes in two rows. Top row from left to right: the job declares the production environment. The branch policy checks whether this is main, in yellow. Reviewers, someone else approves, in yellow. Second row: an OIDC token is issued whose sub claim names production. The prod IAM role accepts it only if its trust condition matches. The deploy runs with prod secrets unlocked, shown in black.](../images/ci-cd-environment-separation/1796034185459-683855404.png)

*Two independent checks: GitHub decides whether the job may use the environment, and AWS decides whether the token may use the role.*

> **Note**
> 
> Even if someone found a way around the GitHub gate, a staging job's token says `environment:staging`, and the production role refuses it with *AccessDenied*. Separation that holds in two places is much harder to break by accident.

---

## 6. Separation Inside the Cluster

If staging and production share a Kubernetes cluster, give each namespace its own deploy service account with a namespaced Role. The staging pipeline then cannot change production workloads even with a valid kubeconfig.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: deployer
  namespace: booking-staging
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: deployer
  namespace: booking-staging
rules:
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "create", "update", "patch"]
  - apiGroups: [""]
    resources: ["configmaps", "services"]
    verbs: ["get", "list", "create", "update", "patch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: deployer
  namespace: booking-staging
subjects:
  - kind: ServiceAccount
    name: deployer
    namespace: booking-staging
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: deployer
```

*A Role and RoleBinding only grant rights inside their own namespace.*

```bash
kubectl auth can-i update deployments -n booking-staging --as=system:serviceaccount:booking-staging:deployer
kubectl auth can-i update deployments -n booking-prod --as=system:serviceaccount:booking-staging:deployer
```

*Ask the API server what the staging deployer may do in each namespace.*

Run by a cluster admin after applying the manifest, the answers are short and exactly what you want.

```plaintext
yes
no
```

---

## 7. The Same Idea in GitLab

GitLab has the same building blocks with different names. CI/CD variables have an **environment scope**, so a `DB_URL` scoped to `production` is only exposed to jobs whose `environment:name` matches. **Protected environments** limit who can deploy and can require approvals.

```yaml
deploy_staging:
  stage: deploy
  script: ./deploy.sh staging
  environment:
    name: staging
    deployment_tier: staging
  rules:
    - if: $CI_COMMIT_BRANCH == "main"

deploy_production:
  stage: deploy
  script: ./deploy.sh production
  environment:
    name: production
    deployment_tier: production
  needs: [deploy_staging]
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
      when: manual
```

*Each job names its environment. Scoped variables and protected environment rules do the rest.*

Mark the production variables as *protected* too, so they are only passed to pipelines on protected branches or tags.

---

## 8. Common Myths

**✅ Pros**

- Reality: separation lives in settings and scopes, so one workflow file is enough.
- Reality: approvals and branch policies stop honest mistakes far more often than attacks.
- Reality: masking hides values in logs, but any job that can read a secret can still use it.
- Reality: a small team gets the most from separation because one person does everything.

**❌ Cons**

- Myth: separate environments need separate repositories and separate pipelines.
- Myth: separation is only about stopping hackers.
- Myth: secrets are masked in logs, so sharing them across jobs is safe.
- Myth: a team of three engineers does not need environment rules.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Repository secrets named `X_PROD` and `X_STAGING` | Any job can pick the wrong one, like Charvi's test job | One name per secret, stored in each environment |
| Production environment with no branch policy | A job copied to a feature branch can deploy to prod | Allow only `main` or release tags |
| Reviewers set but self review allowed | The person who triggered the deploy approves it | Turn on prevent self review |
| One AWS role trusted by the whole repo | A staging job can assume production rights | Match `sub` to `environment:production` |
| Leaving old secrets after moving them | The shared copy is still readable everywhere | Delete repository level copies once environments work |

---

## 10. Interview Questions on This Topic

Expect this right after a question about how you deploy to multiple environments.

| Question | What a strong answer includes |
|---|---|
| How do you keep prod secrets away from other jobs? | Environment scoped secrets, same name per environment, nothing at repository level |
| What stops a feature branch deploying to prod? | Deployment branch policy on the environment, protected variables in GitLab |
| How are cloud credentials separated? | OIDC with a role per environment and a trust condition on the sub claim |
| Staging and prod share a cluster. Risk? | Namespaced service accounts and Roles, checked with kubectl auth can-i |
| How is this different from isolation? | Separation scopes config and access; isolation also splits infrastructure |

#### A weak answer and a strong one

> We have different secrets for dev and prod, and only seniors deploy to production.

> Each environment is a GitHub environment with its own DB_URL and role ARN under the same names, and repository secrets hold nothing environment specific. Production accepts only main, needs a team approval and blocks self review. The AWS role trusts only tokens whose sub ends in environment:production, so a staging job is refused even if it tries. After a test job once truncated a prod table through a shared secret, this is what we put in place.

The strong answer names the mechanism at every layer and shows the candidate has seen what goes wrong without it.

---

## 11. Try This Today

About 30 minutes on a free public GitHub repository.

1. Create environments `staging` and `production` under Settings, Environments.
2. Add a secret called `GREETING` to each with different values, and add yourself as a required reviewer on production with a branch rule for `main` only.
3. Write a workflow with three jobs: one with no environment, one bound to staging and one bound to production. Each runs `test -n "$GREETING" && echo set || echo empty` with `GREETING` passed through `env`.
4. Push to `main`, watch the first job print *empty*, staging print *set*, and production wait for your approval.
5. Copy the workflow to a feature branch and push. Confirm the production job is rejected by the branch rule.

Charvi ran the same experiment against the real booking API before the rollout. The copied test workflow that once truncated production now fails at the first step that asks for `DB_URL`, because there is nothing to read. Four months later the team ships to production twice a day, and every one of those deploys shows a named approver in the run history.

---

## 12. Key Takeaways

- Environment separation scopes configuration, secrets and access per environment inside the CI/CD platform and the cloud.
- Use the same secret names in every environment and keep nothing environment specific at repository level.
- Protect production with a branch policy, required reviewers and blocked self review.
- Tie each cloud role to one environment through the OIDC sub claim, and each cluster deployer to one namespace.
- One parameterized workflow plus strict scopes is safer than many copied pipelines.
- Next up is **Secret Rotation (Concept)**, which covers how to replace secrets regularly so a leaked value stops working quickly.
