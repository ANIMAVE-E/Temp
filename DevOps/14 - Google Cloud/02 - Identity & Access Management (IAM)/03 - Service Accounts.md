# Service Accounts

*Google Cloud › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-service-accounts

Aadhya was the senior DevOps engineer at a logistics startup in Gurugram that handled deliveries for about 2,000 online sellers. On a Saturday at 11:40 PM, an alert email from Google Cloud said a service account key for `dispatch-ci` had been found in a public GitHub repository. An intern had pushed a test project that afternoon with a JSON key file inside it. The account had the Editor role on production.

By the time Aadhya logged in, someone had used the key to start 48 large VMs across four regions to mine cryptocurrency. Deleting the key, the VMs and the firewall rules the attacker had added took until 4 AM. The bill for those few hours came to about ₹2.4 lakh. On Monday, Aadhya searched laptops, CI settings and old repositories and found 23 more service account keys that nobody could fully explain.

Service accounts were not the problem. Every team needs them. The problem was how the company let code prove who it was. This lesson covers service accounts properly, and shows how Aadhya's team got to zero keys.

![Map of this topic. A black header node, Service Accounts, points to six parts. What it is, an identity for code. Three kinds, yours, default and service agents. How code gets tokens, ADC and the metadata server. Keys, why they are risky. Going keyless, impersonation and federation. Interview questions, what they really ask.](../images/gcp-service-accounts/1796026664832-340789252.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Service Account Is

> 💡 **In one line**
> 
> A service account is a Google Cloud identity for a program instead of a person: it has an email address, it holds IAM roles like any member, and code acting as it gets short lived access tokens instead of typing a password.

A service account plays two roles at once. It is a **member**, so you grant it roles on buckets, datasets or projects. It is also a **resource**, so it has its own IAM policy that controls who may use it, attach it or act as it.

Service accounts cannot sign in to the Cloud console with a password. Code gets credentials in one of three ways: the account is attached to the resource running the code, someone allowed to impersonate it asks for a token, or the code uses a downloaded key file. The first two are safe defaults. The third is what burned Aadhya.

---

## 2. The Three Kinds You Will See

| Kind | Email looks like | Who creates it | What to do |
|---|---|---|---|
| User managed | dispatch-api@dispatch-prod.iam.gserviceaccount.com | You | One per workload, with narrow roles |
| Default | PROJECT_NUMBER-compute@developer.gserviceaccount.com | Google, when you enable Compute Engine and some other services | Do not use for real workloads; remove broad roles |
| Service agent | service-PROJECT_NUMBER@gcp-sa-pubsub.iam.gserviceaccount.com | Google, for its own services | Leave its roles alone unless the docs say otherwise |

In older projects the Compute Engine default service account was automatically given the Editor role, and many VMs and GKE nodes still run as it. Organizations created since May 2024 enforce a policy that stops this automatic grant. Either way, a dedicated account per workload is the better habit.

---

## 3. How Code Gets Credentials

Google's client libraries and `gcloud` use **Application Default Credentials**, usually called ADC. Your code never names a credential. The library looks in a fixed order and uses the first one it finds.

![How Application Default Credentials are found, in two rows. Top row: the client library asks for ADC, then checks first whether the GOOGLE_APPLICATION_CREDENTIALS environment variable points to a key file, then second whether a gcloud ADC file exists, which is typical on a laptop. Bottom row: third, it asks the metadata server for the attached service account, highlighted in yellow, which returns a short lived token valid for about one hour, shown in black.](../images/gcp-service-accounts/1796026667069-487688118.png)

*On Cloud Run, GKE and Compute Engine, step 3 does the work and no file is involved.*

On a VM with an attached service account, you can ask the metadata server directly. Run this on any Compute Engine VM; your email will differ.

```bash
curl -s -H "Metadata-Flavor: Google" \
  "http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/email"
```

*The Metadata-Flavor header is required, which blocks simple request forgery tricks.*

```plaintext
report-runner@dispatch-prod.iam.gserviceaccount.com
```

Ask the `token` path instead of `email` and you get a short lived OAuth access token. The token below is shortened.

```plaintext
{"access_token":"ya29.c.c0ASRK0GZ...","expires_in":3599,"token_type":"Bearer"}
```

The library refreshes this token by itself before it expires. Your Python code stays free of any credential logic:

```python
from google.cloud import bigquery, storage

bq = bigquery.Client()
gcs = storage.Client()

sql = "SELECT COUNT(*) AS total FROM `dispatch-prod.ops.shipments` WHERE DATE(created_at) = CURRENT_DATE()"
rows = list(bq.query(sql).result())

bucket = gcs.bucket("dispatch-reports")
bucket.blob("daily/shipments.txt").upload_from_string(str(rows[0].total))
```

*The same code works on a laptop with gcloud ADC and on Cloud Run with an attached account.*

---

## 4. Creating, Granting and Attaching

#### Create one account for one job

```bash
gcloud iam service-accounts create report-runner \
  --project=dispatch-prod \
  --display-name="Daily shipment report"
```

```plaintext
Created service account [report-runner].
```

#### Grant only what the job needs

```bash
gcloud projects add-iam-policy-binding dispatch-prod \
  --member="serviceAccount:report-runner@dispatch-prod.iam.gserviceaccount.com" \
  --role="roles/bigquery.jobUser"

gcloud storage buckets add-iam-policy-binding gs://dispatch-reports \
  --member="serviceAccount:report-runner@dispatch-prod.iam.gserviceaccount.com" \
  --role="roles/storage.objectCreator"
```

*Run queries in the project, and write objects only in one bucket. Reading the shipments table needs a BigQuery Data Viewer grant on that dataset too.*

#### Attach it to the workload

```bash
gcloud run deploy report-job \
  --image=asia-south1-docker.pkg.dev/dispatch-prod/apps/report:1.4.0 \
  --region=asia-south1 \
  --service-account=report-runner@dispatch-prod.iam.gserviceaccount.com
```

*Compute Engine uses the same --service-account flag on gcloud compute instances create.*

> **Note**
> 
> To attach a service account to a VM or Cloud Run service, the person deploying needs `roles/iam.serviceAccountUser` on that service account. Anyone with that role can run code as the account, so treat it as carefully as the account's own roles.

---

## 5. Keys: Why They Are the Risk

A service account key is a JSON file with a private key inside. Anyone who has the file can act as the account from anywhere in the world. User managed keys do not expire by default, each account can hold up to 10 of them, and a copy in a laptop's Downloads folder is invisible to your security team.

```bash
gcloud iam service-accounts keys list \
  --iam-account=dispatch-ci@dispatch-prod.iam.gserviceaccount.com \
  --managed-by=user \
  --format="table(name.basename(), validAfterTime, validBeforeTime)"
```

*Lists keys you created. Google managed keys are rotated by Google and are not listed here.*

```plaintext
NAME                                      VALID_AFTER_TIME      VALID_BEFORE_TIME
8d1f3c0e2b7a4c9d0e1f2a3b4c5d6e7f8a9b0c1d  2025-02-11T09:14:22Z  9999-12-31T23:59:59Z
2a7c9e1f4b6d8a0c2e4f6a8b0d2c4e6f8a0b2c4d  2026-06-03T13:40:05Z  9999-12-31T23:59:59Z
```

That `9999-12-31` date means "never expires". If a key leaks, disable it first so it stops working immediately, then delete it once you are sure nothing legitimate still uses it:

```bash
gcloud iam service-accounts keys disable 8d1f3c0e2b7a4c9d0e1f2a3b4c5d6e7f8a9b0c1d \
  --iam-account=dispatch-ci@dispatch-prod.iam.gserviceaccount.com
```

Organizations created since May 2024 enforce the `iam.disableServiceAccountKeyCreation` constraint by default, so nobody can create new keys unless an admin makes an exception. Older organizations should turn it on themselves.

---

## 6. Going Keyless: Impersonation and Federation

#### Impersonation for engineers

When an engineer needs to test as a service account, grant their group `roles/iam.serviceAccountTokenCreator` on that one account. They then get short lived tokens with their own login, and Cloud Audit Logs record who did it.

```bash
gcloud iam service-accounts add-iam-policy-binding \
  report-runner@dispatch-prod.iam.gserviceaccount.com \
  --member="group:sec-data-oncall@example.com" \
  --role="roles/iam.serviceAccountTokenCreator"

gcloud storage ls gs://dispatch-reports \
  --impersonate-service-account=report-runner@dispatch-prod.iam.gserviceaccount.com
```

*The second command runs as report-runner for that one call.*

#### Workload identity federation for code outside Google Cloud

GitHub Actions, GitLab, AWS and Azure workloads can all exchange their own signed tokens for Google credentials. No key ever exists.

![Keyless deploy from GitHub Actions, in two rows. Top row: the GitHub job gets an OIDC token, then Google STS, the Security Token Service, highlighted in yellow, checks the workload identity provider and its condition, then the job impersonates the deployer service account. Bottom row: Google returns an access token that expires in one hour, and gcloud run deploy runs with no key stored anywhere, shown in black.](../images/gcp-service-accounts/1796026673825-174615148.png)

*The only trust is between GitHub's token issuer and your workload identity pool.*

```bash
gcloud iam workload-identity-pools create github \
  --location=global \
  --display-name="GitHub Actions"

gcloud iam workload-identity-pools providers create-oidc dispatch-repo \
  --location=global \
  --workload-identity-pool=github \
  --issuer-uri="https://token.actions.githubusercontent.com" \
  --attribute-mapping="google.subject=assertion.sub,attribute.repository=assertion.repository" \
  --attribute-condition="assertion.repository=='example-org/dispatch-api'"

gcloud iam service-accounts add-iam-policy-binding \
  deployer@dispatch-prod.iam.gserviceaccount.com \
  --role="roles/iam.workloadIdentityUser" \
  --member="principalSet://iam.googleapis.com/projects/418203776154/locations/global/workloadIdentityPools/github/attribute.repository/example-org/dispatch-api"
```

*The attribute condition makes sure only this one repository can use the pool.*

```yaml
name: deploy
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
          workload_identity_provider: projects/418203776154/locations/global/workloadIdentityPools/github/providers/dispatch-repo
          service_account: deployer@dispatch-prod.iam.gserviceaccount.com
      - uses: google-github-actions/setup-gcloud@v2
      - run: gcloud run deploy dispatch-api --source . --region asia-south1 --quiet
```

*id-token: write lets the job request an OIDC token. Checked with actionlint and yamllint.*

Inside GKE, **Workload Identity Federation for GKE** does the same job for pods, so Kubernetes service accounts get Google credentials without keys. You will meet it again in the GKE module.

---

## 7. Aadhya's Fix, Step by Step

1. **Contain:** disable and delete the leaked key, stop the attacker's VMs and remove Editor from `dispatch-ci`.
2. **Inventory:** list every user managed key in every project and map each of the 23 keys to an owner and a job.
3. **One account per workload:** create dedicated accounts like `report-runner` and `deployer` with narrow roles.
4. **Attach instead of copy:** move Cloud Run and VM workloads to attached service accounts.
5. **Federate CI:** switch GitHub Actions to workload identity federation and delete the CI keys.
6. **Lock it in:** enforce `iam.disableServiceAccountKeyCreation` at the organization and give engineers impersonation instead of keys.

Three weeks later the key count was zero. When a laptop was stolen from a car in Noida in October, Aadhya's only task was to disable the person's Google account. There was nothing on that laptop that could act as production by itself.

> 💡 **What changed**
> 
> Credentials stopped being files that could be copied. Every token was now short lived, tied to a running workload or a named person, and written to the audit logs.

---

## 8. Common Myths

**✅ Pros**

- Reality: attached accounts and federation get tokens without any file, which is safer and easier.
- Reality: access tokens from the metadata server expire in about an hour and refresh automatically.
- Reality: serviceAccountUser lets someone run code as the account, so it is a powerful role.
- Reality: one dedicated account per workload makes audits and incident response much simpler.

**❌ Cons**

- Myth: code outside a laptop always needs a JSON key file to call Google APIs.
- Myth: keyless means tokens that never expire.
- Myth: serviceAccountUser is a harmless helper role.
- Myth: one shared service account for all apps is simpler and good enough.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing a key file to Git | Anyone who finds it acts as the account | No keys; use attached accounts or federation |
| Giving a service account Editor | One compromise reaches the whole project | Grant narrow predefined roles per job |
| Running everything as the default account | All workloads share one broad identity | Create one account per workload |
| Granting serviceAccountUser widely | People can deploy code that runs as powerful accounts | Grant it on specific accounts only |
| Setting GOOGLE_APPLICATION_CREDENTIALS in production | A key file sits on disk and wins over the attached account | Leave it unset so the metadata server is used |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a service account? | Identity for code, both a member and a resource, uses short lived tokens |
| How does an app on Cloud Run authenticate? | ADC finds the attached account through the metadata server |
| Why avoid service account keys? | Long lived, copyable, hard to track; use attachment, impersonation or federation |
| serviceAccountUser vs serviceAccountTokenCreator? | Attach the account to resources vs mint tokens to act as it directly |
| How does GitHub Actions deploy without a key? | OIDC token, workload identity pool and provider, impersonate a deployer account |

#### A weak answer and a strong one

> A service account is used by applications. You create a key and put it in the app so it can access Google Cloud.

> A service account is an identity for a workload. I create one per workload with narrow roles and attach it, so ADC gets short lived tokens from the metadata server. Engineers impersonate it with Token Creator, and CI uses workload identity federation. After a key leak at my last company we moved 23 keys to zero and enforced the key creation constraint at the organization.

The strong answer avoids keys, names the real mechanism and ends with a measurable result.

---

## 11. Try This Today

Everything here works in Cloud Shell on a free project, and a small Compute Engine VM fits in the free tier in eligible US regions.

- **Create:** `gcloud iam service-accounts create lab-runner` and grant it `roles/storage.objectViewer` on one test bucket.
- **Impersonate:** grant your own account Token Creator on `lab-runner`, then run `gcloud storage ls` with `--impersonate-service-account`.
- **Attach:** create an e2-micro VM with `--service-account` set to `lab-runner`, SSH in and run the metadata `curl` command.
- **Clean up:** delete the VM, the bucket and the service account.

---

## 12. Key Takeaways

- A service account is an identity for code, and it is both a member and a resource with its own policy.
- ADC finds credentials automatically; on Google Cloud the metadata server gives short lived tokens.
- Create one service account per workload with narrow roles, and avoid the default account.
- Keys are long lived files; replace them with attachment, impersonation and workload identity federation.
- serviceAccountUser and serviceAccountTokenCreator are powerful and should be granted on specific accounts only.
- Next up is **IAM Roles (Basic, Predefined, Custom)**, which explains how to pick the narrow roles all these members should receive.
