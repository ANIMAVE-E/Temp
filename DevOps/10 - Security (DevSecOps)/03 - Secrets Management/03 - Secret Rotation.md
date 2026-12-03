# Secret Rotation

*Security (DevSecOps) › Secrets Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-secret-rotation

Harsh ran DevOps at a payroll software company in Pune that processed salaries for about 900 businesses. The main PostgreSQL user, `payroll_app`, had the same password for four years. Fourteen services used it, and at least two contractors who had left the company knew it. During an ISO 27001 audit the auditor asked one simple question: "When was this password last changed?" Nobody had a good answer.

So on the last Friday of the month, at 7 PM, Harsh changed the password with `ALTER ROLE` and updated it in the secrets store. Eleven services picked up the new value. Three did not: a cron job with the password in a config file, a reporting service with it baked into its image, and a Lambda function nobody remembered. For 47 minutes, payslip generation failed for 260 companies on salary day. Harsh had done the right thing in the wrong way, and that is the most common story in secret rotation.

![Map of this topic. A black header node reads Secret Rotation and points to six parts. Why rotate, shrink the exposure window. What and how often, passwords, keys and certs. Why rotation breaks, stale copies. Zero downtime, overlap and two users. Automated rotation, the Secrets Manager steps. And interview questions, what they really ask.](../images/security-devsecops-secret-rotation/1796024510668-623407451.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Secret Rotation Means

> 💡 **In one line**
> 
> Secret rotation is replacing a secret with a new value on a schedule or after a suspected leak, updating everything that uses it, and then switching the old value off, all without breaking the apps that depend on it.

Rotation has three parts, and skipping any one of them causes trouble. You **create** a new value, you **distribute** it to every consumer, and you **retire** the old one. Changing the password is the easy bit. Finding every place that uses it is the hard bit.

Rotation is different from revocation. Revocation is an emergency: kill a leaked secret right now, even if something breaks. Rotation is routine: replace secrets calmly, often enough that it becomes boring. Teams that rotate regularly find revocation much less scary, because they already know every consumer.

---

## 2. Why Rotate, and How Often

Secrets leak quietly: in an old laptop backup, a log file, a former employee's notes. Rotation puts an expiry date on every leak you have not discovered yet. A password that changes every 30 days is only useful to an attacker for at most 30 days.

| Secret | Common rotation practice | Typical tool |
|---|---|---|
| Database passwords | Every 30 to 90 days, or use short lived dynamic credentials | AWS Secrets Manager, HashiCorp Vault |
| AWS IAM access keys | Every 90 days, or better, replace with IAM roles | IAM, IAM Identity Center |
| Third party API keys | Every 90 to 180 days where the provider allows two keys | Provider console plus your secrets store |
| Public TLS certificates | Automated renewal; the maximum lifetime is 200 days from March 2026 and shrinks to 47 days by 2029 | cert-manager, ACM, Certbot |
| SSH keys | When people change roles, or use short lived SSH certificates | Vault SSH, cloud session tools |
| Any secret | Immediately after a suspected leak or when someone with access leaves | Your runbook |

Compliance frameworks such as ISO 27001, SOC 2 and PCI DSS expect you to manage credential lifetimes and change credentials when compromise is suspected. Auditors will ask for evidence, so automated rotation with logs is far easier to defend than a spreadsheet.

---

## 3. Why Rotation Breaks Things

The danger is the gap between changing the secret and every consumer using the new value. Any copy of the old value that you forgot about becomes an outage.

![How a naive rotation causes an outage, in two rows. Top row: password changed with ALTER ROLE at 7 PM, then the store updated with the new value saved, then stale copies in a cron job, a Lambda function and an image, highlighted in yellow. Bottom row: login failures with auth failed errors, then the outage, 47 minutes with no payslips, shown as the final black node.](../images/security-devsecops-secret-rotation/1796024511894-335255203.png)

*The new password was fine. The copies of the old one were the problem.*

Here is what the reporting service logged the moment Harsh changed the password. This is the standard PostgreSQL message; your user name will differ.

```plaintext
psycopg.OperationalError: connection failed: FATAL:  password authentication failed for user "payroll_app"
```

Stale copies hide in predictable places: environment variables that are only read at startup, config files on servers, values baked into container images, connection pools that hold old connections, and functions or cron jobs that run rarely. Before any rotation, list every consumer. If you cannot list them, that is the first problem to fix.

---

## 4. Zero Downtime Rotation Patterns

The trick in every safe pattern is the same: for a short time, *both* the old and the new value must work.

| Pattern | How it works | Good for | Watch out for |
|---|---|---|---|
| Two keys overlap | Create a second key, move consumers, then disable the first | IAM access keys, API keys with primary and secondary | IAM allows at most two access keys per user |
| Alternating users | Two database users; rotate the one not in use, then switch | Databases with many consumers | Both users need identical permissions |
| Single user | Change the one password, apps retry with the new value | Simple apps that refetch on failure | A short window of failed logins |
| Dynamic credentials | Every app instance gets its own short lived user | Vault database secrets engine | The database must allow user creation |

AWS Secrets Manager names two of these strategies directly: **single user** and **alternating users**. With alternating users, the secret holds either `payroll_app` or `payroll_app_clone`, and each rotation changes the password of the user that is not currently live.

---

## 5. Rotating an IAM Access Key by Hand

Manual rotation is worth knowing because it shows the overlap pattern clearly. Suppose a CI system uses an IAM user called `ci-deploy`.

#### Step 1: create a second key

```bash
aws iam create-access-key --user-name ci-deploy
```

*The secret access key is shown only once. Save it straight into your CI secret store.*

```plaintext
{
    "AccessKey": {
        "UserName": "ci-deploy",
        "AccessKeyId": "AKIAI44QH8DHBEXAMPLE",
        "Status": "Active",
        "SecretAccessKey": "je7MtGbClwBF/2Zp9Utk/h3yCo8nvbEXAMPLEKEY",
        "CreateDate": "2026-11-27T09:14:52+00:00"
    }
}
```

#### Step 2: move consumers, then confirm the old key is idle

```bash
aws iam get-access-key-last-used --access-key-id AKIAIOSFODNN7EXAMPLE
```

*Run this a day after switching CI to the new key. The old key should show no recent use.*

```plaintext
{
    "UserName": "ci-deploy",
    "AccessKeyLastUsed": {
        "LastUsedDate": "2026-11-27T08:51:00+00:00",
        "ServiceName": "s3",
        "Region": "ap-south-1"
    }
}
```

#### Step 3: disable, wait, then delete

```bash
aws iam update-access-key --user-name ci-deploy --access-key-id AKIAIOSFODNN7EXAMPLE --status Inactive
aws iam delete-access-key --user-name ci-deploy --access-key-id AKIAIOSFODNN7EXAMPLE
```

*Run the delete only after a few quiet days. An inactive key can be switched back on if something forgotten breaks.*

> **Note**
> 
> Disabling before deleting is your safety net. If a forgotten job fails, you can set the old key back to Active in seconds, fix the job and try again.

---

## 6. Automated Rotation with AWS Secrets Manager

Doing this by hand for every secret does not scale. AWS Secrets Manager can rotate a secret on a schedule using a Lambda function. AWS provides ready made rotation functions for Amazon RDS, Aurora, Redshift and DocumentDB, and you can write your own for anything else.

![The four steps of a Secrets Manager rotation, in two rows. Top row: createSecret makes a new version labelled AWSPENDING, then setSecret applies it in the database, then testSecret logs in with it, highlighted in yellow. Bottom row: finishSecret moves the AWSCURRENT label to the new version, shown in black, then the old version is labelled AWSPREVIOUS, shown in grey.](../images/security-devsecops-secret-rotation/1796024512941-839108003.png)

*The new value is tested before any app is told about it. The old one stays available as AWSPREVIOUS.*

```bash
aws secretsmanager rotate-secret \
  --secret-id prod/payroll/db \
  --rotation-lambda-arn arn:aws:lambda:ap-south-1:123456789012:function:payroll-db-rotation \
  --rotation-rules '{"ScheduleExpression": "rate(30 days)"}'
```

*Turns on rotation every 30 days and runs the first rotation straight away.*

```bash
aws secretsmanager describe-secret --secret-id prod/payroll/db \
  --query '{Enabled:RotationEnabled,Rules:RotationRules,Last:LastRotatedDate,Next:NextRotationDate}'
```

A day later the output looks like this; your dates will differ.

```plaintext
{
    "Enabled": true,
    "Rules": {
        "ScheduleExpression": "rate(30 days)"
    },
    "Last": "2026-11-27T05:30:12.481000+05:30",
    "Next": "2026-12-27T05:29:59+05:30"
}
```

Most teams define this in Terraform so the schedule is reviewed like any other change:

```hcl
resource "aws_secretsmanager_secret_rotation" "payroll_db" {
  secret_id           = aws_secretsmanager_secret.payroll_db.id
  rotation_lambda_arn = aws_lambda_function.payroll_db_rotation.arn

  rotation_rules {
    schedule_expression = "rate(30 days)"
  }
}
```

For the RDS master user there is an even simpler option: create the instance with `--manage-master-user-password`, and RDS stores the password in Secrets Manager and rotates it for you, every 7 days by default.

---

## 7. Making Apps Rotation Friendly

Automation only helps if apps fetch the new value. A rotation friendly app caches the secret for a few minutes, and when a login fails it fetches the secret again before giving up.

```python
import json
import time

import boto3
import psycopg

SECRET_ID = "prod/payroll/db"
CACHE_SECONDS = 300
_client = boto3.client("secretsmanager", region_name="ap-south-1")
_cache = {"value": None, "fetched_at": 0.0}


def get_db_secret(force: bool = False) -> dict:
    age = time.time() - _cache["fetched_at"]
    if force or _cache["value"] is None or age > CACHE_SECONDS:
        response = _client.get_secret_value(SecretId=SECRET_ID)
        _cache["value"] = json.loads(response["SecretString"])
        _cache["fetched_at"] = time.time()
    return _cache["value"]


def connect() -> psycopg.Connection:
    for attempt in range(2):
        secret = get_db_secret(force=attempt > 0)
        try:
            return psycopg.connect(
                host=secret["host"],
                dbname=secret["dbname"],
                user=secret["username"],
                password=secret["password"],
                connect_timeout=5,
            )
        except psycopg.OperationalError:
            if attempt == 1:
                raise
    raise RuntimeError("could not connect")
```

*Cache for five minutes, and on a failed login refetch once before raising the error.*

AWS also publishes caching client libraries for Secrets Manager in Python, Java, Go and .NET that handle the cache for you. Whichever you use, the rule is the same: never read a secret once at startup and hold it forever.

---

## 8. Harsh's Rotation, Done Properly

1. **List every consumer:** search code, config repos, images, Lambda functions and cron jobs for the user name and host. Harsh found 17, not 14.
2. **Remove hidden copies:** move the cron job, reporting service and Lambda to read from Secrets Manager.
3. **Create a twin user:** `payroll_app_clone` with exactly the same grants.
4. **Switch to alternating users:** configure the AWS rotation function for that strategy with a 30 day schedule.
5. **Make apps refetch:** five minute cache plus refetch on authentication failure.
6. **Alert on failure:** an EventBridge rule on rotation failure events pages the on call engineer.

> 💡 **What changed**
> 
> The next rotation ran at 5:30 AM on a weekday with nobody awake. Secrets Manager created a new password for the idle user, tested it, and moved the AWSCURRENT label. Apps picked it up within five minutes. Error count on the dashboard: zero. The auditor got a log of every rotation for the past quarter.

---

## 9. Myths vs Reality

**✅ Pros**

- Reality: rotation limits how long an undiscovered leak stays useful, even if you never learn about it.
- Reality: frequent, automated rotation is safer and calmer than rare manual changes.
- Reality: with overlap or alternating users, rotation needs no downtime at all.
- Reality: short lived credentials from roles or Vault remove most rotation work.

**❌ Cons**

- Myth: if nothing has leaked, there is no reason to rotate.
- Myth: rotating once a year during the audit is enough.
- Myth: rotation always means a maintenance window.
- Myth: every system needs a long lived password that someone rotates.

---

## 10. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rotating without a consumer list | Forgotten copies fail after the change | Inventory every consumer first |
| Deleting the old value immediately | No quick way back if something breaks | Disable first, delete after a quiet period |
| Reading secrets once at startup | Apps keep the old value until restart | Cache briefly and refetch on auth failure |
| Rotating on Friday evening by hand | Failures land on the busiest or emptiest hours | Automate, and run in a quiet weekday window |
| No alert on rotation failure | A failed rotation goes unnoticed for weeks | Alert on rotation failure events |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why rotate secrets if nothing leaked? | Undiscovered leaks, people leaving, compliance, limited exposure window |
| How do you rotate without downtime? | Overlap so both values work, alternating users, apps that refetch |
| Rotation vs revocation? | Routine and planned vs emergency and immediate |
| How does Secrets Manager rotation work? | Lambda with createSecret, setSecret, testSecret, finishSecret and staging labels |
| How do you avoid rotation entirely? | IAM roles, workload identity, Vault dynamic credentials |

#### A weak answer and a strong one

> We change the passwords every few months and update the config files.

> I first make sure every consumer reads the secret from one store and can refetch it. Then I use a pattern where old and new values overlap: two IAM keys, or alternating database users with Secrets Manager rotating every 30 days through its four step Lambda. The old value is disabled before it is deleted, rotation failures page on call, and wherever possible I replace long lived secrets with roles or dynamic credentials so there is nothing to rotate.

The strong answer shows the order of work, names a real mechanism and ends by reducing the problem itself. That is how senior engineers talk about rotation.

---

## 12. Try This Today and Key Takeaways

IAM is free on any AWS account, so this exercise costs nothing. It takes about 20 minutes.

- **Create a lab user:** make an IAM user called `rotation-lab` with no permissions and give it one access key.
- **Configure it:** run `aws configure --profile rotation-lab` and confirm with `aws sts get-caller-identity --profile rotation-lab`.
- **Rotate with overlap:** create a second key, switch the profile to it, check `get-access-key-last-used` on the old key, then disable and delete it.
- **Clean up:** delete the remaining key and the user when you are done.

#### Key Takeaways

- Rotation means create, distribute and retire, and the distribute step is where outages come from.
- Rotate on a schedule and immediately after a suspected leak or a departure.
- Safe rotation always has a window where both old and new values work.
- AWS Secrets Manager rotates through createSecret, setSecret, testSecret and finishSecret with staging labels.
- Apps must cache briefly and refetch on authentication failure, or automation will still break them.
- Next up is **Secret Encryption**, which covers how secrets are protected while they are stored, from KMS envelope encryption to encrypted Kubernetes Secrets.
