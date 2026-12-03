# Service Accounts

*Security (DevSecOps) › Identity & Access Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-service-accounts

Ved was a DevOps engineer at an edtech company in Hyderabad that ran online mock exams for about 60,000 students. Every night at 1 AM, eleven scheduled jobs scored the tests, built result PDFs and sent the emails. They had worked quietly for three years.

Then a senior engineer resigned. On their last day IT disabled their Google account, exactly as the offboarding checklist said. At 1 AM all eleven jobs failed with `403 Permission denied`. They had been running with that engineer's personal credentials the whole time. Results reached students fourteen hours late, and the support team handled over 2,000 angry tickets. While fixing it, Ved found something worse: 46 downloaded service account key files across repositories and laptops, the oldest four years old, and one with the project wide `roles/editor` role sitting in a repository that had been public for a week in 2023.

Nobody had attacked them yet. Ved knew that was luck, not design, and set out to fix both problems properly.

![Map of this topic. A black header node labelled Service Accounts points to six parts. Non human identity, one per workload. Keyless access, attached accounts and federation. Across platforms, GCP, Kubernetes, AWS and Azure. Finding old keys, Ved's inventory. Why keys leak, long lived JSON files. And interview questions, what they really ask.](../images/security-devsecops-service-accounts/1796026234048-385847413.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Service Account Actually Is

> 💡 **In one line**
> 
> A service account is an identity that belongs to a program instead of a person, so automation keeps working when people leave and gets only the permissions its job needs.

People join, move and leave. Programs such as nightly jobs, CI pipelines, pods and monitoring agents keep running. When a program borrows a person's login, its life is tied to that person's employment, and every audit log says the person did things they never did.

A service account fixes both problems. It has its own name, its own permissions and its own audit trail. In RBAC terms from the last topic, it is a subject like any user, so it gets roles in exactly the same way.

> If a job breaks the day someone leaves, it was never using the right identity.

---

## 2. Service Accounts Across Platforms

Every platform has non human identities, but the names differ. AWS, for example, has no object called a service account; it uses IAM roles for the same job.

| Platform | Non human identity | How a workload gets it without a key |
|---|---|---|
| Google Cloud | Service account, name@project.iam.gserviceaccount.com | Attach it to Cloud Run, a VM or a function; the metadata server hands out tokens |
| Kubernetes | ServiceAccount object in a namespace | Kubelet mounts a short lived projected token into the pod |
| AWS | IAM role | Instance profile, Lambda execution role, EKS Pod Identity |
| Azure | Managed identity, system assigned or user assigned | The platform's identity endpoint issues Microsoft Entra ID tokens |
| GitHub Actions | No stored identity needed | OIDC token per job, exchanged for cloud credentials |

The pattern is the same everywhere: the platform proves which workload is running and issues a token that expires on its own. The risky path is the one that skips this, a long lived key copied into a file or a CI secret.

---

## 3. Why Downloaded Keys Are the Real Problem

A Google Cloud service account can have user managed keys: JSON files with a private key inside. By default these keys never expire. Anyone holding the file can act as the service account from any laptop in the world, and the logs only show the service account's name.

- **They get copied:** into repositories, Docker images, Slack messages and CI variables.
- **They outlive their purpose:** Ved's oldest key belonged to a job deleted two years earlier.
- **They are hard to trace:** if a key is used from outside, you see the service account, not who held the file.
- **They are rarely rotated:** rotation means updating every place a copy lives, so teams avoid it.

> **Note**
> 
> Google Cloud has an organisation policy constraint, iam.disableServiceAccountKeyCreation, that blocks new keys. Newer organisations have it enforced by default. Treat any exception to it as a decision that needs a written reason.

---

## 4. Creating a Dedicated Service Account

Ved started with the report job. One workload, one service account, permission on one bucket only, instead of a project wide role.

```bash
gcloud iam service-accounts create report-runner \
  --display-name="Nightly report job" \
  --project=edu-prod
gcloud storage buckets add-iam-policy-binding gs://edu-reports-prod \
  --member="serviceAccount:report-runner@edu-prod.iam.gserviceaccount.com" \
  --role="roles/storage.objectCreator"
```

*Create the identity, then grant it a narrow role on the single bucket it writes to.*

- **report-runner:** named after the job, so anyone reading audit logs knows what it is.
- **roles/storage.objectCreator:** can create objects but cannot read, list or delete them. A report writer does not need more.
- **Bucket level binding:** the grant applies to `edu-reports-prod` only, not every bucket in the project.

Then the job itself moved to Cloud Run and ran as that identity. No key was ever created.

```bash
gcloud run deploy report-api \
  --image=asia-south1-docker.pkg.dev/edu-prod/apps/report-api:1.4.2 \
  --region=asia-south1 \
  --service-account=report-runner@edu-prod.iam.gserviceaccount.com
```

*The --service-account flag attaches the identity. The Google client libraries pick it up automatically.*

![How an attached service account works, top to bottom. A Cloud Run container runs as report-runner. It asks the metadata server built into the platform, highlighted in yellow, for credentials. The metadata server returns a short lived access token valid for about one hour, also in yellow. The Cloud Storage API checks the IAM binding for report-runner. The report is written with no key file anywhere, shown in black.](../images/security-devsecops-service-accounts/1796026235035-363177385.png)

*The platform vouches for the workload. The code never sees a private key.*

---

## 5. Pipelines Without Keys: Workload Identity Federation

The deploy pipeline used to hold the `roles/editor` key as a GitHub secret. Ved replaced it with Workload Identity Federation: GitHub issues a signed OIDC token for each job, Google's Security Token Service checks it against an attribute condition such as the repository name, and the job impersonates a deployer service account for about an hour.

```yaml
name: deploy-report-api
on:
  push:
    branches: [main]
permissions:
  contents: read
  id-token: write
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: google-github-actions/auth@v2
        with:
          workload_identity_provider: projects/482913374655/locations/global/workloadIdentityPools/github/providers/edu-repos
          service_account: report-deployer@edu-prod.iam.gserviceaccount.com
      - uses: google-github-actions/setup-gcloud@v2
      - run: |
          gcloud run deploy report-api \
            --image="asia-south1-docker.pkg.dev/edu-prod/apps/report-api:${GITHUB_SHA}" \
            --region=asia-south1 \
            --service-account=report-runner@edu-prod.iam.gserviceaccount.com
```

*.github/workflows/deploy.yml, checked with actionlint. Note the two identities: report-deployer deploys, report-runner runs.*

![Workload Identity Federation in two rows. Top row from left to right: a GitHub job with id-token write permission sends its OIDC token to Google STS, highlighted in yellow, which checks the repository condition. The job then impersonates the report-deployer service account. Bottom row: a one hour token for the deployer, highlighted in yellow, is used to deploy to Cloud Run with no stored secret, shown in black.](../images/security-devsecops-service-accounts/1796026235875-402252119.png)

*The pipeline proves where it runs. There is nothing in GitHub secrets to steal.*

Deploying a service that runs as another service account needs the `roles/iam.serviceAccountUser` role on that account. This stops anyone who can deploy from quietly borrowing a more powerful identity.

---

## 6. Service Accounts in Kubernetes

Inside the GKE cluster, a worker pod also wrote reports. Every namespace has a `default` ServiceAccount and every pod uses it unless told otherwise, so Ved created a named one and turned off automatic API tokens, because this worker never talks to the Kubernetes API.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: report-runner
  namespace: reports
automountServiceAccountToken: false
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-worker
  namespace: reports
spec:
  replicas: 2
  selector:
    matchLabels:
      app: report-worker
  template:
    metadata:
      labels:
        app: report-worker
    spec:
      serviceAccountName: report-runner
      containers:
        - name: worker
          image: asia-south1-docker.pkg.dev/edu-prod/apps/report-worker:1.4.2
```

*report-worker.yaml: a named identity per workload, and no Kubernetes API token mounted when the app does not need one.*

With GKE Workload Identity Federation, Ved granted the bucket role straight to that Kubernetes identity. No Google service account key and no node level credentials are involved.

```bash
gcloud storage buckets add-iam-policy-binding gs://edu-reports-prod \
  --member="principal://iam.googleapis.com/projects/482913374655/locations/global/workloadIdentityPools/edu-prod.svc.id.goog/subject/ns/reports/sa/report-runner" \
  --role="roles/storage.objectCreator"
```

*The principal names the namespace and the ServiceAccount, so only pods running as reports/report-runner get this access.*

Since Kubernetes 1.24, ServiceAccounts no longer get a never expiring token Secret created automatically. Pods receive projected tokens that expire and are refreshed by the kubelet. When you need a token for a quick test, ask for a short one:

```bash
kubectl create token report-runner -n reports --duration=10m
```

*Issues a signed token valid for ten minutes. Nothing is stored in the cluster.*

---

## 7. Ved's Inventory, Done Properly

With the pattern ready, Ved hunted down the 46 old keys. For each service account, one command lists keys that people created and downloaded. The output below is from the company's production project; your IDs will differ.

```bash
gcloud iam service-accounts keys list \
  --iam-account=legacy-etl@edu-prod.iam.gserviceaccount.com \
  --managed-by=user
```

*--managed-by=user hides the Google managed keys that rotate on their own.*

```plaintext
KEY_ID                                    CREATED_AT            EXPIRES_AT            DISABLED
9c1e5b7a2f3d4e6b8a0c1d2e3f4a5b6c7d8e9f01  2022-03-14T09:12:44Z  9999-12-31T23:59:59Z  False
```

An expiry date in the year 9999 means the key never expires. Ved worked through every service account the same way:

1. **List** every service account and its user managed keys, with the owner team next to each.
2. **Check usage** with Policy Analyzer's activity analysis and Cloud Audit Logs to see which keys were used in the last 90 days.
3. **Move the workload** to an attached service account or federation, one job at a time.
4. **Disable the key first** with `gcloud iam service-accounts keys disable` and wait a week for anything that breaks.
5. **Delete the key** once nothing complains, then delete service accounts nobody uses.
6. **Enforce** the key creation policy on the whole organisation so new keys need an exception.

> 💡 **What changed**
> 
> Two months later, 46 keys had become 2, both documented exceptions for an on premises scanner with a 90 day rotation. The eleven nightly jobs ran as five dedicated service accounts. When another engineer left in March, IT disabled their account and nothing at 1 AM noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: a service account is a full identity with permissions and can be as dangerous as an admin user.
- Reality: most workloads on GCP, AWS and Azure need no key at all.
- Reality: one shared automation account hides who did what and widens every breach.
- Reality: a private repository leaks too, through forks, laptops and old clones.

**❌ Cons**

- Myth: service accounts are harmless because no human logs in with them.
- Myth: every app needs a downloaded key file to reach the cloud.
- Myth: one service account for all automation is simpler and fine.
- Myth: keys in a private repository are safe.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running jobs with a person's credentials | Jobs fail when the person leaves; logs blame the wrong person | Give each job its own service account |
| Granting roles/editor or Owner to automation | One leaked identity can change almost anything | Grant narrow roles on specific resources |
| Downloading keys by default | Never expiring secrets spread everywhere | Attach identities or use Workload Identity Federation |
| Using the default Kubernetes ServiceAccount | Every pod in the namespace shares one identity | Create one ServiceAccount per workload |
| Deleting old keys straight away | An unknown job breaks at 1 AM | Disable first, watch, then delete |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a service account? | A non human identity for a workload, with its own roles and audit trail |
| Why avoid service account keys? | Long lived, copyable, hard to trace; prefer attached identities and federation |
| How does GitHub Actions reach GCP without a key? | OIDC token, Workload Identity Federation, attribute condition, impersonation |
| What is the AWS equivalent? | IAM roles through instance profiles, execution roles and EKS Pod Identity |
| How do you clean up old keys? | Inventory, check usage, migrate, disable, delete, enforce policy |

#### A weak answer and a strong one

> A service account is an account for apps. We download its JSON key and store it in GitHub secrets so the pipeline can deploy.

> A service account is a non human identity, one per workload, with narrow roles. I avoid keys: Cloud Run and GKE get attached identities, and GitHub Actions uses Workload Identity Federation limited to our repository. At my last job I cut 46 user managed keys to 2 documented exceptions and enforced the key creation policy for the organisation.

The strong answer shows the model, the keyless pattern and a measured result. The weak one describes exactly the setup that gets companies breached.

---

## 11. Try This Today

About 20 minutes, free, on a laptop with kind or any local cluster.

- **Create an identity:** `kubectl create namespace reports` then `kubectl create serviceaccount report-runner -n reports`.
- **Get a short token:** run `kubectl create token report-runner -n reports --duration=10m` and paste it into a JWT decoder to read the `exp` and `sub` claims.
- **Check its access:** run `kubectl auth can-i list pods -n reports --as=system:serviceaccount:reports:report-runner`. It should say no until you bind a role.
- **If you use Google Cloud:** open IAM, then Service accounts, and count how many user managed keys your project has.

---

## 12. Key Takeaways

- A service account is an identity for a program, so automation survives people leaving and logs stay honest.
- Give each workload its own service account with narrow roles on specific resources.
- Downloaded keys are the main risk; prefer attached identities, Workload Identity Federation and managed identities.
- In Kubernetes, avoid the default ServiceAccount and switch off API tokens a pod does not need.
- Clean up old keys by disabling first, then deleting, then enforcing a policy.
- Next up is **Multi-Factor Authentication (MFA)**, which protects the human side of access by asking for a second proof that a password alone cannot give.
