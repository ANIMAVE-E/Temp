# Parameter Store

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-parameter-store

Kabir ran the platform team of three at a logistics SaaS company in Hyderabad. Their dispatch app sent delivery OTPs by SMS for about 60,000 orders a day across 23 microservices on ECS. Every service read its settings from a `.env` file copied into the Docker image at build time: database hosts, timeouts, feature flags and the API key for the SMS gateway.

One Thursday evening a hurried hotfix build copied the staging `.env` into the production image. Production started sending OTPs through the staging SMS account, which had a daily cap of 500 messages. For 50 minutes about 6,000 riders could not confirm deliveries, and the operations team in three cities called customers by hand. Fixing it took a full rebuild and redeploy, 35 minutes, because changing one value meant changing the image.

The CTO wanted two things: config that can change without a rebuild, and a hard wall so production can never read staging values by mistake. Kabir found both in AWS Systems Manager Parameter Store, at almost no cost. This lesson follows that fix.

![Map of this topic. A black header node named Parameter Store points to six parts. Types and tiers: String, SecureString and Advanced. Hierarchies and IAM: one path per environment. CLI basics: put, get and get by path. Kabir's config fixed: no more baked env files. Reading from apps: ECS, Python and Lambda. Interview questions: what they really ask.](../images/aws-parameter-store/1796023228270-596036963.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Parameter Store Actually Is

> 💡 **In one line**
> 
> Parameter Store is a capability of AWS Systems Manager that keeps configuration values and simple secrets as named, versioned parameters in a path like hierarchy, with SecureString values encrypted by KMS and access controlled by IAM.

A **parameter** is a name and a value, for example `/shipfast/prod/dispatch/sms_timeout_ms` with the value `4000`. Names that start with a slash form a hierarchy, like folders. Each time you overwrite a value, Parameter Store keeps the old one as an earlier version, so you can see who changed what and roll back.

You met Secrets Manager in the last topic. Parameter Store overlaps with it, but its focus is different: it is a cheap, simple store for all kinds of configuration, and it can hold secrets too. It does not rotate anything by itself.

#### Three parameter types

| Type | What it holds | Example |
|---|---|---|
| String | Any plain text value | /shipfast/prod/dispatch/db_host |
| StringList | Comma separated values | allowed_cities = HYD,BLR,PUN |
| SecureString | Text encrypted with a KMS key, aws/ssm by default | /shipfast/prod/dispatch/sms_api_key |

#### Two tiers

|  | Standard | Advanced |
|---|---|---|
| Cost to store | No extra charge | Charged per parameter per month |
| Max value size | 4 KB | 8 KB |
| Parameters per account per region | 10,000 | 100,000 |
| Parameter policies (expiry, alerts) | No | Yes |
| Share with other accounts through AWS RAM | No | Yes |

Standard is the default and covers most teams. You can move a parameter from Standard to Advanced at any time, but not back without deleting and recreating it.

---

## 2. Creating and Reading Parameters with the CLI

These run with the AWS CLI v2 and credentials that allow `ssm:PutParameter` and `ssm:GetParameter*`.

```bash
aws ssm put-parameter \
  --name /shipfast/prod/dispatch/sms_timeout_ms \
  --type String \
  --value 4000 \
  --region ap-south-1

aws ssm put-parameter \
  --name /shipfast/prod/dispatch/sms_api_key \
  --type SecureString \
  --key-id alias/shipfast-prod \
  --value "$SMS_API_KEY" \
  --region ap-south-1
```

*The second command encrypts the value with a customer managed key. The key comes from an environment variable, not typed on the command line.*

Each successful put prints the version and tier:

```plaintext
{
    "Version": 1,
    "Tier": "Standard"
}
```

#### Reading one value

```bash
aws ssm get-parameter \
  --name /shipfast/prod/dispatch/sms_api_key \
  --with-decryption \
  --query Parameter.Value --output text
```

*Without `--with-decryption`, a SecureString comes back as encrypted text, not the real key.*

#### Reading a whole service's config

```bash
aws ssm get-parameters-by-path \
  --path /shipfast/prod/dispatch \
  --recursive \
  --query 'Parameters[].[Name,Type,Version]' \
  --output text
```

In Kabir's account the output looked like this; your names and versions will differ:

```plaintext
/shipfast/prod/dispatch/db_host	String	3
/shipfast/prod/dispatch/sms_api_key	SecureString	1
/shipfast/prod/dispatch/sms_timeout_ms	String	2
```

#### Changing a value and looking back

```bash
aws ssm put-parameter --name /shipfast/prod/dispatch/sms_timeout_ms --value 6000 --overwrite
aws ssm get-parameter-history --name /shipfast/prod/dispatch/sms_timeout_ms \
  --query 'Parameters[].[Version,Value,LastModifiedUser]' --output text
```

*Without `--overwrite`, putting an existing name fails with ParameterAlreadyExists.*

```plaintext
1	4000	arn:aws:iam::123456789012:user/kabir
2	6000	arn:aws:iam::123456789012:user/kabir
```

You can also read an older version directly with a selector, for example `--name /shipfast/prod/dispatch/sms_timeout_ms:1`.

---

## 3. Hierarchies and IAM: One Wall per Environment

The hierarchy is not just tidy naming. IAM policies can allow a path prefix, so the path becomes the security boundary.

![Parameter hierarchy as a tree. The black root node is /shipfast, the company root. It branches to /shipfast/prod, yellow, which only prod roles can read, and to /shipfast/staging, white, which only staging roles can read. Under prod are dispatch/db_host, a String, and dispatch/sms_api_key, a SecureString encrypted with KMS and shown in yellow. Under staging is dispatch with the same names but staging values.](../images/aws-parameter-store/1796023229024-530756502.png)

*Same parameter names in each environment, different paths, and IAM decides who reaches which branch.*

This is the policy Kabir attached to the production dispatch task role:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadProdDispatchConfig",
      "Effect": "Allow",
      "Action": [
        "ssm:GetParameter",
        "ssm:GetParameters",
        "ssm:GetParametersByPath"
      ],
      "Resource": [
        "arn:aws:ssm:ap-south-1:123456789012:parameter/shipfast/prod/dispatch",
        "arn:aws:ssm:ap-south-1:123456789012:parameter/shipfast/prod/dispatch/*"
      ]
    },
    {
      "Sid": "DecryptProdSecureStrings",
      "Effect": "Allow",
      "Action": "kms:Decrypt",
      "Resource": "arn:aws:kms:ap-south-1:123456789012:key/7d1e4b2a-9c3f-4e8d-a5b6-1f2e3d4c5b6a"
    }
  ]
}
```

*The path itself is listed so GetParametersByPath works, and the /* entry covers everything under it.*

Notice the ARN has no slash between `parameter` and the name, because the name already starts with one. A staging role gets the same policy with `/shipfast/staging`. Now even a wrong `APP_ENV` value cannot reach across: a staging task that asks for a prod path gets AccessDeniedException.

---

## 4. Reading Parameters from Your Applications

#### ECS: inject at task start

```json
{
  "name": "dispatch",
  "image": "123456789012.dkr.ecr.ap-south-1.amazonaws.com/dispatch:5.2.1",
  "secrets": [
    {
      "name": "SMS_API_KEY",
      "valueFrom": "arn:aws:ssm:ap-south-1:123456789012:parameter/shipfast/prod/dispatch/sms_api_key"
    }
  ]
}
```

*A container definition fragment. The task execution role needs ssm:GetParameters and kms:Decrypt for this to work.*

#### Python: load a whole path at start up

```python
import os

import boto3

ssm = boto3.client("ssm", region_name="ap-south-1")


def load_config(prefix: str) -> dict:
    config = {}
    paginator = ssm.get_paginator("get_parameters_by_path")
    for page in paginator.paginate(Path=prefix, Recursive=True, WithDecryption=True):
        for param in page["Parameters"]:
            key = param["Name"][len(prefix):].strip("/").replace("/", "_").upper()
            config[key] = param["Value"]
    return config


env = os.environ.get("APP_ENV", "staging")
settings = load_config(f"/shipfast/{env}/dispatch")
print(sorted(settings))
```

*The paginator matters: GetParametersByPath returns at most 10 parameters per call.*

```plaintext
['DB_HOST', 'SMS_API_KEY', 'SMS_TIMEOUT_MS']
```

For Lambda, the **AWS Parameters and Secrets Lambda Extension** caches parameters on a local endpoint on port 2773, so a busy function does not call the API on every invocation. CloudFormation templates can read values with dynamic references such as `{{resolve:ssm:/shipfast/prod/dispatch/db_host}}`.

> **Note**
> 
> AWS also publishes free **public parameters**. `/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64` always holds the latest Amazon Linux 2023 AMI ID for the region, which is handy in launch templates and Terraform.

---

## 5. Changing Config Without a Rebuild

Values injected into ECS are read only when a task starts. Kabir wanted a change to reach production in minutes without anyone remembering to redeploy, so the team wired up change events.

![Config change flow in two rows. Top row from left to right: put-parameter with overwrite creates version 4, then EventBridge receives a Parameter Store Change event, highlighted yellow, then a small Lambda forces a new ECS deployment. Bottom row: new ECS tasks, yellow, read the path at start, then the service is live with the new value without an image rebuild, shown black.](../images/aws-parameter-store/1796023229683-240105764.png)

*Parameter Store sends a change event to EventBridge for every create, update and delete.*

```json
{
  "source": ["aws.ssm"],
  "detail-type": ["Parameter Store Change"],
  "detail": {
    "name": [{ "prefix": "/shipfast/prod/dispatch/" }],
    "operation": ["Update"]
  }
}
```

*EventBridge event pattern that matches only updates under the prod dispatch path.*

The Lambda target simply calls `ecs update-service --force-new-deployment` for the dispatch service. ECS starts fresh tasks that load the new value and drains the old ones, so users see no downtime.

---

## 6. Kabir's Config, Done Properly

1. **Pick a naming rule:** `/shipfast/<env>/<service>/<key>` in lower case, written down in the team wiki.
2. **Move every value** out of the 23 `.env` files with a one time script; about 180 parameters, 14 of them SecureString.
3. **Create two KMS keys**, one for prod and one for staging, so decrypt permission is split too.
4. **Write path based IAM policies** for each environment's task roles, as in section 3.
5. **Remove .env files from the Docker build**, so one image now runs in any environment.
6. **Add the change event rule** so updates roll out by themselves within a few minutes.

> 💡 **What changed**
> 
> The image no longer knows which environment it is in. The environment is decided by the task role, and the task role can only read its own path. The Thursday mistake is now impossible rather than just unlikely, and a timeout change takes one command instead of a 35 minute rebuild.

The bill did not move. All 180 parameters are Standard tier at standard throughput. Putting them all in Secrets Manager would have cost about USD 72 a month for values that never need rotation.

---

## 7. Parameter Store or Secrets Manager?

|  | Parameter Store | Secrets Manager |
|---|---|---|
| Main purpose | Configuration, with simple secrets | Credentials that must rotate |
| Storage cost | Standard tier at no extra charge | Per secret per month |
| Automatic rotation | No | Yes, Lambda based |
| Max value size | 4 KB or 8 KB | 64 KB |
| Cross region replication | No | Yes |
| Version history | Yes, with labels | Yes, with staging labels |
| Change events | EventBridge Parameter Store Change | CloudTrail based events |

A common split: database passwords that rotate live in Secrets Manager, and everything else lives in Parameter Store. Apps can even read a Secrets Manager secret through Parameter Store using the path `/aws/reference/secretsmanager/<secret-name>`, which keeps one code path.

---

## 8. Common Myths

**✅ Pros**

- Reality: SecureString is KMS encrypted and fine for API keys that do not need rotation.
- Reality: IAM on path prefixes turns the hierarchy into a real access boundary.
- Reality: ECS injected values change only when tasks restart.
- Reality: Standard tier storage has no extra charge, which suits most config.

**❌ Cons**

- Myth: Parameter Store is only for non secret settings.
- Myth: paths are just labels and do not affect security.
- Myth: updating a parameter updates running containers at once.
- Myth: storing config in AWS is always expensive.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Flat names like prod_db_host | No way to grant one environment by prefix | Use paths like /app/prod/service/key |
| Storing an API key as String | Plain text shows in console and API responses | Use SecureString with a KMS key |
| Forgetting --with-decryption | App gets encrypted text and fails to log in | Pass WithDecryption=True for SecureString |
| Ignoring pagination on GetParametersByPath | Only the first 10 values load, others look missing | Use a paginator or loop on NextToken |
| Reading parameters on every request | ThrottlingException under load | Read at start up or cache with a refresh time |
| Granting ssm:* to app roles | Apps can change or delete their own config | Allow only the Get actions on their path |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Parameter Store or Secrets Manager? | Rotation, cost, size, replication; use both with a clear split |
| How do you keep prod and staging config apart? | Path hierarchy, IAM on path prefixes, separate KMS keys |
| What is the difference between Standard and Advanced tiers? | Size, count, policies, cost, sharing through RAM |
| Your app sees only some parameters. Why? | Missing pagination, missing --recursive, IAM on the wrong path |
| How do config changes reach running services? | Restart or redeploy, EventBridge change events, or cached refresh in code |

#### A weak answer and a strong one

> Parameter Store is where you put environment variables in AWS. It is cheaper than Secrets Manager.

> Parameter Store is part of Systems Manager. It holds String, StringList and SecureString parameters in a path hierarchy with version history. I give each environment its own path and write IAM policies on that prefix, with separate KMS keys for SecureString values, so prod cannot read staging. Rotating credentials go in Secrets Manager. On my last project we moved 180 values out of baked env files and an EventBridge rule on Parameter Store Change events now redeploys the service after an update.

The strong answer covers types, hierarchy, security and the trade off with Secrets Manager, then ends with a concrete result.

---

## 11. Try This Today

Standard tier parameters have no storage charge, so this lab costs nothing in a normal account.

- **Create:** `/lab/dev/web/greeting` as a String and `/lab/dev/web/token` as a SecureString.
- **Read:** the whole path with `get-parameters-by-path --path /lab/dev/web --recursive --with-decryption`.
- **Change:** the greeting with `--overwrite` and view it with `get-parameter-history`.
- **Look up:** the latest Amazon Linux 2023 AMI with the public parameter from section 4.
- **Clean up:** with `aws ssm delete-parameters --names /lab/dev/web/greeting /lab/dev/web/token`.

---

## 12. Key Takeaways

- Parameter Store is the Systems Manager store for config and simple secrets, with versions and a path hierarchy.
- Use SecureString with a KMS key for anything sensitive and pass --with-decryption to read it.
- IAM policies on path prefixes keep environments apart, even when someone makes a mistake.
- Values injected into ECS change only on restart; EventBridge change events can trigger that for you.
- Use Parameter Store for config and Secrets Manager for credentials that must rotate.
- Next up is **ACM**, which covers AWS Certificate Manager, how it issues free public TLS certificates for load balancers and CloudFront, and how renewals happen without you.
