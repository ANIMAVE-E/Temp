# Secret Manager

*Google Cloud › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-secret-manager

Pari ran the platform team at an online test prep company in Hyderabad. Fourteen Cloud Run services shared one PostgreSQL password, and that password lived in a `.env` file that every service copied into its Docker image. One Thursday GitHub secret scanning flagged the file in a repository an intern had made public for a hackathon. The password had been on the internet for six days.

Changing a database password should take a minute. That night it took Pari three hours. Every service had to be rebuilt and redeployed by hand, two were missed, and from 11:10 PM to 11:55 PM about 9,000 students preparing for a mock exam could not log in. The founder asked a fair question the next morning: why is a password inside a container image at all? This lesson is Pari's answer, and it is called Secret Manager.

![Map of this topic. A black header node, Secret Manager, points to six parts. What it stores, passwords, API keys and certificates. Secrets in Cloud Run, as environment variables and mounted files. Secrets and versions, latest, disable and destroy. Rotation, Pari's password change. gcloud and IAM, create, add and access. And interview questions, what they really ask.](../images/gcp-secret-manager/1796026892308-132181764.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Secret Manager Is

> 💡 **In one line**
> 
> Secret Manager is a managed Google Cloud service that stores sensitive values such as passwords, API keys and TLS certificates as versioned secrets, encrypts them at rest, controls who can read them with IAM and logs every access.

A **secret** is any small value that would hurt you if it leaked: a database password, a Razorpay or Stripe API key, an OAuth client secret, an SSH private key, a TLS private key. Secret Manager keeps these outside your code and your images. Your app reads the value at runtime, using its own service account identity, so the value never sits in Git, in a Dockerfile or in a build log.

Do not confuse it with Cloud KMS from the previous topic. Cloud KMS holds *keys* that you use but can never read. Secret Manager holds *values* that your app does read, such as a password it must send to PostgreSQL. Secret Manager can even use a Cloud KMS key (CMEK) to encrypt the secrets it stores.

---

## 2. Secrets, Versions and Replication

![Structure of a secret from top to bottom. The black project node quizly-prod contains a secret called db-password, replicated to Mumbai and Delhi. The secret has three versions. Version 1, in grey, is destroyed and its value is gone. Version 2 is disabled and can be re-enabled. Version 3, highlighted yellow, is enabled and is the latest.](../images/gcp-secret-manager/1796026893142-635791085.png)

*The secret is the name and the policy. The values live in numbered versions.*

- **Secret:** the named container, such as `db-password`. It holds metadata, labels, the replication policy and the IAM policy. It has no value of its own.
- **Version:** an immutable value, numbered 1, 2, 3 and so on. To change a password you add a new version; you never edit an old one.
- **latest:** an alias that always points to the newest enabled version.
- **States:** a version is *enabled*, *disabled* (cannot be read, can be re-enabled) or *destroyed* (value deleted for good).
- **Replication:** `automatic` lets Google choose where to store copies; `user-managed` pins them to locations you list, such as `asia-south1` and `asia-south2`, which helps with data residency rules.

A single version can hold up to 64 KiB of data, which is plenty for passwords, JSON service configs and certificate chains.

---

## 3. Creating and Reading Secrets with gcloud

Enable the API and create a secret with its first version. Reading the value from standard input with `--data-file=-` keeps it out of your shell history, and `printf '%s'` avoids a trailing newline that would break the password.

```bash
gcloud services enable secretmanager.googleapis.com

printf '%s' "$DB_PASS" | gcloud secrets create db-password \
  --replication-policy=user-managed \
  --locations=asia-south1,asia-south2 \
  --labels=team=platform,env=prod \
  --data-file=-
```

*Creates the secret pinned to Mumbai and Delhi, with version 1 holding the current password.*

```plaintext
Created version [1] of the secret [db-password].
```

To change the value later, add a version. Then list versions and read the latest one.

```bash
printf '%s' "$NEW_DB_PASS" | gcloud secrets versions add db-password --data-file=-

gcloud secrets versions list db-password

gcloud secrets versions access latest --secret=db-password
```

```plaintext
Created version [2] of the secret [db-password].
NAME  STATE    CREATED              DESTROYED
2     enabled  2026-11-28T17:41:07  -
1     enabled  2026-11-02T08:15:44  -
q8Vt3nLw9ZpK2rXe
```

*Output from Cloud Shell; your timestamps and value will differ. Never paste real access output into tickets or chat.*

When you are sure nothing uses version 1 any more, disable it, and destroy it later.

```bash
gcloud secrets versions disable 1 --secret=db-password
gcloud secrets versions destroy 1 --secret=db-password --quiet
```

---

## 4. IAM: Who Can Read What

Every secret has its own IAM policy. Grant access per secret, not per project, so a service can read only the values it needs.

| Role | What it allows | Give it to |
|---|---|---|
| roles/secretmanager.secretAccessor | Read secret values | The runtime service account of one app |
| roles/secretmanager.secretVersionAdder | Add new versions only | A rotation job or CI pipeline |
| roles/secretmanager.secretVersionManager | Add, enable, disable and destroy versions | Platform engineers on call |
| roles/secretmanager.viewer | See metadata, never values | Auditors and dashboards |
| roles/secretmanager.admin | Everything, including IAM on secrets | A very small security group |

```bash
gcloud secrets add-iam-policy-binding db-password \
  --member=serviceAccount:exam-api@quizly-prod.iam.gserviceaccount.com \
  --role=roles/secretmanager.secretAccessor
```

*Only the exam-api service account can read this password.*

> **Note**
> 
> Project Owners and Editors can read every secret in the project through their broad permissions. In production, keep humans off those roles and give them viewer roles plus specific access where needed. Turn on Data Access audit logs for secretmanager.googleapis.com if you need a record of every read.

---

## 5. Using Secrets in Cloud Run

Cloud Run can fetch secrets for you, so your container never needs the Secret Manager client library. You choose between an environment variable and a mounted file.

```bash
gcloud run deploy exam-api \
  --image=asia-south1-docker.pkg.dev/quizly-prod/apps/exam-api:1.8.0 \
  --region=asia-south1 \
  --service-account=exam-api@quizly-prod.iam.gserviceaccount.com \
  --set-secrets=DB_PASSWORD=db-password:latest,/etc/secrets/razorpay_key=razorpay-key:latest
```

*DB_PASSWORD becomes an environment variable. The Razorpay key appears as a file the app reads.*

![How a Cloud Run service gets a secret, in two rows. Top row from left to right: deploy with the set secrets flag. The instance starts as the exam-api service account. Secret Manager, highlighted yellow, checks that the account has the secretAccessor role. Bottom row: the value is injected as the DB_PASSWORD environment variable, and finally, in black, the app connects to Cloud SQL.](../images/gcp-secret-manager/1796026893945-660483975.png)

*The image has no password in it. The value arrives when the instance starts, and only if IAM allows it.*

|  | Environment variable | Mounted file |
|---|---|---|
| When the value is read | Once, when an instance starts | When the app reads the file |
| Picks up a new version | Only on new instances or a new revision | Yes, when pinned to latest |
| Best for | Simple apps that read config at startup | Values that rotate while the service runs |
| Recommended version | A pinned number, such as :3 | latest, if the app rereads the file |

---

## 6. Reading Secrets from Code and Pipelines

#### From Python

For apps on Compute Engine or GKE, or code that must read a secret on demand, use the client library. Authentication comes from the attached service account, so there is no key file.

```python
from google.cloud import secretmanager

client = secretmanager.SecretManagerServiceClient()


def get_secret(project_id: str, secret_id: str, version: str = "latest") -> str:
    name = f"projects/{project_id}/secrets/{secret_id}/versions/{version}"
    response = client.access_secret_version(request={"name": name})
    return response.payload.data.decode("utf-8")


db_password = get_secret("quizly-prod", "db-password")

```

*Cache the value in memory for a few minutes instead of calling the API on every request.*

#### From Cloud Build

Cloud Build can pass secrets into a step as environment variables. The double `$$` tells Cloud Build to leave the variable for bash instead of substituting it.

```yaml
steps:
  - name: gcr.io/cloud-builders/docker
    entrypoint: bash
    args:
      - -c
      - echo "$$DOCKERHUB_TOKEN" | docker login --username=quizlyci --password-stdin
    secretEnv:
      - DOCKERHUB_TOKEN
availableSecrets:
  secretManager:
    - versionName: projects/$PROJECT_ID/secrets/dockerhub-token/versions/latest
      env: DOCKERHUB_TOKEN

```

*The token never appears in the build config or in the build log.*

On GKE, the Secret Manager add-on mounts secrets into pods as files through the Secrets Store CSI driver, and many teams use the open source External Secrets Operator to sync them into Kubernetes Secrets.

---

## 7. Rotation Without Downtime

Secret Manager does not change your database password by itself. It can remind you. When you set a rotation period and a Pub/Sub topic, it publishes a message on schedule, and your own job does the actual change.

```bash
gcloud secrets update db-password \
  --next-rotation-time=2026-12-30T03:00:00Z \
  --rotation-period=30d \
  --add-topics=projects/quizly-prod/topics/secret-rotation
```

*The Secret Manager service agent needs permission to publish to the topic.*

A safe rotation for a database password follows the same order every time:

1. **Create the new password** in Cloud SQL alongside the old one, for example on a second database user, so both work for a while.
2. **Add it as a new version** with `gcloud secrets versions add`.
3. **Roll the services** so new instances read the new version; file mounts pinned to latest pick it up on the next read.
4. **Watch errors and logs** for 15 to 30 minutes.
5. **Remove the old credential** from the database, then disable the old secret version.
6. **Destroy the old version** a few days later, once nothing has complained.

---

## 8. Pari's Fix, Replayed

Pari spent one sprint moving all fourteen services. Each got its own service account with `secretAccessor` on only the secrets it used. The `.env` files were deleted, the Dockerfiles stopped copying them, and the leaked password was rotated.

Six weeks later the payment team needed to rotate the Razorpay key. Pari added version 4 of `razorpay-key`, the services that mounted it as a file picked it up within minutes, the old version was disabled the next morning, and nobody outside the team noticed. Total time: under ten minutes, with zero failed logins.

> 💡 **What changed**
> 
> The password was not made stronger. What changed was where it lived and who could read it. Moving it out of images and into a versioned, IAM controlled secret turned a three hour rebuild into a one line command.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Secret Manager stores and serves values; your own job rotates the real credential.
- Reality: base64 in a Kubernetes Secret is encoding, not encryption.
- Reality: Owners and Editors can read secrets, so keep humans off those roles in production.
- Reality: a few secrets cost cents a month, and there is a small free tier.

**❌ Cons**

- Myth: setting a rotation period changes the password automatically.
- Myth: a Kubernetes Secret is already safely encrypted.
- Myth: only the secretAccessor role can ever read a value.
- Myth: Secret Manager is only worth it for large companies.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using echo to add a version | A trailing newline becomes part of the password | Use printf '%s' with --data-file=- |
| Granting secretAccessor on the project | Every app can read every secret | Grant it on each secret |
| Destroying the old version right after rotation | Instances still using it fail to start | Disable first, destroy days later |
| Env var pinned to latest, expecting live updates | Running instances keep the old value | Deploy a new revision or mount as a file |
| Printing secrets in logs while debugging | The value ends up in Cloud Logging | Log only the secret name and version |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Secret Manager vs Cloud KMS? | KMS keys are used but never read; Secret Manager values are read by apps |
| How does a Cloud Run service get a secret? | --set-secrets, runtime service account, secretAccessor on the secret |
| How do you rotate a database password safely? | New credential, new version, roll services, watch, then disable old |
| Env var or mounted file? | Env var read at start; file mount pinned to latest picks up new versions |
| How do you keep secrets out of CI logs? | availableSecrets and secretEnv in Cloud Build, never echo values |

#### A weak answer and a strong one

> We store passwords in Secret Manager so they are not in the code.

> Each service runs as its own service account with secretAccessor on only the secrets it needs. Cloud Run injects the database password at startup with --set-secrets, and keys that rotate are mounted as files on latest. When we rotated a leaked password last quarter we added a new version, rolled the services, then disabled the old version the next day, with no downtime.

The strong answer covers identity, per secret access, how the value reaches the app and a real rotation, which are exactly the follow ups an interviewer would ask.

---

## 11. Try This Today

This fits inside the free tier if you keep it to a few versions. Use Cloud Shell in a sandbox project.

- **Create:** a secret called `demo-token` with `printf '%s' 'hello' | gcloud secrets create demo-token --data-file=-`.
- **Version it:** add a second version, list versions, and access both `1` and `latest`.
- **Wire it up:** deploy the public sample `us-docker.pkg.dev/cloudrun/container/hello` on Cloud Run with `--set-secrets=TOKEN=demo-token:latest` and grant its service account `secretAccessor`.
- **Break it:** remove the IAM binding, deploy a new revision and read the error in the revision logs.
- **Clean up:** run `gcloud secrets delete demo-token` and delete the Cloud Run service.

---

## 12. Key Takeaways

- Secret Manager stores sensitive values as immutable, numbered versions with a latest alias.
- Apps read secrets at runtime with their service account, so values never sit in Git or images.
- Grant secretAccessor per secret, and keep humans off broad Owner and Editor roles.
- Cloud Run can inject secrets as environment variables or mounted files; files can follow latest.
- Rotation notifications come through Pub/Sub, but your own job changes the real credential.
- Next up is **Certificate Manager**, which issues, renews and serves TLS certificates for your Google Cloud load balancers.
