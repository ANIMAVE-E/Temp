# Providers

*Terraform › Terraform Core Concepts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-providers

Vanya was a platform engineer at a logistics startup in Hyderabad whose app tracked about 1,200 delivery trucks across Telangana and Andhra Pradesh. All of the AWS setup lived in Terraform, and it had worked for a year. One Monday at 9:40 AM, the CI pipeline that ran `terraform plan` on every pull request suddenly failed with 23 errors. Nobody had touched the Terraform code since Friday.

The cause took Vanya almost three hours to find. The code had no version constraint for the AWS provider, and the lock file was listed in `.gitignore`. The CI runner was a fresh container, so every run downloaded the newest provider, and a new major version with breaking changes had come out over the weekend. Vanya's laptop still had the old version cached, so everything looked fine locally. Fourteen merged pull requests, including a fix for the route tracking API, sat blocked until lunch. The fix was three lines and one file in Git, and by the end of this lesson you will know exactly which ones.

![Map of this topic. At the top is Providers. Below it are six parts: what a provider is, a plugin for one API. Version constraints, the tilde arrow operator and the lock file. How core talks to it, a separate plugin process. Aliases and many clouds, two regions in one config. init and the Registry, download, verify and record. And interview questions, what they really ask.](../images/terraform-providers/1796030514252-61089818.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Provider Actually Is

> 💡 **In one line**
> 
> A provider is a plugin that teaches Terraform how to talk to one API, such as AWS, Azure, Google Cloud, Kubernetes or Cloudflare, by turning the resources in your HCL into the create, read, update and delete calls that API understands.

Terraform itself knows nothing about EC2 or S3. The Terraform binary, called **core**, only knows how to read configuration, build a dependency graph, compare it with state and plan changes. Every resource type you use, such as `aws_instance` or `azurerm_resource_group`, comes from a provider. The prefix before the first underscore tells you which provider owns it.

Providers are published on the **Terraform Registry** at registry.terraform.io under an address like `hashicorp/aws`. There are three tiers you will see on the Registry: *official* providers maintained by HashiCorp, *partner* providers maintained by the company behind the API (for example `cloudflare/cloudflare` or `datadog/datadog`), and *community* providers published by individuals.

> Core plans. Providers do the talking.

---

## 2. How Terraform Talks to a Provider

A provider is a separate executable. When you run `terraform plan`, core starts the provider as its own process and talks to it over a local gRPC connection called the plugin protocol.

![Flow from top to bottom: Terraform core reads HCL and builds the graph. It sends plan, apply and read requests over the plugin protocol using gRPC, highlighted in yellow. The provider plugin, the terraform-provider-aws process, also highlighted in yellow, receives them. The plugin calls the cloud API, here AWS endpoints for EC2, S3 and IAM. At the bottom, shown in black, are the real resources, created, read or deleted.](../images/terraform-providers/1796030515663-227874902.png)

*Core never calls AWS itself. The provider process does that on its behalf.*

- **Core:** parses HCL, works out the order of operations and decides what must change.
- **Provider:** knows the schema of every resource it supports, validates your arguments and makes the real API calls with your credentials.
- **Why it matters:** providers are released on their own schedule, separate from Terraform itself. That is exactly why Vanya's code broke while the Terraform version stayed the same.

---

## 3. Declaring and Configuring Providers

Two blocks are involved. The `required_providers` block inside `terraform` says *which* providers and *which versions*. The `provider` block says *how to configure* one, such as the region and credentials.

```hcl
terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}

provider "aws" {
  region = "ap-south-1"

  assume_role {
    role_arn     = "arn:aws:iam::111122223333:role/terraform-deploy"
    session_name = "terraform-ci"
  }

  default_tags {
    tags = {
      Project   = "fleet-tracker"
      ManagedBy = "terraform"
    }
  }
}
```

*versions.tf and providers.tf: `source` is the Registry address, `version` is the allowed range, and `default_tags` adds these tags to every AWS resource that supports tags.*

- **aws = { ... }:** the local name. You refer to the provider as `aws` everywhere else in the code.
- **source:** short for `registry.terraform.io/hashicorp/aws`. Always set it; never rely on Terraform guessing.
- **assume_role:** Terraform starts with whatever credentials it finds (an AWS profile, environment variables or the CI runner's IAM role) and then switches to a role that has only the permissions it needs.
- **No keys in code:** access keys never go inside the provider block. Use `AWS_PROFILE` on a laptop and OIDC or an instance role in CI.

---

## 4. terraform init, the Registry and the Lock File

Providers are installed by `terraform init`. This is what happens behind the scenes.

![Init flow in two rows. Top row: required_providers gives the source and version, then a lock file check reuses the pinned version, highlighted in yellow, then the Registry gives the download of the matching build for your platform. Bottom row: Terraform verifies the signature and checksums, saves the plugin under .terraform/providers, highlighted in yellow, and finally the lock file, .terraform.lock.hcl, has the version and hashes saved, shown in black.](../images/terraform-providers/1796030517439-199409607.png)

*init downloads once, verifies, and writes down exactly what it chose.*

```bash
terraform init
```

*Run in the folder that holds your .tf files. The output below is from Terraform 1.17 on a Mac in November 2026; your versions will differ.*

```plaintext
Initializing the backend...

Initializing provider plugins...
- Finding hashicorp/random versions matching "~> 3.7"...
- Finding hashicorp/aws versions matching "~> 6.0"...
- Installing hashicorp/random v3.9.1...
- Installed hashicorp/random v3.9.1 (signed by HashiCorp)
- Installing hashicorp/aws v6.74.0...
- Installed hashicorp/aws v6.74.0 (signed by HashiCorp)

Terraform has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that Terraform can guarantee to make the same selections by default when
you run "terraform init" in the future.

Terraform has been successfully initialized!
```

The lock file is the key to Vanya's story. It records the exact version picked and the checksums of the package.

```hcl
provider "registry.terraform.io/hashicorp/aws" {
  version     = "6.74.0"
  constraints = "~> 6.0"
  hashes = [
    "h1:GGkXKbt7+sXkQXj3O1PUmnYW+/9N94EXSLcN1DqD/Uk=",
    "zh:0195ddb9287fe55c791d473cb8f9d4a14652d3f355790ad8ad52d76636b21b3d",
  ]
}
```

*A trimmed .terraform.lock.hcl. Commit it to Git; the .terraform folder itself stays out of Git.*

Two more commands help you see what is installed:

```bash
terraform providers
terraform version
```

```plaintext
Providers required by configuration:
.
├── provider[registry.terraform.io/hashicorp/random] ~> 3.7
└── provider[registry.terraform.io/hashicorp/aws] ~> 6.0

Terraform v1.17.2
on darwin_arm64
+ provider registry.terraform.io/hashicorp/aws v6.74.0
+ provider registry.terraform.io/hashicorp/random v3.9.1
```

> **Note**
> 
> Once the lock file exists, a plain `terraform init` keeps using the locked version even if newer ones match the constraint. To move forward on purpose, run `terraform init -upgrade` on a branch and review the plan.

---

## 5. Version Constraints

The `version` argument accepts a range. The pessimistic operator `~>` is the one you will use most.

| Constraint | Allows | When to use it |
|---|---|---|
| = 6.74.0 | Exactly 6.74.0 | Rarely; pinning a known good build during an incident |
| ~> 6.0 | 6.0 up to, but not including, 7.0 | Normal choice for a provider: minor updates, no new major |
| ~> 6.74.0 | 6.74.x patches only | Very cautious teams or fragile code |
| >= 6.0 | 6.0 and every future version | Avoid for providers; this is how Vanya got a new major |
| >= 6.20, < 7.0 | An explicit range | When you need a feature added in 6.20 |

Providers follow semantic versioning, so breaking changes are saved for major versions. A constraint like `~> 6.0` plus a committed lock file means a new major release can never reach CI by surprise.

---

## 6. Aliases: Two Regions and Many Clouds

Vanya's team later served map tiles through CloudFront. CloudFront only accepts ACM certificates issued in `us-east-1`, while everything else ran in Mumbai. One provider block cannot be in two regions, so you add a second configuration with an `alias`.

```hcl
provider "aws" {
  alias  = "virginia"
  region = "us-east-1"
}

resource "aws_acm_certificate" "tiles" {
  provider          = aws.virginia
  domain_name       = "tiles.example.in"
  validation_method = "DNS"
}
```

*The block without an alias stays the default. Resources pick the other one with `provider = aws.virginia`.*

For modules, you pass an aliased provider with `providers = { aws = aws.virginia }` in the module block. The same mechanism lets one configuration use several clouds and services side by side.

| Provider source | Typical resources | Note |
|---|---|---|
| hashicorp/aws | aws_vpc, aws_instance, aws_s3_bucket | One configuration per region or account |
| hashicorp/azurerm | azurerm_resource_group, azurerm_linux_virtual_machine | Needs an empty features {} block |
| hashicorp/google | google_compute_instance, google_storage_bucket | Usually set project and region |
| hashicorp/kubernetes | kubernetes_namespace, kubernetes_deployment | Talks to a cluster API server |
| cloudflare/cloudflare | DNS records, WAF rules | A partner provider |
| hashicorp/random, hashicorp/local | random_id, local_file | No cloud at all, great for practice |

> 💡 **Why this design works**
> 
> Because every provider speaks the same plugin protocol, one plan can create a VPC in AWS, a DNS record in Cloudflare and a namespace in Kubernetes, and still order them correctly. You learn the Terraform workflow once and reuse it everywhere.

---

## 7. Vanya's Pipeline, Fixed Properly

Here is what Vanya changed that Monday afternoon. Since then, provider upgrades have been a planned 20 minute job instead of a surprise.

1. **Add required_providers:** `source = "hashicorp/aws"` with `version = "~> 6.0"`, so a new major cannot sneak in.
2. **Commit the lock file:** remove `.terraform.lock.hcl` from `.gitignore`, keep `.terraform/` ignored.
3. **Record every platform:** run `terraform providers lock -platform=linux_amd64 -platform=darwin_arm64` so Mac laptops and Linux CI share full checksums.
4. **Upgrade on purpose:** once a month, run `terraform init -upgrade` on a branch, read the provider changelog and check that the plan shows no surprises.
5. **Clean credentials:** CI uses OIDC with an IAM role, and the provider assumes a narrow deploy role.
6. **Second region by alias:** the CloudFront certificate uses `aws.virginia` instead of a separate copy of the code.

```bash
terraform providers lock -platform=linux_amd64 -platform=darwin_arm64
```

*Run once after changing providers, then commit the updated lock file.*

```plaintext
- Fetching hashicorp/aws 6.74.0 for linux_amd64...
- Retrieved hashicorp/aws 6.74.0 for linux_amd64 (signed by HashiCorp)
- Fetching hashicorp/aws 6.74.0 for darwin_arm64...
- Retrieved hashicorp/aws 6.74.0 for darwin_arm64 (signed by HashiCorp)

Success! Terraform has updated the lock file.
```

---

## 8. Common Myths

**✅ Pros**

- Reality: providers are separate plugins with their own release cycle, downloaded by init.
- Reality: the lock file belongs in Git; only the .terraform folder stays out.
- Reality: one configuration can use many providers and several aliases of the same one.
- Reality: credentials come from profiles, environment variables or roles, not the provider block.

**❌ Cons**

- Myth: the AWS support is built into the Terraform binary.
- Myth: .terraform.lock.hcl is a temporary file like node_modules.
- Myth: one configuration can only talk to one cloud or one region.
- Myth: access keys should be written in the provider block so CI can find them.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No version constraint | A new major breaks plans overnight | Use ~> on every provider |
| Lock file in .gitignore | Laptops and CI run different versions | Commit .terraform.lock.hcl |
| Committing the .terraform folder | Huge binaries for the wrong OS in Git | Ignore .terraform/, keep only the lock file |
| Copying the whole config for a second region | Two copies drift apart | Use a provider alias |
| Hardcoded access keys | Keys leak through Git history | Use profiles, OIDC or IAM roles |

---

## 10. Interview Questions on This Topic

Provider questions are a quick way for interviewers to tell who has run Terraform in a team and who has only followed a tutorial.

| Question | What a strong answer includes |
|---|---|
| What is a Terraform provider? | A plugin that maps resources to one API, installed from the Registry |
| What does ~> 6.0 mean? | Any 6.x version, never 7.0 |
| Should the lock file be committed? | Yes, it pins versions and checksums for everyone |
| How do you use two AWS regions? | A second provider block with alias, selected with provider = aws.name |
| How do you upgrade a provider safely? | init -upgrade on a branch, read the changelog, review the plan |

#### A weak answer and a strong one

> A provider is what connects Terraform to AWS. You write provider aws and give the region.

> A provider is a separate plugin that core runs over gRPC, and it maps resources like aws_instance to real API calls. I declare each one in required_providers with a source and a ~> constraint, commit the lock file so CI and laptops use the same build, and upgrade with init -upgrade on a branch. For a CloudFront certificate I add an aliased provider in us-east-1.

The strong answer shows how providers work, how versions are controlled in a team and a real multi region case.

---

## 11. Try This Today

This exercise uses only the `random` and `local` providers, so it is free and needs no cloud account. It takes about 15 minutes.

```hcl
terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "random_pet" "name" {
  length = 2
}

resource "local_file" "hello" {
  filename = "${path.module}/hello.txt"
  content  = "Hello from ${random_pet.name.id}\n"
}
```

*lab/main.tf: two providers, no credentials.*

- **Step 1:** run `terraform init` and read which versions were installed.
- **Step 2:** open `.terraform.lock.hcl` and find the version and hashes for both providers.
- **Step 3:** run `terraform apply`, then `terraform providers` and `terraform version`.
- **Step 4:** change the random constraint to `~> 3.6.0` and run `terraform init`. Read the error about the locked version, then run `terraform init -upgrade` and see the lock file change.

---

## 12. Key Takeaways

- Providers are plugins that turn resources into API calls; core only plans and orders work.
- Declare every provider in required_providers with a source and a ~> constraint.
- terraform init downloads, verifies and records providers in .terraform.lock.hcl, which belongs in Git.
- Upgrade on purpose with terraform init -upgrade, never by accident in CI.
- Use alias for a second region or account, and keep credentials out of the provider block.
- Next up is **Resources**, which explains the blocks that describe each real piece of infrastructure, their arguments, attributes and lifecycle.
