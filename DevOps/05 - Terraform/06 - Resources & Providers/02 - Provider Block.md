# Provider Block

*Terraform › Resources & Providers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-provider-block

Vanya was the second DevOps hire at a logistics startup in Hyderabad that tracked about 4,000 trucks across South India. The Terraform code had been written by a contractor in a hurry. The provider block at the top of `main.tf` had an access key and secret key pasted straight in, and no region at all. Terraform picked the region from whatever was set on the laptop that ran it. For eight months that was always Vanya's laptop, so nobody noticed.

Then a new teammate ran `terraform apply` for the first time. That laptop had `us-east-1` as its AWS CLI default from an old college project. Terraform happily built two EC2 instances, an RDS database and an S3 bucket in North Virginia. The GPS pings from trucks now travelled across the world and back, the tracking dashboard timed out for nearly three hours, and the month end bill showed about ₹38,000 for resources nobody wanted. While cleaning up, Vanya also realised the hardcoded keys sat in Git history, readable by 11 contractors. The fix for all of it lived in one small block of HCL.

![Map of this topic. At the top is a black header node, Provider Block, pointing to six parts. The core idea, configure one plugin. Real arguments, region, default_tags and assume_role. Two blocks together, required_providers and provider. Credentials, where the keys come from. What init does, download, lock and start. And interview questions, what they really ask.](../images/terraform-provider-block/1796030583789-315505503.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Provider Block Is

> 💡 **In one line**
> 
> A provider block is the piece of Terraform configuration that tells one provider plugin how to connect: which region or endpoint to use, which credentials or role to use, and which settings to apply to every resource it manages.

Terraform Core does not know how to talk to AWS, Azure, Cloudflare or GitHub. That knowledge lives in **providers**, which are separate plugin programs published on the Terraform Registry. The AWS provider knows every AWS API call; the Azure provider knows the Azure Resource Manager APIs, and so on.

The **provider block** is how you configure one of those plugins. It has a fixed shape: the keyword `provider`, the provider's local name in quotes, and a body of arguments that belong to that provider.

```hcl
provider "aws" {
  region = "ap-south-1"
}
```

*The smallest useful AWS provider block. Every AWS resource in this configuration is now created in Mumbai.*

The arguments inside are defined by the provider, not by Terraform. That is why an AWS provider block has `region` while a Cloudflare provider block has `api_token`. Always check the provider's documentation page on the registry for the exact list.

---

## 2. Two Blocks That Work Together

Beginners often mix up two different blocks. They do different jobs, and a clean project has both.

```hcl
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```

*versions.tf: which provider to download and which versions are allowed.*

- **aws:** the *local name*. Resource types that start with `aws_` use this provider, and the provider block refers to it as `provider "aws"`.
- **source:** the registry address. `hashicorp/aws` is short for `registry.terraform.io/hashicorp/aws`.
- **version:** a constraint. `~> 6.0` allows any 6.x release but never 7.0, so a major upgrade with breaking changes never arrives by surprise.
- **required_version:** the Terraform CLI versions allowed to run this code, which is separate from the provider version.

|  | required_providers (inside terraform) | provider block |
|---|---|---|
| Answers the question | Which plugin and which versions? | How should that plugin connect and behave? |
| Typical contents | source, version | region, profile, assume_role, default_tags |
| Used by | terraform init | terraform plan and apply |
| How many per provider | One entry per provider | One default, plus optional aliases |
| Can it be skipped? | Not for providers outside the hashicorp namespace | Yes, if the provider needs no settings |

> **Note**
> 
> Older code puts `version = "..."` inside the provider block itself. That argument is deprecated. Version constraints belong in `required_providers`.

---

## 3. What Happens When Terraform Runs It

The two blocks are used at different moments. The diagram follows one AWS provider from download to the first API call.

![Flow from top to bottom. required_providers sets the source and version range. terraform init downloads the plugin and writes the lock file. When plan or apply starts, the plugin runs as its own process. The provider block, highlighted in yellow, sends in the region, role and tags. The result, in black, is signed AWS API calls in the region you pinned.](../images/terraform-provider-block/1796030585554-695345633.png)

*init uses required_providers. plan and apply use the provider block.*

```bash
terraform init
```

*Run this once per working folder, and again whenever you add or change a provider.*

```plaintext
Initializing the backend...
Initializing provider plugins...
- Finding hashicorp/aws versions matching "~> 6.0"...
- Installing hashicorp/aws v6.74.0...
- Installed hashicorp/aws v6.74.0 (signed by HashiCorp)

Terraform has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that Terraform can guarantee to make the same selections by default when
you run "terraform init" in the future.

Terraform has been successfully initialized!
```

That is from Terraform 1.x on a fresh folder; the provider version you get will be whatever is newest inside your constraint. The plugin binary lands under `.terraform/providers/`, which you never commit. The lock file `.terraform.lock.hcl` records the exact version and checksums, and you *do* commit it, so every laptop and CI runner uses the same build.

```bash
terraform providers
```

*Lists every provider the configuration needs and where the requirement comes from.*

```plaintext
Providers required by configuration:
.
└── provider[registry.terraform.io/hashicorp/aws] ~> 6.0
```

To move to a newer release inside the constraint later, run `terraform init -upgrade` and review the lock file change in your pull request like any other code change.

---

## 4. The Arguments You Will Actually Use

Here is the provider block Vanya ended up with. Every line exists because of something that went wrong.

```hcl
variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

provider "aws" {
  region              = var.aws_region
  allowed_account_ids = ["111122223333"]

  assume_role {
    role_arn     = "arn:aws:iam::111122223333:role/terraform-deployer"
    session_name = "terraform-fleet"
  }

  default_tags {
    tags = {
      Project     = "fleet-tracker"
      Environment = "prod"
      ManagedBy   = "terraform"
    }
  }
}
```

*providers.tf: region pinned, account checked, role assumed and tags applied everywhere.*

| Argument | What it does | Why Vanya added it |
|---|---|---|
| region | AWS Region for every resource of this provider | Never again depend on a laptop's default region |
| allowed_account_ids | Fails the run if credentials belong to another account | Stops a dev profile from touching prod, or the reverse |
| assume_role | Switches to an IAM role before making any call | One audited role for Terraform, no long lived keys in code |
| default_tags | Adds tags to every taggable resource | Cost reports by project without tagging each resource |
| profile | Named profile from ~/.aws/config | Handy on laptops; CI usually uses a role instead |
| ignore_tags | Tells Terraform to ignore tags other tools add | Avoids endless plan diffs from external tagging |

Provider blocks can read input variables and locals, as `var.aws_region` shows. Keep those values simple and known before the plan starts. A provider that depends on a resource created in the same run is a common source of confusing errors.

---

## 5. Where Credentials Come From

Notice what is missing from Vanya's block: there is no `access_key` and no `secret_key`. The AWS provider searches for credentials in a fixed order and uses the first source it finds.

![Credential lookup order in three rows of two. First row: 1, provider arguments such as access_key or profile in HCL, then 2, environment variables such as AWS_PROFILE and the access key variables. Second row: 3, shared files, ~/.aws/credentials and config, then 4, container role such as an ECS task or CodeBuild. Third row: 5, instance profile, an EC2 role read through IMDS, highlighted in yellow, then the final black node: first match wins, then assume_role is applied if it is set.](../images/terraform-provider-block/1796030588746-807987948.png)

*The AWS provider walks this list from the top and stops at the first source that works.*

On a laptop, the usual pattern is a named profile, often backed by IAM Identity Center so the keys are short lived. On a CI runner or an EC2 build server, the runner's own role is picked up automatically. Either way, the role inside `assume_role` is what Terraform finally uses.

```bash
export AWS_PROFILE=fleet-tools
aws sts get-caller-identity
terraform plan
```

*Check who you are before you plan. The same credential chain is used by the AWS CLI and the Terraform AWS provider.*

```plaintext
{
    "UserId": "AROAQX7EXAMPLE2VANYA:vanya",
    "Account": "111122223333",
    "Arn": "arn:aws:sts::111122223333:assumed-role/AWSReservedSSO_PlatformAdmin_5c1e2f9a0b7d4e31/vanya"
}
```

That output is what an Identity Center user sees; the IDs are made up and yours will differ. If the account number is wrong here, stop. With `allowed_account_ids` set, Terraform would stop anyway with an error saying the account is not allowed.

---

## 6. Vanya's Fix, Step by Step

Vanya did the clean up in one afternoon and opened a single pull request for the team to review.

1. **Kill the leaked keys first:** deactivate and delete the access key in IAM, then check CloudTrail for any use of it by unknown IP addresses.
2. **Pin the plugin:** add `required_providers` with `hashicorp/aws` and `~> 6.0`, run `terraform init` and commit the lock file.
3. **Pin the place:** set `region` and `allowed_account_ids` in the provider block.
4. **Remove secrets from code:** delete `access_key` and `secret_key`, and use a profile on laptops plus `assume_role` for the deploy role.
5. **Tag everything:** add `default_tags` so every new resource carries Project, Environment and ManagedBy.
6. **Clean up the mistake:** destroy the stray North Virginia resources from a configuration pinned to `us-east-1`, then confirm the Mumbai plan is clean.

```bash
terraform fmt -check
terraform validate
terraform plan -out=tfplan
```

*The checks Vanya added to the pull request template.*

```plaintext
Terraform will perform the following actions:

  # aws_s3_bucket.gps_archive will be created
  + resource "aws_s3_bucket" "gps_archive" {
      + arn            = (known after apply)
      + bucket         = "fleet-tracker-gps-archive-prod"
      + force_destroy  = false
      + id             = (known after apply)
      + tags_all       = {
          + "Environment" = "prod"
          + "ManagedBy"   = "terraform"
          + "Project"     = "fleet-tracker"
        }
    }

Plan: 1 to add, 0 to change, 0 to destroy.
```

That plan output is trimmed to the interesting lines. The bucket has no `tags` of its own, yet `tags_all` already holds the three default tags from the provider block.

> 💡 **What changed**
> 
> The resources did not change at all. What changed was the provider block: it now says exactly which account, which region, which role and which tags. Two weeks later another new joiner ran the same code from a laptop set to us-east-1, and the plan went to Mumbai as it should.

---

## 7. Common Myths

**✅ Pros**

- Reality: providers like random and local need no settings, and Terraform uses an empty default configuration for them.
- Reality: keys in HCL end up in Git history, plan files and screen shares. Use profiles and roles.
- Reality: the lock file keeps the same version until someone runs terraform init -upgrade.
- Reality: the version argument inside a provider block is deprecated; use required_providers.

**❌ Cons**

- Myth: every provider must have a provider block or Terraform fails.
- Myth: hardcoding keys is fine because the repository is private.
- Myth: terraform init quietly upgrades providers every time it runs.
- Myth: the provider block is the right place to pin the provider version.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No region in the provider block | Resources land in whatever region the laptop uses | Set region explicitly, from a variable if needed |
| access_key and secret_key in HCL | Keys leak through Git and logs | Use profiles, environment variables or assume_role |
| No version constraint | A new major release breaks the next plan | Use ~> on the major version and commit the lock file |
| Adding .terraform.lock.hcl to .gitignore | Each machine may pick a different provider build | Commit the lock file, ignore only the .terraform folder |
| Expecting default_tags to cover everything | Untaggable resources and things AWS creates for you stay untagged | Check cost reports and tag special cases directly |

---

## 9. Interview Questions on This Topic

Provider configuration comes up early in Terraform interviews because it reveals how carefully someone handles credentials.

| Question | What a strong answer includes |
|---|---|
| What is a provider block? | Configuration for one plugin: region or endpoint, auth, shared settings like default tags |
| required_providers vs provider block? | One sets source and version for init, the other sets connection details for plan and apply |
| How does the AWS provider find credentials? | Provider arguments, environment, shared files, container role, instance profile, then assume_role |
| Why commit .terraform.lock.hcl? | Same provider version and checksums on every machine; upgrade only on purpose |
| How do you stop applying to the wrong account? | allowed_account_ids, a dedicated role per account, and checking identity before plan |

#### A weak answer and a strong one

> The provider block is where we put the AWS keys and region so Terraform can log in.

> The provider block configures one plugin, for example the AWS provider's region, default tags and the role to assume. The version comes from required_providers and the lock file, not from the provider block. I never put keys in HCL. On my last project the provider used assume_role with allowed_account_ids, so a run from the wrong profile failed before touching anything.

The strong answer separates version pinning from configuration, shows a safe credential habit and gives a real guard rail the candidate used.

---

## 10. Try This Today

This exercise uses an AWS free tier account and creates nothing that costs money. A data source only reads.

- **Set up:** create a folder with a `versions.tf` that requires `hashicorp/aws` at `~> 6.0`, and a provider block with `region = "ap-south-1"` and a `default_tags` block.
- **Read who you are:** add `data "aws_caller_identity" "me" {}` and an output for `data.aws_caller_identity.me.account_id`.
- **Run:** `terraform init`, then `terraform plan`, and open `.terraform.lock.hcl` to see the pinned version and hashes.
- **Break it on purpose:** put a wrong number in `allowed_account_ids` and watch the plan stop before any API call that changes anything.

---

## 11. Key Takeaways

- A provider block configures one plugin: region or endpoint, credentials source, and shared settings.
- required_providers picks the plugin and version; the provider block configures how it connects.
- terraform init downloads providers and writes .terraform.lock.hcl, which belongs in Git.
- Never hardcode keys. Use profiles, environment variables, instance or task roles, and assume_role.
- region, allowed_account_ids and default_tags prevent the most common and most expensive mistakes.
- Next up is **Multiple Providers**, which shows how one Terraform configuration manages AWS, Cloudflare and more together, passing values between them.
