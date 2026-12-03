# Sensitive Data in State

*Terraform › Terraform State*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-sensitive-data-in-state

Aarav was the platform engineer at a digital lending startup in Gurugram, a team of about 85 developers shipping a loan app used by two lakh customers. Everything ran on AWS and everything was in Terraform. The state lived in an S3 bucket, encrypted, with versioning on. Aarav was fairly sure the setup was solid.

Then the company hired an outside security firm for a penetration test. The tester was given the same read only developer role every engineer had. Within four minutes the tester ran one command, downloaded `terraform.tfstate`, and pasted three things into the report: the RDS master password for the loans database, the Redis auth token, and the secret key of an IAM user that could write to the KYC documents bucket. The developer role had an old `s3:Get*` on every bucket in the account, so all 85 developers could have done the same.

Aarav's first reaction was confusion. Every one of those values was marked `sensitive = true`. Terraform printed *(sensitive value)* in every plan. How could they be sitting in a file in plain text? This lesson answers that question and walks through how Aarav fixed it.

![Map of this topic. At the top is Sensitive Data in State. Below it are six parts: the core problem, secrets in plain text. What sensitive hides, the screen, not storage. Finding the leak, state pull and jq. Keep secrets out, ephemeral values and write only arguments. Lock the backend, KMS, IAM and audit. And interview questions, what they really ask.](../images/terraform-sensitive-data-in-state/1796030405562-284306295.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Why Secrets End Up in State

> 💡 **In one line**
> 
> Terraform stores every attribute of every managed resource and data source in the state file as plain JSON, including passwords, tokens and private keys, because it needs those real values to plan the next change.

Think about what Terraform has to do on the next plan. To know whether the database password changed, it must compare the new value with the old one. To pass a generated password into another resource, it must remember that password. So the state file keeps the real value, not a mask.

Terraform does not encrypt state on its own. Whether those secrets are safe depends entirely on where the state is stored and who can read it.

> Treat the state file as a secret in itself. Anyone who can read it can read everything inside it.

---

## 2. What sensitive = true Really Does

Marking a variable or output as sensitive is still worth doing. It just protects a different thing than most people assume.

```hcl
variable "db_password" {
  type      = string
  sensitive = true
}

resource "aws_db_instance" "loans" {
  identifier        = "loans-prod"
  engine            = "postgres"
  instance_class    = "db.t4g.large"
  allocated_storage = 100
  username          = "loans_admin"
  password          = var.db_password
}

output "db_password" {
  value     = var.db_password
  sensitive = true
}
```

*A typical setup. The password comes from a sensitive variable and is also exposed as a sensitive output.*

In plan output the value is redacted:

```plaintext
  # aws_db_instance.loans will be created
  + resource "aws_db_instance" "loans" {
      + identifier     = "loans-prod"
      + instance_class = "db.t4g.large"
      + password       = (sensitive value)
      + username       = "loans_admin"
    }
```

But the redaction is only for the screen. Asking for the output directly prints it:

```bash
terraform output
terraform output -raw db_password
```

```plaintext
db_password = <sensitive>
Lend!ng2026#Prod
```

| Where the value appears | Hidden by sensitive = true? |
|---|---|
| terraform plan and apply output | Yes, shown as (sensitive value) |
| terraform output with no name | Yes, shown as  |
| terraform output -raw or -json | No, the real value is printed |
| The state file in the backend | No, stored in plain text |
| A saved plan file from plan -out | No, the plan file holds it too |

---

## 3. How a Secret Travels Into the Bucket

![How a secret travels, in two rows. Top row, left to right: the secret goes in through a variable or a random password resource. Plan output shows it as sensitive value. The state file stores the real text, highlighted in yellow. Bottom row: the backend bucket holds the state as a JSON object, and anyone who can read that object sees every secret, shown as the final outcome.](../images/terraform-sensitive-data-in-state/1796030407080-442276606.png)

*The mask exists only on screen. On disk and in the bucket, the real value is stored.*

Some resources put secrets into state even if you never typed one. `random_password` stores its `result`. `tls_private_key` stores the private key. `aws_iam_access_key` stores the `secret`. A data source that reads `aws_secretsmanager_secret_version` stores the whole `secret_string`. Reading a secret through a data source does not keep it out of state; it copies it in.

---

## 4. Finding Secrets in Your Own State

Before fixing anything, Aarav checked what was exposed. `terraform state pull` prints the current state as JSON from whatever backend is configured, and `jq` picks out fields.

```bash
terraform state pull | jq -r '.resources[] | select(.type == "aws_db_instance") | .instances[0].attributes.password'
```

*Prints the stored password of the first aws_db_instance in state.*

```plaintext
Lend!ng2026#Prod
```

*Output from the loans project. This is exactly what the penetration tester saw.*

A quicker survey is to list every resource type in the state and look for the risky ones:

```bash
terraform state list | grep -E 'random_password|tls_private_key|aws_iam_access_key|aws_db_instance|secret'
```

```plaintext
aws_db_instance.loans
aws_elasticache_replication_group.sessions
aws_iam_access_key.kyc_uploader
data.aws_secretsmanager_secret_version.partner_api
random_password.redis_auth
```

> **Note**
> 
> Run these only on your own machine or a trusted runner, and never paste the output into a ticket or chat. The point of the check is to find secrets, not to spread them.

---

## 5. Keeping Secrets Out of State

The strongest fix is to make sure there is no secret in state to steal. Recent Terraform and the AWS provider give you three good options.

#### Let AWS own the password

```hcl
resource "aws_db_instance" "loans" {
  identifier                  = "loans-prod"
  engine                      = "postgres"
  instance_class              = "db.t4g.large"
  allocated_storage           = 100
  username                    = "loans_admin"
  manage_master_user_password = true
}
```

*RDS generates the master password and keeps it in AWS Secrets Manager. Terraform never sees it, so it never lands in state.*

#### Ephemeral values and write only arguments

Terraform 1.10 added **ephemeral** resources and values, which exist only while a command runs and are never written to plan or state. Terraform 1.11 added **write only arguments**, which accept a value, send it to the provider, and store nothing. Write only argument names end in `_wo` and come with a `_wo_version` number you bump when you want to rotate.

```hcl
ephemeral "random_password" "partner_api" {
  length  = 32
  special = false
}

resource "aws_secretsmanager_secret" "partner_api" {
  name = "lendnow/prod/partner-api-key"
}

resource "aws_secretsmanager_secret_version" "partner_api" {
  secret_id                = aws_secretsmanager_secret.partner_api.id
  secret_string_wo         = ephemeral.random_password.partner_api.result
  secret_string_wo_version = 1
}
```

*The password is generated, written to Secrets Manager, and never stored in state. Change the version to 2 to rotate it.*

The AWS provider also offers `password_wo` on `aws_db_instance` and an ephemeral `aws_secretsmanager_secret_version` for reading secrets without copying them into state. Apps then read the secret from Secrets Manager at runtime, not from a Terraform output.

| Technique | Keeps the secret out of state? | Best for |
|---|---|---|
| sensitive = true | No, only hides it on screen | Every secret variable and output, as a basic habit |
| manage_master_user_password | Yes | RDS and Aurora master passwords |
| Write only arguments (_wo) | Yes | Passwords and secret strings Terraform must set |
| Ephemeral resources | Yes | Generating or reading secrets during a run |
| Data source for a secret | No, copies it into state | Avoid for real secrets |

---

## 6. Locking Down the Backend

Some secrets will always end up in state, and the state also reveals your whole architecture. So the backend needs real protection, not just default settings.

```hcl
terraform {
  backend "s3" {
    bucket       = "lendnow-tfstate-prod"
    key          = "core/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    kms_key_id   = "arn:aws:kms:ap-south-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab"
    use_lockfile = true
  }
}
```

*encrypt with a customer managed KMS key means reading the state needs both S3 and KMS permissions.*

A customer managed KMS key matters because S3 default encryption alone protects against stolen disks, not against people with `s3:GetObject`. With a KMS key, a reader also needs `kms:Decrypt` on that key, which Aarav granted to only two roles. The bucket policy adds a hard wall on top:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "OnlyTerraformRolesReadState",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::lendnow-tfstate-prod/*",
      "Condition": {
        "ArnNotLike": {
          "aws:PrincipalArn": [
            "arn:aws:iam::111122223333:role/terraform-ci",
            "arn:aws:iam::111122223333:role/platform-admin"
          ]
        }
      }
    },
    {
      "Sid": "DenyPlainHttp",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": [
        "arn:aws:s3:::lendnow-tfstate-prod",
        "arn:aws:s3:::lendnow-tfstate-prod/*"
      ],
      "Condition": {
        "Bool": {
          "aws:SecureTransport": "false"
        }
      }
    }
  ]
}
```

*An explicit Deny beats any Allow, so an old broad developer policy can no longer read state.*

- **Block Public Access:** on for the bucket, always.
- **Versioning:** on, but remember old versions hold old secrets too, so the same access rules apply.
- **CloudTrail data events:** for the state bucket, so every read of the state object is logged with who read it.
- **Git:** never commit state. Add `*.tfstate`, `*.tfstate.*` and `.terraform/` to `.gitignore`, and keep secret `.tfvars` files out too.

---

## 7. Aarav's Clean Up, Step by Step

![Layers of protection from top to bottom. First, keep secrets out of state using AWS managed passwords, ephemeral values and write only arguments, highlighted in yellow. Then encrypt the state in S3 with a KMS key. Then restrict who can read it, two roles instead of 85 people. Then audit every read with CloudTrail data events. The final outcome: a leaked bucket no longer leaks secrets.](../images/terraform-sensitive-data-in-state/1796030412963-992105456.png)

*Defence in depth. The top layer removes secrets; the rest protect what is left.*

1. **Rotate first:** the RDS password, the Redis token and the IAM access key were changed the same day. A leaked secret stays leaked until it is rotated.
2. **Switch the database:** `manage_master_user_password = true`, so the password now lives only in Secrets Manager.
3. **Remove generated secrets:** the partner API key moved to an ephemeral `random_password` feeding `secret_string_wo`.
4. **Replace the IAM user:** the KYC uploader got an IAM role instead of an access key, so there was no key to store anywhere.
5. **Lock the bucket:** customer managed KMS key, the Deny bucket policy above, and the developer role's `s3:Get*` scoped to app buckets only.
6. **Turn on auditing:** CloudTrail data events on the state bucket, with an alert for reads by any role other than the two allowed ones.

> 💡 **What changed**
> 
> Two weeks later the security firm ran the same test with the same developer role. The state download failed with AccessDenied, and even the state Aarav pulled as an admin no longer contained the database password or the partner key. The report went from three critical findings to none.

---

## 8. Myths and Common Mistakes

**✅ Pros**

- Reality: sensitive = true only hides values in CLI output; state still holds them.
- Reality: S3 default encryption does not stop anyone who has read access.
- Reality: write only arguments and ephemeral values keep secrets out of state entirely.
- Reality: after a leak, rotating the secret is the only real fix.

**❌ Cons**

- Myth: marking a value sensitive encrypts it in state.
- Myth: an encrypted bucket means the secrets are safe.
- Myth: secrets in state are unavoidable, so nothing can be done.
- Myth: deleting the leaked file or Git commit makes it safe again.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting sensitive = true | Secrets sit in plain text in state | Use write only, ephemeral or AWS managed secrets |
| Broad s3:Get* for developers | Everyone can download state | Deny state reads except Terraform roles |
| Committing terraform.tfstate | Secrets live in Git history forever | Remote backend and a proper .gitignore |
| Reading secrets with data sources | Secret is copied into state | Use the ephemeral resource version |
| Sharing plan files as artifacts | Plan files contain the same secrets | Keep plan files private and short lived |

---

## 9. Interview Questions on This Topic

This is a favourite security question because many candidates confidently give the wrong answer about `sensitive = true`.

| Question | What a strong answer includes |
|---|---|
| Does sensitive = true protect state? | No; it redacts CLI output only, state keeps plain text |
| Why does state hold secrets at all? | Terraform needs real values to compare and pass between resources |
| How do you keep a secret out of state? | Write only arguments, ephemeral resources, provider managed secrets |
| How do you secure an S3 backend? | KMS key, tight IAM and bucket policy, block public access, CloudTrail data events |
| State leaked. What now? | Rotate every secret in it first, then fix access and find the cause |

#### A weak answer and a strong one

> We mark our passwords as sensitive, so they are hidden and safe in Terraform.

> Sensitive only hides values in plan and output; the state file still stores them in plain JSON because Terraform needs real values. So I keep secrets out of state where possible, with manage_master_user_password for RDS and write only arguments fed by ephemeral values, and I lock the backend with a customer managed KMS key, a Deny bucket policy for everyone but the Terraform roles, and CloudTrail data events. After a pentest found secrets in our state, I rotated them all the same day before changing anything else.

The strong answer corrects the common myth, shows both layers of protection, and puts rotation first, which is what an incident lead wants to hear.

---

## 10. Try This Today

About 15 minutes, fully local, no cloud account needed.

1. In an empty folder, write a config with only the random provider and a `random_password` resource, plus an output marked `sensitive = true`.
2. Run `terraform init` and `terraform apply`. Notice the output shows *<sensitive>*.
3. Run `grep -A2 '"result"' terraform.tfstate` and see the real password in plain text.
4. Change the resource to `ephemeral "random_password"`, remove the output, and apply again.
5. Search the state once more and confirm the password is no longer there. Then delete the folder.

---

## 11. Key Takeaways

- State stores every attribute in plain JSON, including passwords, tokens and private keys.
- `sensitive = true` hides values on screen, not in state, plan files or `terraform output -raw`.
- Keep secrets out of state with provider managed secrets, write only arguments and ephemeral resources.
- Protect what remains with a KMS encrypted backend, a strict bucket policy and audit logs on every read.
- If state leaks, rotate every secret in it first; deleting the file does not undo the leak.
- Next up is **Local Backend**, which looks at the default place Terraform keeps state on your own machine and when that is good enough.
