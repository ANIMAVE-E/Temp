# AWS Secrets Manager (Concept)

*Security (DevSecOps) › Secrets Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-aws-secrets-manager-concept

Dev was the DevOps engineer at a B2B invoicing startup in Ahmedabad. The product ran on 14 EC2 servers and 6 Lambda functions, all talking to one PostgreSQL database on Amazon RDS. The database password lived in a `.env` file copied onto every server, in the Lambda environment variables, and in a GitHub Actions secret. Nobody had changed it in two and a half years. At least four people who had left the company still knew it.

Then a large retail client, worth about ₹40 lakh a year, sent a security questionnaire. Two questions stopped Dev cold. "Are production database credentials rotated at least every 30 days?" and "Can you show a log of every system that read those credentials?" The honest answers were no and no. Rotating the password by hand meant editing 14 servers and 6 functions in the right order, and the last practice run had caused 22 minutes of failed logins. The client wanted answers in three weeks.

Dev did not need a bigger runbook. Dev needed a place where the password lived once, could change itself on a schedule, and kept a record of every read. On AWS, that place is Secrets Manager.

![Map of this topic. A black header box reads AWS Secrets Manager and points to six parts. What it stores, passwords, keys and tokens. How access works, IAM, KMS and CloudTrail. CLI and app code, create, read and cache. Rotation, new password with no downtime. Secrets at work, Dev's audit deadline. And interview questions, what they really ask.](../images/security-devsecops-aws-secrets-manager-concept/1796024247438-900101555.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS Secrets Manager Actually Is

> 💡 **In one line**
> 
> AWS Secrets Manager is a managed AWS service that stores secrets such as database passwords and API keys encrypted with AWS KMS, hands them only to identities that IAM allows, logs every access in CloudTrail and can rotate them automatically on a schedule.

A **secret** in Secrets Manager is a named object, such as `prod/invoicing/db`, holding a value of up to 64 KB. Most teams store a small JSON document in it: username, password, host, port and database name. Each change creates a new **version**, tagged with **staging labels** like `AWSCURRENT` and `AWSPREVIOUS`.

The big shift is this: your code stops *containing* the secret and starts *asking* for it. The app proves who it is with its IAM role, and Secrets Manager decides whether to answer. Change the secret in one place and every app that asks next gets the new value.

> A secret that is copied to fourteen places is not one secret. It is fourteen chances to leak it.

---

## 2. Why Secrets in Code and Config Hurt

Before Secrets Manager, Dev's password was hiding in the usual places. Each one fails in its own way.

| Where the secret lives | What goes wrong | How Secrets Manager changes it |
|---|---|---|
| Hardcoded in source code | Anyone with repo access sees it, and it stays in Git history forever | Code holds only the secret name, never the value |
| `.env` file on each server | Copies drift, rotation means editing every server | One copy, fetched at runtime |
| Lambda or ECS environment variables | Visible in the console to anyone with read access to the function | Reference by ARN, value injected or fetched at runtime |
| CI/CD variables | Shared by many pipelines, rarely rotated | Pipeline role reads only the secrets it needs |

Bots scan public GitHub pushes for credential patterns within minutes, and even private repos leak when a laptop is lost or a contractor keeps a clone.

---

## 3. How It Works: Storage, Encryption and Access

Every read follows the same path, which tells you where to look when an app gets `AccessDeniedException`.

![Flow of one secret read in two rows. Top row: the app on ECS or EC2 runs with an IAM role. It makes a signed GetSecretValue API call. IAM checks whether this role is allowed, highlighted in yellow. Bottom row: KMS decrypts the stored secret, highlighted in yellow. The secret is returned over TLS to the app, shown as the black final outcome. KMS also leads to CloudTrail, in grey, which logs who read it.](../images/security-devsecops-aws-secrets-manager-concept/1796024248751-149070525.png)

*Every read passes an IAM check and a KMS decrypt, and leaves a CloudTrail record.*

- **Encryption at rest:** each secret is encrypted with an AWS KMS key. By default that is the AWS managed key `aws/secretsmanager`. You can pick your own customer managed key, which you must do if another AWS account needs to read the secret.
- **Access control:** IAM identity policies on roles and users, plus optional resource policies attached to the secret itself. If you use a customer managed key, the caller also needs `kms:Decrypt` on that key.
- **Encryption in transit:** all API calls use TLS. A VPC interface endpoint keeps calls from private subnets inside the AWS network.
- **Audit:** CloudTrail records `GetSecretValue`, `PutSecretValue`, `RotateSecret` and other calls with the caller identity, time and source IP. This is the log the client's questionnaire asked for.
- **Cost:** Secrets Manager charges per secret per month plus a small charge per 10,000 API calls. Check the current pricing page for your region, and cache reads so the call charge stays tiny.

---

## 4. Creating and Reading a Secret with the CLI

These commands use AWS CLI v2. The account ID, ARNs and IDs below are examples; yours will differ. First, let Secrets Manager generate a strong password so it never appears in your shell history as typed text.

```bash
PASS=$(aws secretsmanager get-random-password \
  --password-length 32 \
  --exclude-punctuation \
  --query RandomPassword --output text)

aws secretsmanager create-secret \
  --name prod/invoicing/db \
  --description "RDS credentials for the invoicing API" \
  --secret-string "{\"username\":\"invoicing_app\",\"password\":\"$PASS\",\"host\":\"invoicing.c9xk2m.ap-south-1.rds.amazonaws.com\",\"port\":5432,\"dbname\":\"invoicing\"}" \
  --tags Key=team,Value=platform Key=env,Value=prod

unset PASS
```

*`get-random-password` creates the password inside AWS. `create-secret` stores a JSON value. The slash in the name is just a naming convention that makes IAM wildcards easy.*

The CLI prints the new secret's ARN. Notice the six random characters AWS adds at the end of the name.

```plaintext
{
    "ARN": "arn:aws:secretsmanager:ap-south-1:123456789012:secret:prod/invoicing/db-Xk3P9q",
    "Name": "prod/invoicing/db",
    "VersionId": "4f1c2a9e-8b7d-4c3e-9f0a-1d2e3f4a5b6c"
}
```

#### Reading it back

```bash
aws secretsmanager get-secret-value \
  --secret-id prod/invoicing/db \
  --query '{Name:Name,Stages:VersionStages,Created:CreatedDate}'
```

*This reads the current version but prints only metadata, which is a safe habit on a shared screen.*

```plaintext
{
    "Name": "prod/invoicing/db",
    "Stages": [
        "AWSCURRENT"
    ],
    "Created": "2026-11-30T10:42:18.512000+05:30"
}
```

Dropping the `--query` flag returns the full response, including `SecretString`. Other everyday commands:

- **`aws secretsmanager describe-secret --secret-id NAME`:** shows rotation settings, KMS key, tags and which version holds which label, without returning the value.
- **`aws secretsmanager delete-secret --recovery-window-in-days 7`:** schedules deletion. The window can be 7 to 30 days, 30 by default, and `restore-secret` undoes it inside that window.

---

## 5. Giving Apps Access: IAM and Integrations

The app's role needs permission to read exactly one secret, nothing more. Because of the random suffix in the ARN, use a `-*` wildcard after the name.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadInvoicingDbSecret",
      "Effect": "Allow",
      "Action": "secretsmanager:GetSecretValue",
      "Resource": "arn:aws:secretsmanager:ap-south-1:123456789012:secret:prod/invoicing/db-*"
    }
  ]
}
```

*A least privilege identity policy for the invoicing API role. Add kms:Decrypt on the key only if the secret uses a customer managed key.*

#### Amazon ECS: inject at task start

ECS can read the secret for you and expose one JSON key as an environment variable. The **task execution role** needs the permission above.

```json
{
  "containerDefinitions": [
    {
      "name": "invoicing-api",
      "image": "123456789012.dkr.ecr.ap-south-1.amazonaws.com/invoicing-api:3.8.1",
      "secrets": [
        {
          "name": "DB_PASSWORD",
          "valueFrom": "arn:aws:secretsmanager:ap-south-1:123456789012:secret:prod/invoicing/db-Xk3P9q:password::"
        }
      ]
    }
  ]
}
```

*The valueFrom format is the secret ARN, then the JSON key, then optional version stage and version ID.*

> **Note**
> 
> ECS reads the value only when a task starts. After a rotation, running tasks keep the old password until they are replaced, so trigger a new deployment or let the app fetch the secret itself.

#### Application code: fetch and cache

```python
import json

import boto3
from aws_secretsmanager_caching import SecretCache, SecretCacheConfig

client = boto3.client("secretsmanager", region_name="ap-south-1")
cache = SecretCache(config=SecretCacheConfig(secret_refresh_interval=300), client=client)


def db_settings():
    return json.loads(cache.get_secret_string("prod/invoicing/db"))


if __name__ == "__main__":
    settings = db_settings()
    print(settings["host"], settings["port"], settings["dbname"])
```

*The aws-secretsmanager-caching library keeps the value in memory and refreshes it every 300 seconds, so 14 servers do not call the API on every request.*

- **AWS Lambda:** the AWS Parameters and Secrets Lambda Extension caches secrets inside the function and serves them on `localhost:2773`.
- **Amazon EKS:** the Secrets Store CSI Driver with the AWS provider mounts secrets as files in pods, or External Secrets Operator syncs them into Kubernetes Secrets. Pods get permission through EKS Pod Identity or IRSA.
- **Amazon RDS:** with `--manage-master-user-password`, RDS creates and rotates the master password in Secrets Manager for you.

---

## 6. Rotation Without Downtime

Rotation is the feature that made Dev's audit possible. You turn it on with a schedule, and Secrets Manager runs a rotation Lambda function in four steps.

![Rotation steps in two rows. Top row: createSecret makes a new password and stores it as AWSPENDING. setSecret changes it in the database. testSecret logs in with the new one, highlighted in yellow. Bottom row: finishSecret moves the AWSCURRENT label, highlighted in yellow. Then apps get the new value and the old one becomes AWSPREVIOUS, shown as the black final outcome.](../images/security-devsecops-aws-secrets-manager-concept/1796024249574-726751861.png)

*The new version only becomes AWSCURRENT after a real login with it succeeds.*

```bash
aws secretsmanager rotate-secret \
  --secret-id prod/invoicing/db \
  --rotation-lambda-arn arn:aws:lambda:ap-south-1:123456789012:function:rds-pg-rotation \
  --rotation-rules '{"ScheduleExpression": "rate(30 days)"}'

aws secretsmanager describe-secret \
  --secret-id prod/invoicing/db \
  --query '{Enabled:RotationEnabled,Rules:RotationRules,Next:NextRotationDate}'
```

*rotate-secret sets the schedule and starts a rotation right away. AWS publishes ready made rotation functions for RDS engines, so you rarely write your own.*

```plaintext
{
    "Enabled": true,
    "Rules": {
        "ScheduleExpression": "rate(30 days)"
    },
    "Next": "2026-12-30T05:29:59+05:30"
}
```

There are two rotation strategies for databases:

- **Single user:** the function changes the password of one database user. There is a short moment where an app holding the old password in cache can fail to open a new connection, so apps must retry once after refreshing the secret.
- **Alternating users:** the function keeps two users, such as `invoicing_app` and `invoicing_app_clone`, and switches between them. The old credentials keep working until the next rotation, which removes that gap. It needs a separate admin secret that can change passwords.

> 💡 **Why rotation feels scary but is not**
> 
> Old versions are not destroyed. AWSPREVIOUS still points to the last password, so if testSecret fails, the rotation stops and AWSCURRENT never moves. The worst case is a rotation that did not happen, not an outage.

---

## 7. Secrets Manager vs Parameter Store vs Vault

Secrets Manager is not the only option. Interviewers love asking when you would pick each one.

|  | AWS Secrets Manager | SSM Parameter Store SecureString | HashiCorp Vault |
|---|---|---|---|
| Built in rotation | Yes, scheduled with Lambda or managed by RDS | No, you build it yourself | Yes, and dynamic short lived secrets |
| Max value size | 64 KB | 4 KB standard, 8 KB advanced | Depends on storage backend |
| Cost | Per secret per month plus API calls | Standard parameters have no storage charge | You run it, or pay for HCP Vault |
| Cross region replicas | Yes, built in | No | Yes, with replication features |
| Multi cloud | AWS only | AWS only | Works across clouds and on premises |
| Best fit | Database passwords and API keys that must rotate | Config values and rarely changed secrets | Many clouds, many teams, dynamic credentials |

Many teams use both AWS services: Parameter Store for plain config like feature flags and URLs, Secrets Manager for anything that must rotate.

---

## 8. Dev's Rollout, Done Properly

With two weeks left on the client deadline, Dev moved the invoicing platform over in six steps.

1. **Create the secret:** `prod/invoicing/db` with a generated 32 character password, tagged with team and env.
2. **Lock down access:** one IAM policy per role, allowing only `GetSecretValue` on that secret's ARN with the `-*` suffix.
3. **Change the apps:** the API servers use the caching library with a 5 minute refresh and retry once on a login failure. The Lambda functions use the Parameters and Secrets extension.
4. **Remove old copies:** delete the `.env` password from 14 servers, from Lambda environment variables and from GitHub Actions.
5. **Turn on rotation:** the AWS provided PostgreSQL alternating users function on `rate(30 days)`, then a manual `rotate-secret` during office hours to watch it work.
6. **Prove the audit:** a CloudTrail Lake query for `GetSecretValue` on the secret, grouped by role, exported for the client.

The first rotation took about 40 seconds and caused zero failed logins. The four former employees' knowledge became worthless the same afternoon. Dev answered both questionnaire items with yes, attached the CloudTrail report, and the retail client signed. The monthly bill for the secrets was less than the cost of one team lunch.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: encryption with KMS happens by default; you choose the key, not whether to encrypt.
- Reality: with caching, API calls stay small and cost very little.
- Reality: rotation only finishes after testSecret succeeds, so failures leave the old secret in place.
- Reality: Secrets Manager stores the value; IAM still decides who reads it, so loose policies still leak.

**❌ Cons**

- Myth: you have to set up encryption for each secret yourself.
- Myth: calling Secrets Manager on every request is fine.
- Myth: turning on rotation will break production.
- Myth: once a secret is in Secrets Manager, it is safe no matter what.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting `secretsmanager:*` on `*` | Every app can read every secret in the account | Allow only GetSecretValue on specific ARNs |
| Using the exact ARN without `-*` | Policy breaks if the secret is recreated with a new suffix | Match `name-*` in the Resource |
| Fetching the secret on every request | Higher latency, more cost and possible throttling | Cache it in memory with a refresh interval |
| Enabling rotation without app retry logic | A few connections fail right after rotation | Refresh the secret and retry once on login failure |
| Leaving the old password in `.env` files | The leaked password keeps working somewhere | Delete every old copy after the move |
| Printing the secret in logs while debugging | Plain text password ends up in CloudWatch Logs | Log only the secret name and version ID |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why not keep secrets in environment variables? | Visible in consoles and process lists, copied everywhere, hard to rotate, no audit |
| How does an app read a secret securely? | IAM role, least privilege GetSecretValue, KMS decrypt, cache in memory |
| How does rotation work? | Lambda steps createSecret, setSecret, testSecret, finishSecret and the AWSCURRENT, AWSPENDING, AWSPREVIOUS labels |
| Secrets Manager or Parameter Store? | Rotation and replication versus cost; Parameter Store for plain config |
| How do you know who read a secret? | CloudTrail GetSecretValue events with the caller identity |

#### A weak answer and a strong one

> Secrets Manager is an AWS service where you keep your passwords so they are secure.

> Secrets Manager stores secrets encrypted with KMS and returns them only to IAM identities allowed to call GetSecretValue, and CloudTrail logs every read. Apps keep only the secret name and cache the value. For RDS I use alternating users rotation every 30 days, so the old password keeps working until the next cycle. In my last project I removed a password from 14 servers this way and passed a client audit.

---

## 11. Try This Today

You can do this in about 20 minutes. Charges are prorated, so one lab secret that lives for an hour costs almost nothing, and free tier credits on a new account cover it. Delete the secret afterwards.

- **Create:** run `aws secretsmanager create-secret --name lab/demo --secret-string '{"apiKey":"test123"}'` in `ap-south-1`.
- **Read:** run `get-secret-value` with and without `--query`, and look at the `VersionStages` field.
- **Change:** run `put-secret-value` with a new value, then `list-secret-version-ids --secret-id lab/demo` to see AWSCURRENT and AWSPREVIOUS.
- **Audit:** open CloudTrail Event history, filter by event name `GetSecretValue`, and find your own reads.
- **Clean up:** run `delete-secret --secret-id lab/demo --force-delete-without-recovery`, which is fine for a lab secret only.

---

## 12. Key Takeaways

- Secrets Manager stores secrets once, encrypted with KMS, and returns them only to IAM identities you allow.
- Apps keep the secret name, not the value, and cache what they fetch.
- CloudTrail logs every GetSecretValue call, which answers the question of who read what and when.
- Rotation runs createSecret, setSecret, testSecret and finishSecret, and moves the AWSCURRENT label only after a successful test.
- Use Parameter Store for plain config and Secrets Manager for credentials that must rotate.
- Next up is **Docker Image Security**, which shows how to build container images that do not carry secrets, extra tools or known holes into production.
