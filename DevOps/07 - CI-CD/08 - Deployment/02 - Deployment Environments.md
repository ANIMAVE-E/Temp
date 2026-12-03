# Deployment Environments

*CI/CD › Deployment*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-deployment-environments

Saanvi ran the platform team at a healthtech startup in Hyderabad that built an appointment booking app for 140 clinics. The company had "environments" on paper: a staging URL and a production URL. In practice both lived in one AWS account, staging read its settings from a copy of the production `.env` file, and the staging database had been restored from a production snapshot "to make testing realistic".

One Tuesday a QA engineer ran a test of the reminder job in staging. It worked perfectly. Within four minutes, 1,800 real patients received an SMS that said "TEST reminder: your appointment with Dr Test is at 9 AM". Staging had real phone numbers from the snapshot and the live SMS provider key from the copied file. The clinics' phones rang for the rest of the day, the SMS bill jumped by about ₹900, and the compliance officer wanted to know why patient data was sitting in a test system at all.

Nobody had done anything strange. The environments simply were not separate. That is what this topic fixes.

![Map of this topic. At the top is Deployment Environments. Below it are six parts. What one is, a separate place to run. In GitHub Actions, vars, secrets and reviewers. The usual tiers, dev, test, staging and prod. Staging parity, what must match prod. Isolation and config, accounts and overlays. And interview questions, what they really ask.](../images/ci-cd-deployment-environments/1796034371449-222240904.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Environment Is

> 💡 **In one line**
> 
> A deployment environment is a complete, separate place where one version of your application runs, with its own infrastructure, configuration, secrets and data, created for one purpose such as development, testing or serving real users.

An environment is more than a URL. It is the cluster or servers, the database, the queues, the DNS names, the secrets, the third party accounts and the people allowed to change it. Two environments are only really separate when a mistake in one cannot touch any of those things in the other.

The application code is the same in every environment. What changes is **configuration**: which database to talk to, which SMS mode to use, how many replicas to run, how chatty the logs are. Keeping code identical and config separate is what lets the same image move safely from one environment to the next.

---

## 2. The Usual Environments and What Each Is For

Most teams use some version of these. Smaller teams merge test and staging; bigger ones add performance or pre production tiers.

| Environment | Purpose | Who uses it | Data |
|---|---|---|---|
| Local | Write and run code on a laptop | One developer | Seed data, Docker containers |
| Development | First shared deploy of merged code | All developers | Fake, reset often |
| Preview | One short lived copy per pull request | Reviewers, QA | Fake, deleted with the PR |
| Test or QA | Automated and manual testing | QA team, test suites | Known test fixtures |
| Staging | Final rehearsal, built like production | QA, product, on call | Masked or synthetic |
| Production | Serves real users | Customers; only the pipeline deploys | Real, protected |

A change moves left to right. Each step is a little more like production and a little more strictly controlled. The next few topics cover development, staging and production one by one; here we look at what they have in common.

---

## 3. How Separate Is Separate

You can isolate environments at different levels. Stronger isolation costs a bit more, but it is the difference between a bad day and a data breach.

| Isolation level | Example | What it protects | What it does not |
|---|---|---|---|
| Namespace | booking-staging and booking-prod in one EKS cluster | Names and quotas | Cluster upgrades, node failures, admin mistakes |
| Cluster | One EKS cluster per environment | Workloads and upgrades | IAM, VPC and billing still shared |
| Cloud account | Separate AWS accounts under an Organization | IAM, network, data, blast radius | Nothing big; this is the usual target |

![Account level isolation from top to bottom. An AWS Organization, one bill with guardrail policies, sits at the top. Under it are three accounts: the dev account, cheap and open to developers; the staging account, which mirrors the production setup; and the prod account, highlighted, where only the pipeline deploys. The dev account runs a shared EKS cluster with fake data and sandbox SMS. The staging account has its own EKS and RDS with masked data and test SMS. The prod account, highlighted, has production EKS and RDS with real patients and live SMS.](../images/ci-cd-deployment-environments/1796034376901-687343612.png)

*One account per environment means a staging credential simply cannot reach production data.*

Azure does the same with separate subscriptions under management groups, and Google Cloud with separate projects under folders. Whatever the cloud, the rule is the same: production data and production secrets live where only production can reach them.

---

## 4. Same Image, Different Config

Kustomize, built into `kubectl`, is a common way to keep one base manifest and a small overlay per environment. The base Deployment reads its settings from a ConfigMap and a Secret. Each overlay only says what is different.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: booking-staging
resources:
  - ../../base
images:
  - name: booking-api
    newName: 222233334444.dkr.ecr.ap-south-1.amazonaws.com/booking-api
    newTag: 9b41d7c
configMapGenerator:
  - name: booking-config
    literals:
      - APP_ENV=staging
      - LOG_LEVEL=debug
      - SMS_MODE=sandbox
      - DB_HOST=booking-staging.cluster-abc123.ap-south-1.rds.amazonaws.com
```

*k8s/overlays/staging/kustomization.yaml: staging namespace, sandbox SMS, debug logs.*

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: booking-prod
resources:
  - ../../base
images:
  - name: booking-api
    newName: 222233334444.dkr.ecr.ap-south-1.amazonaws.com/booking-api
    newTag: 9b41d7c
replicas:
  - name: booking-api
    count: 4
configMapGenerator:
  - name: booking-config
    literals:
      - APP_ENV=production
      - LOG_LEVEL=info
      - SMS_MODE=live
      - DB_HOST=booking-prod.cluster-def456.ap-south-1.rds.amazonaws.com
```

*k8s/overlays/production/kustomization.yaml: same image tag, four replicas, live SMS.*

Notice both overlays pin the same image tag. You can check exactly what differs by rendering both and comparing them. This output is from `kubectl` 1.36 with its bundled Kustomize; the hash suffixes will differ for you.

```bash
diff <(kubectl kustomize k8s/overlays/staging) <(kubectl kustomize k8s/overlays/production)
```

```plaintext
3,6c3,6
<   APP_ENV: staging
<   DB_HOST: booking-staging.cluster-abc123.ap-south-1.rds.amazonaws.com
<   LOG_LEVEL: debug
<   SMS_MODE: sandbox
---
>   APP_ENV: production
>   DB_HOST: booking-prod.cluster-def456.ap-south-1.rds.amazonaws.com
>   LOG_LEVEL: info
>   SMS_MODE: live
9,10c9,10
<   name: booking-config-8c8gmc66k9
<   namespace: booking-staging
---
>   name: booking-config-9452fcmfg6
>   namespace: booking-prod
16c16
<   namespace: booking-staging
---
>   namespace: booking-prod
18c18
<   replicas: 1
---
>   replicas: 4
```

That short diff is the whole difference between staging and production for this service. If someone accidentally changes the image tag in only one overlay, it shows up here before it shows up in an incident.

> **Note**
> 
> Secrets never go in these files. ConfigMaps hold harmless settings; passwords and API keys come from the environment's secret store at deploy time, or from AWS Secrets Manager through the External Secrets Operator.

---

## 5. Environments in GitHub Actions

GitHub has a feature literally called environments, found under the repository's Settings. Each environment can hold its own **variables** and **secrets**, and production can have **protection rules**: required reviewers, a wait timer and a list of branches allowed to deploy. A job only gets an environment's secrets when it declares that environment.

```yaml
name: deploy-env

on:
  workflow_call:
    inputs:
      target:
        required: true
        type: string

permissions:
  contents: read
  id-token: write

jobs:
  deploy:
    runs-on: ubuntu-24.04
    environment:
      name: ${{ inputs.target }}
      url: ${{ vars.APP_URL }}
    concurrency: deploy-${{ inputs.target }}
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ vars.DEPLOY_ROLE_ARN }}
          aws-region: ap-south-1
      - run: aws eks update-kubeconfig --name "${{ vars.CLUSTER_NAME }}" --region ap-south-1
      - name: Sync secrets for this environment
        env:
          SMS_API_KEY: ${{ secrets.SMS_API_KEY }}
          DB_PASSWORD: ${{ secrets.DB_PASSWORD }}
          NAMESPACE: ${{ vars.NAMESPACE }}
        run: |
          kubectl -n "$NAMESPACE" create secret generic booking-secrets \
            --from-literal=SMS_API_KEY="$SMS_API_KEY" \
            --from-literal=DB_PASSWORD="$DB_PASSWORD" \
            --dry-run=client -o yaml | kubectl apply -f -
      - run: kubectl apply -k "k8s/overlays/${{ inputs.target }}"
      - run: kubectl -n "${{ vars.NAMESPACE }}" rollout status deployment/booking-api --timeout=300s
```

*.github/workflows/deploy-env.yml: one reusable deploy job that reads everything from the chosen environment.*

```yaml
name: deploy

on:
  push:
    branches: [main]

permissions:
  contents: read
  id-token: write

jobs:
  staging:
    uses: ./.github/workflows/deploy-env.yml
    with:
      target: staging
    secrets: inherit

  production:
    needs: staging
    uses: ./.github/workflows/deploy-env.yml
    with:
      target: production
    secrets: inherit
```

*.github/workflows/deploy.yml: staging first, then production with the same steps.*

![How one image reaches two environments, top to bottom. At the top is one image, booking-api:9b41d7c. It goes into two overlays: overlays/staging with 1 replica and debug logs, and overlays/production with 4 replicas and info logs. Each overlay is deployed through a GitHub environment, highlighted: the staging environment with staging vars and secrets, and the production environment with reviewers and production secrets. They land in booking-staging on the staging cluster and booking-prod on the production cluster.](../images/ci-cd-deployment-environments/1796034377696-28363414.png)

*The image never changes on the way. Only the overlay, the variables and the secrets do.*

- **environment.name:** picks the GitHub environment, so `vars.CLUSTER_NAME` and `secrets.SMS_API_KEY` resolve to that environment's values.
- **vars.DEPLOY_ROLE_ARN:** a different IAM role in a different AWS account for each environment. The staging role has no rights in the production account.
- **create secret ... --dry-run=client -o yaml | kubectl apply -f -:** creates or updates the Kubernetes Secret without failing when it already exists.
- **needs: staging:** production only runs after staging finished, and then it waits for the reviewers set on the production environment.

To see which environments a repository has, the GitHub CLI can list them. The output below is from Saanvi's repository after the clean up.

```bash
gh api repos/{owner}/{repo}/environments --jq '.environments[].name'
```

```plaintext
development
production
staging
```

---

## 6. Keeping Staging Honest

Staging is only useful if passing in staging predicts passing in production. That is called **environment parity**. Some things must match; some can safely differ.

| Must match production | Can differ from production |
|---|---|
| Container image and app version | Number of replicas and node size |
| Kubernetes and database engine versions | Amount of data |
| Network rules, ingress and TLS setup | Log level |
| How secrets are injected | Third party mode: sandbox instead of live |
| Deploy script and pipeline steps | Cost saving schedules, such as scaling down at night |

> 💡 **Data is the dangerous difference**
> 
> Never copy raw production data into lower environments. Use synthetic data, or a masked copy where names, phone numbers and emails are replaced. In India, personal data is covered by the Digital Personal Data Protection Act, so this is a compliance question as well as a good habit.

---

## 7. Saanvi's Environments, Done Properly

The team spent two sprints on it. These were the steps.

1. **Split the accounts:** create dev, staging and prod accounts under one AWS Organization, with guardrail policies.
2. **Replace the data:** delete the snapshot copy from staging and load 5,000 synthetic patients with fake phone numbers.
3. **Separate the secrets:** staging gets the SMS provider's sandbox key; the live key exists only in the production environment.
4. **Use overlays:** one Kustomize base, one overlay per environment, reviewed in pull requests.
5. **Scope GitHub environments:** per environment variables, secrets and IAM roles, with reviewers on production.
6. **Label everything:** every pod gets `APP_ENV`, and the app refuses to start if `APP_ENV` and the database host disagree.

A month later another QA engineer ran the same reminder test in staging. 5,000 fake patients got reminders in the SMS sandbox dashboard, the test passed, and not a single real phone buzzed. The compliance officer signed off on the audit the same week.

---

## 8. Common Myths

**✅ Pros**

- Reality: masked or synthetic data finds almost every bug real data does, without the legal risk.
- Reality: account level separation is cheap; you pay for resources, not for accounts.
- Reality: staging can be smaller, as long as versions, config shape and deploy steps match.
- Reality: separate environments speed teams up, because people test boldly when nothing real can break.

**❌ Cons**

- Myth: staging needs a copy of production data to be realistic.
- Myth: separate cloud accounts per environment are only for large companies.
- Myth: staging must be the same size as production to be useful.
- Myth: more environments just slow releases down.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying the production .env to staging | Staging calls live payment or SMS systems | Give every environment its own secrets |
| Restoring production snapshots into staging | Real personal data leaks into a less protected place | Use synthetic or masked data |
| One namespace per environment in one cluster only | A cluster upgrade or admin mistake hits everything | At least separate production from the rest |
| Different image tags per overlay | Staging tests one build, production runs another | Pin the same tag and diff the overlays |
| Repository wide secrets for production | Any workflow can read production keys | Use environment scoped secrets with reviewers |
| No environment label in logs | Engineers debug the wrong system at 2 AM | Set APP_ENV and show it in every log line |

---

## 10. Interview Questions on This Topic

Environment questions come up early, and good answers quickly show real experience.

| Question | What a strong answer includes |
|---|---|
| What environments do you use and why? | Dev, test, staging, prod with a clear purpose for each and who can deploy |
| How do you isolate environments? | Namespace vs cluster vs account, and why prod gets its own account |
| Same code, different config: how? | Overlays or Helm values, env vars, secrets from a store, never baked into the image |
| What is environment parity? | What must match prod, what can differ, and why data should never be copied raw |
| How do you protect production secrets? | Environment scoped secrets, OIDC roles per account, reviewers on deploys |

#### A weak answer and a strong one

> We have dev, staging and prod. Staging is where we test before going to prod.

> We run dev, staging and prod in separate AWS accounts. The same image goes to all three, and only Kustomize overlays and environment scoped secrets change. Staging matches production versions and deploy steps but uses masked data and sandbox third parties. We learned that the hard way after staging once sent real SMS from a copied config.

The strong answer covers purpose, isolation, config and data, and ends with a lesson learned. That is exactly the shape interviewers look for.

---

## 11. Try This Today

Practise environments for free on your laptop and on GitHub.

- **Cluster:** create a local cluster with `kind create cluster`, then create namespaces `app-staging` and `app-prod`.
- **Overlays:** write a base Deployment and two overlays that change only the namespace, replicas and one ConfigMap value.
- **Compare:** run the `diff` of both rendered overlays and check that the image tag line does not appear.
- **GitHub:** in a public repository create staging and production environments, give each a variable called `GREETING`, add yourself as a reviewer on production, and write a workflow that prints the variable from each.

---

## 12. Key Takeaways

- An environment is a full, separate place to run your app, with its own infrastructure, config, secrets and data.
- The same image runs everywhere; only configuration changes between environments.
- Isolate production at the account, subscription or project level, not just with a namespace.
- Keep staging close to production in versions and deploy steps, but never copy raw production data into it.
- Next up is **Development**, which looks closely at the first shared environment, where merged code lands every day and breaking things is allowed.
