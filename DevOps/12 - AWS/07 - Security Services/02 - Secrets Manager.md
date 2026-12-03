# Secrets Manager

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-secrets-manager

Pari was the only DevOps engineer at a digital lending startup in Pune with about 40,000 active borrowers. Every quarter the compliance team sent the same email: rotate the production database password. The PostgreSQL password lived in 14 places, inside `.env` files on six EC2 servers and in the config of a few ECS services. Rotating it meant a Sunday night maintenance window, a spreadsheet of files to edit and a lot of prayer.

The last rotation went badly. Pari changed the password on the database at 11 PM, updated 13 of the 14 places and missed the loan disbursal worker. For three hours that worker failed to connect, about 900 approved loans sat unpaid, and the support team spent Monday apologising to angry borrowers. The CTO asked a simple question in the post mortem: why is a human copying a password into 14 files at midnight?

The answer Pari found was AWS Secrets Manager. By the end of this lesson you will see how Pari moved the password into one place, let AWS rotate it every 30 days and never touched a `.env` file for the database again.

![Map of this topic. A black header node named Secrets Manager points to six parts. What a secret is: JSON, versions and labels. Automatic rotation: four Lambda steps. CLI basics: create, read and delete. Pari's Sunday fixed: no more manual rotation. Reading from apps: ECS, Lambda and Python. Interview questions: what they really ask.](../images/aws-secrets-manager/1796023068472-299593142.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Secrets Manager Actually Is

> 💡 **In one line**
> 
> AWS Secrets Manager is a regional service that stores secrets such as database passwords and API keys, encrypts them with KMS, controls who can read them with IAM, and can change them automatically on a schedule.

A **secret** is a named item, for example `prod/lending/db`. Its value is usually a small JSON document with the username, password, host and port, though any text or binary up to 64 KB works. Every read is an API call, so the secret never has to sit in your code, your Git history or a file on a server.

Secrets Manager builds on the KMS topic you just finished. Each secret is encrypted with a KMS key, either the AWS managed key `aws/secretsmanager` or a customer managed key you create. On top of that it adds three things a plain encrypted file cannot give you: versions, rotation and an audit trail of every read in CloudTrail.

| Part | What it means |
|---|---|
| Secret name | A path like prod/lending/db; the ARN adds a hyphen and 6 random characters |
| Secret value | Text (often JSON) or binary, up to 64 KB |
| Version | Each change creates a new version with its own VersionId |
| Staging labels | AWSCURRENT, AWSPENDING and AWSPREVIOUS point at versions |
| KMS key | Encrypts the value; aws/secretsmanager by default |
| Resource policy | Optional; lets other accounts or roles read the secret |

Pricing is simple: about USD 0.40 per secret per month plus USD 0.05 per 10,000 API calls, with a 30 day free trial for a new secret. Pari's 12 production secrets cost less per month than one team lunch.

---

## 2. Creating and Reading Secrets with the CLI

These commands run from any machine with the AWS CLI v2 and credentials that allow Secrets Manager. First generate a strong password without typing one yourself.

```bash
aws secretsmanager get-random-password \
  --password-length 32 \
  --exclude-punctuation \
  --query RandomPassword --output text
```

*`--exclude-punctuation` avoids characters that break connection strings and shell scripts.*

```bash
aws secretsmanager create-secret \
  --name prod/lending/db \
  --description "Lending API PostgreSQL login" \
  --kms-key-id alias/lending-secrets \
  --secret-string file://db-secret.json \
  --region ap-south-1
```

*Reading the value from a file keeps the password out of your shell history.*

The file `db-secret.json` holds the JSON in the shape the AWS rotation templates expect:

```json
{
  "engine": "postgres",
  "host": "lending-db.c9xk2pqr7abc.ap-south-1.rds.amazonaws.com",
  "port": 5432,
  "dbname": "lending",
  "username": "lending_app",
  "password": "Q7mXc2LpV9tRz4KbN8wYh3JdF6sGa1Ue"
}
```

On success the CLI prints the ARN. Notice the six random characters after the name; your values will differ.

```plaintext
{
    "ARN": "arn:aws:secretsmanager:ap-south-1:123456789012:secret:prod/lending/db-a1B2c3",
    "Name": "prod/lending/db",
    "VersionId": "4f1c9a2e-7b3d-4e8a-9c61-2d5f0b8e7a13"
}
```

#### Reading it back

```bash
aws secretsmanager get-secret-value \
  --secret-id prod/lending/db \
  --query SecretString --output text | jq -r .host
```

```plaintext
lending-db.c9xk2pqr7abc.ap-south-1.rds.amazonaws.com
```

#### Deleting safely

```bash
aws secretsmanager delete-secret --secret-id prod/legacy/redis --recovery-window-in-days 7
aws secretsmanager restore-secret --secret-id prod/legacy/redis
```

*Deletion is scheduled, 7 to 30 days later (30 by default). Until then `restore-secret` brings it back.*

> **Note**
> 
> `--force-delete-without-recovery` deletes at once with no undo. Keep it for test secrets only. A deleted production secret means every app that reads it fails on its next fetch.

---

## 3. How a Read Request Works

When an app asks for a secret, two separate permission checks happen before any plain text leaves AWS.

![Flow of one secret read from top to bottom. The app on ECS asks for prod/lending/db. The Secrets Manager API receives a GetSecretValue call. An IAM check, highlighted yellow, asks whether the role is allowed on this secret. A KMS decrypt step, also yellow, asks whether the key policy allows this service and caller. Finally the plain secret is returned over TLS and the call is logged in CloudTrail, shown as a black node.](../images/aws-secrets-manager/1796023069925-393944624.png)

*Both IAM and KMS must say yes. Missing either one gives AccessDeniedException.*

Here is the IAM policy Pari attached to the lending API role. It allows reading only one secret and decrypting only through Secrets Manager.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadLendingDbSecret",
      "Effect": "Allow",
      "Action": "secretsmanager:GetSecretValue",
      "Resource": "arn:aws:secretsmanager:ap-south-1:123456789012:secret:prod/lending/db-??????"
    },
    {
      "Sid": "DecryptViaSecretsManager",
      "Effect": "Allow",
      "Action": "kms:Decrypt",
      "Resource": "arn:aws:kms:ap-south-1:123456789012:key/1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d",
      "Condition": {
        "StringEquals": {
          "kms:ViaService": "secretsmanager.ap-south-1.amazonaws.com"
        }
      }
    }
  ]
}
```

*The `??????` matches exactly the six random characters, so `prod/lending/db-admin` is not accidentally included.*

With the default `aws/secretsmanager` key you only need the first statement. A customer managed key needs `kms:Decrypt` too, which is the most common reason a new role gets AccessDenied.

---

## 4. Reading Secrets from Your Applications

#### ECS: inject at task start

ECS can pull a secret, or a single JSON key from it, into an environment variable when the task starts. The **task execution role** needs `GetSecretValue`, not the task role.

```json
{
  "name": "lending-api",
  "image": "123456789012.dkr.ecr.ap-south-1.amazonaws.com/lending-api:2.14.0",
  "secrets": [
    {
      "name": "DB_PASSWORD",
      "valueFrom": "arn:aws:secretsmanager:ap-south-1:123456789012:secret:prod/lending/db-a1B2c3:password::"
    },
    {
      "name": "DB_USER",
      "valueFrom": "arn:aws:secretsmanager:ap-south-1:123456789012:secret:prod/lending/db-a1B2c3:username::"
    }
  ]
}
```

*A container definition fragment. The suffix :password:: picks one JSON key from the secret.*

The value is read once, when the task starts. A rotation later does not change a running container, so tasks only see the new password after they restart. Keep that in mind for section 6.

#### Python: fetch at runtime

```python
import json

import boto3
from botocore.exceptions import ClientError

client = boto3.client("secretsmanager", region_name="ap-south-1")


def get_db_config(secret_id: str) -> dict:
    try:
        resp = client.get_secret_value(SecretId=secret_id)
    except ClientError as err:
        code = err.response["Error"]["Code"]
        raise RuntimeError(f"could not read {secret_id}: {code}") from err
    return json.loads(resp["SecretString"])


cfg = get_db_config("prod/lending/db")
print(cfg["host"], cfg["username"])
```

*Fetching in code means a restart is not needed after rotation, as long as you refresh the value.*

Calling the API on every request is slow and adds cost. AWS publishes caching clients such as `aws-secretsmanager-caching` for Python and Java, and Lambda functions can use the **AWS Parameters and Secrets Lambda Extension**, which caches values on a local HTTP endpoint on port 2773. For Kubernetes on EKS, the Secrets Store CSI Driver with the AWS provider or the External Secrets Operator sync secrets into pods.

---

## 5. Automatic Rotation: The Four Steps

Rotation is done by a Lambda function. For RDS, Aurora, Redshift and DocumentDB, AWS provides ready templates, and the console can create the function for you. Every rotation function runs the same four steps in order.

![Rotation flow in two rows. Top row from left to right: the schedule fires with rate 30 days, then createSecret stores a new password as the AWSPENDING version, then setSecret, highlighted yellow, changes the password in the database. Bottom row: testSecret, also yellow, logs in with the new password, then finishSecret, shown black, moves the AWSCURRENT label to the new version.](../images/aws-secrets-manager/1796023070979-922989578.png)

*If any step fails, AWSCURRENT stays on the old version and apps keep working.*

- **createSecret:** generates a new password and saves it as a new version labelled AWSPENDING.
- **setSecret:** logs in to the database and changes the user's password to the pending one.
- **testSecret:** opens a fresh connection with the pending credentials to prove they work.
- **finishSecret:** moves AWSCURRENT to the new version; the old one becomes AWSPREVIOUS.

```bash
aws secretsmanager rotate-secret \
  --secret-id prod/lending/db \
  --rotation-lambda-arn arn:aws:lambda:ap-south-1:123456789012:function:lending-db-rotation \
  --rotation-rules '{"ScheduleExpression":"rate(30 days)","Duration":"2h"}'
```

*Turning rotation on also rotates once immediately. Add `--no-rotate-immediately` to wait for the schedule.*

```bash
aws secretsmanager describe-secret --secret-id prod/lending/db \
  --query '{Rotation:RotationEnabled,Next:NextRotationDate,Versions:VersionIdsToStages}'
```

After the first rotation the output looks like this; dates and IDs will differ:

```plaintext
{
    "Rotation": true,
    "Next": "2026-12-30T05:29:59+05:30",
    "Versions": {
        "4f1c9a2e-7b3d-4e8a-9c61-2d5f0b8e7a13": [
            "AWSPREVIOUS"
        ],
        "b82d61f0-3c4e-4a9b-8f27-61e0c5d9a344": [
            "AWSCURRENT"
        ]
    }
}
```

#### Single user or alternating users

| Strategy | How it works | Good for |
|---|---|---|
| Single user | Changes the password of the same database user | Apps that fetch fresh credentials and retry on login failure |
| Alternating users | Keeps two users and flips between them; the previous one stays valid until the next rotation | Apps that hold credentials for a long time, like ECS tasks with injected env vars |

Alternating users needs a second, admin level secret that the rotation function uses to change the other user's password. It costs one more secret and gives you a full rotation period of overlap.

---

## 6. Pari's Rotation, Done Properly

Here is how Pari replaced the Sunday night spreadsheet. The work took two afternoons, and the next quarterly rotation needed no human at all.

1. **Create a customer managed KMS key** `alias/lending-secrets` so access to production secrets is a separate permission.
2. **Store two secrets:** `prod/lending/db` for the app user and `prod/lending/db-admin` for the rotation function.
3. **Remove the password from all 14 places** and point ECS services at the secret ARN; the EC2 workers call the Python helper at start up.
4. **Enable alternating users rotation** every 30 days, so tasks started before a rotation keep a valid login for a full cycle.
5. **Give the rotation Lambda network access** to the database and a VPC interface endpoint for Secrets Manager, since it runs in private subnets with no NAT.
6. **Alarm on failure:** an EventBridge rule on the RotationFailed event that Secrets Manager records in CloudTrail sends a Slack message to the on call channel.

> 💡 **What changed**
> 
> The password still changes every month, more often than compliance asked. But no person ever sees it, copies it or misses a file. The disbursal worker reads the same secret as everything else, so there is no fourteenth place left to forget.

Pari also checked CloudTrail, which records every `GetSecretValue` call as a management event. In the first week it showed one surprise: an old reporting script on a forgotten EC2 instance was still reading the secret. That instance was shut down the same day.

---

## 7. Secrets Manager Compared with Other Options

|  | Secrets Manager | Parameter Store SecureString | Password in .env file |
|---|---|---|---|
| Cost | About USD 0.40 per secret per month plus API calls | Standard tier free; advanced tier charged | Free |
| Built in rotation | Yes, Lambda based with AWS templates | No, you build it yourself | No |
| Max size | 64 KB | 4 KB standard, 8 KB advanced | Any |
| Cross region replicas | Yes, replicate-secret-to-regions | No | Copy by hand |
| Audit of reads | CloudTrail | CloudTrail | None |
| Best for | Database and third party credentials that must rotate | Config values and simple secrets | Local development only |

---

## 8. Common Myths

**✅ Pros**

- Reality: a secret is only as safe as the IAM and KMS policies that guard it.
- Reality: injected env vars do not change until the task restarts, so plan for rotation.
- Reality: cost is small for real credentials; use Parameter Store for plain config.
- Reality: rotation needs network access from Lambda to both the database and the API.

**❌ Cons**

- Myth: once a password is in Secrets Manager, nobody can misuse it.
- Myth: rotation instantly updates every running container.
- Myth: every config value should go into Secrets Manager.
- Myth: rotation works out of the box for any database in a private subnet.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting secretsmanager:* on * | Any compromised role can read every secret | Allow GetSecretValue on specific ARNs only |
| Forgetting kms:Decrypt with a customer key | AccessDeniedException even though IAM looks right | Grant Decrypt with a kms:ViaService condition |
| Using secret-name-* in policies | Matches other secrets that share the prefix | Use six question marks for the random suffix |
| Rotation Lambda without a route to the API | Rotation times out and the secret stays AWSPENDING | Add a VPC endpoint or NAT for Secrets Manager |
| Calling GetSecretValue on every request | Higher latency, cost and throttling | Use a caching client or the Lambda extension |
| Single user rotation with long lived env vars | Running tasks fail to log in after rotation | Use alternating users or refresh and retry |

---

## 10. Interview Questions on This Topic

Secrets handling comes up in almost every AWS DevOps interview, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| Secrets Manager or Parameter Store? | Rotation, size, replication and cost; SecureString for config, Secrets Manager for rotating credentials |
| How does rotation work? | Lambda with createSecret, setSecret, testSecret, finishSecret and the staging labels |
| App gets AccessDenied reading a secret. Why? | IAM resource ARN, missing kms:Decrypt, execution role vs task role, resource policy |
| How do you avoid downtime during rotation? | Alternating users, caching with refresh on auth failure, testSecret before switching |
| How do you get secrets into EKS pods? | Secrets Store CSI Driver with the AWS provider or External Secrets Operator, with IRSA or Pod Identity |

#### A weak answer and a strong one

> Secrets Manager stores passwords securely and rotates them automatically.

> Secrets Manager stores credentials encrypted with KMS and controls reads through IAM, with every read in CloudTrail. Rotation is a Lambda that runs createSecret, setSecret, testSecret and finishSecret, moving the AWSCURRENT label only after the new password works. Our ECS tasks injected the password at start, so we used alternating users rotation to keep the old login valid for a full cycle, which removed a quarterly Sunday maintenance window.

The strong answer explains the mechanism, names the real trade off with injected variables and ends with a result from real work.

---

## 11. Try This Today

Everything below fits in the 30 day free trial for a new secret. Delete the secret at the end.

- **Generate:** a password with `aws secretsmanager get-random-password --password-length 24 --exclude-punctuation`.
- **Create:** a secret `lab/demo/api-key` from a small JSON file with `create-secret`.
- **Read:** it with `get-secret-value` and pull one field with `jq`.
- **Update:** it with `put-secret-value`, then run `list-secret-version-ids` and watch AWSPREVIOUS appear.
- **Check:** CloudTrail Event history for `GetSecretValue` and find your own call.
- **Clean up:** with `delete-secret --recovery-window-in-days 7`.

---

## 12. Key Takeaways

- Secrets Manager stores credentials encrypted with KMS, guarded by IAM and logged in CloudTrail.
- Versions and the AWSCURRENT, AWSPENDING and AWSPREVIOUS labels make safe rotation possible.
- Rotation is a Lambda with four steps, and the switch happens only after testSecret passes.
- ECS env vars are read at task start, so choose alternating users or refresh in code.
- Grant GetSecretValue on exact ARNs and kms:Decrypt for customer managed keys.
- Next up is **Parameter Store**, which shows the cheaper Systems Manager option for configuration values and simple secrets, and when it beats Secrets Manager.
