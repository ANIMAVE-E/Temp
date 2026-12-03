# Multiple Providers

*Terraform › Resources & Providers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-multiple-providers

Kartik ran infrastructure for a handmade home decor brand in Jaipur that sold online to about 1.2 lakh visitors a month. The servers, load balancer and database were on AWS and were built with Terraform. DNS was on Cloudflare, and that part was done by hand in the dashboard. Nobody thought much about it, because the DNS record changed maybe twice a year.

Two days before the Diwali sale, a change to the checkout service replaced its Application Load Balancer. Terraform did its job perfectly, and the new ALB came up with a brand new DNS name. But the CNAME for `checkout` in Cloudflare still pointed at the old one, which no longer existed. The person who usually updated it was on a flight. For 52 minutes at peak evening traffic, every checkout page returned an error, and the team later estimated about ₹4.6 lakh of lost orders. The real problem was simple: two systems that depended on each other were managed in two different places.

![Map of this topic. At the top is a black header node, Multiple Providers, pointing to six parts. The core idea, one config with many plugins. Values across providers, the ALB name into Cloudflare. Declaring them, required_providers entries. Credentials per provider, least privilege for each. Who owns a resource, the type prefix decides. And interview questions, what they really ask.](../images/terraform-multiple-providers/1796031052022-734402944.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multiple Providers Means

> 💡 **In one line**
> 
> Using multiple providers means one Terraform configuration declares and configures several provider plugins, such as AWS, Cloudflare and random, so their resources share one plan, one dependency graph and one state, and can pass values to each other.

Real systems are rarely inside a single vendor. Compute might be on AWS, DNS and CDN on Cloudflare, repositories on GitHub, alerts in PagerDuty and dashboards in Grafana. Terraform was designed for this. Each service gets its own plugin, and Terraform Core sits in the middle, building one graph that covers all of them.

There is no special syntax to switch this on. You list each provider in `required_providers`, configure each one with its own provider block if it needs settings, and then write resources as usual.

---

## 2. Declaring Them in required_providers

Here is the `versions.tf` Kartik wrote for the checkout stack. It declares three providers.

```hcl
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}
```

*One entry per provider. The key on the left is the local name used everywhere else in the code.*

- **Local name:** `aws`, `cloudflare` and `random`. Provider blocks and resource types refer to these names.
- **Source:** the registry address. Providers outside the `hashicorp` namespace, like `cloudflare/cloudflare`, must be declared, or Terraform guesses `hashicorp/cloudflare` and fails.
- **Version:** each provider has its own release cycle, so each gets its own constraint.

These are providers you will see often in Indian product companies and service firms.

| Provider | Source address | Typical resources |
|---|---|---|
| AWS | hashicorp/aws | aws_instance, aws_lb, aws_s3_bucket |
| Azure | hashicorp/azurerm | azurerm_resource_group, azurerm_linux_virtual_machine |
| Google Cloud | hashicorp/google | google_compute_instance, google_storage_bucket |
| Cloudflare | cloudflare/cloudflare | cloudflare_dns_record, cloudflare_ruleset |
| GitHub | integrations/github | github_repository, github_branch_protection |
| Kubernetes | hashicorp/kubernetes | kubernetes_namespace, kubernetes_secret |
| Random | hashicorp/random | random_id, random_password, random_pet |

---

## 3. How Terraform Knows Which Provider Owns a Resource

Terraform reads the first word of the resource type, up to the first underscore, and matches it to a local name. `aws_lb` belongs to `aws`, `cloudflare_dns_record` belongs to `cloudflare`, and `random_id` belongs to `random`. You never write "use this provider" for normal cases.

![Terraform Core, in black, holds one graph, one plan and one state. It talks to three plugins side by side: the aws plugin for aws_lb and security groups, the cloudflare plugin for cloudflare_dns_record, highlighted in yellow, and the random plugin for random_id. Below them, the aws plugin calls AWS APIs in ap-south-1, the cloudflare plugin calls the Cloudflare API for your DNS zone, and the random plugin has no remote API, its values live in state, shown in grey.](../images/terraform-multiple-providers/1796031053273-748195823.png)

*One Core, several plugins, each talking only to its own service.*

Each plugin runs as its own process and only knows its own service. The AWS plugin has no idea Cloudflare exists. What ties them together is Terraform Core: it sees that one resource reads an attribute from another and orders the work accordingly.

> **Note**
> 
> The `provider` meta argument on a resource lets you override the automatic choice. You need it for aliases, which come in the next topic, and in rare cases where a provider's local name does not match its resource prefix.

---

## 4. Kartik's Config: AWS Load Balancer Plus Cloudflare DNS

The provider blocks are short. AWS gets a region. Cloudflare gets an empty block because it reads its API token from the `CLOUDFLARE_API_TOKEN` environment variable, which keeps the token out of the code.

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "cloudflare" {}
```

*providers.tf. The random provider needs no settings, so it has no block at all.*

```hcl
variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "cloudflare_zone_id" {
  type = string
}

resource "random_id" "suffix" {
  byte_length = 2
}

resource "aws_security_group" "alb" {
  name   = "checkout-alb-${random_id.suffix.hex}"
  vpc_id = var.vpc_id
}

resource "aws_lb" "checkout" {
  name               = "checkout-${random_id.suffix.hex}"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.public_subnet_ids
}

resource "cloudflare_dns_record" "checkout" {
  zone_id = var.cloudflare_zone_id
  name    = "checkout.example.in"
  type    = "CNAME"
  content = aws_lb.checkout.dns_name
  ttl     = 1
  proxied = true
}
```

*main.tf, trimmed to the parts that matter here. The listener and target group are left out.*

The key line is `content = aws_lb.checkout.dns_name`. A Cloudflare resource reads an attribute of an AWS resource exactly the way two AWS resources would. In Cloudflare provider version 5, the DNS resource is `cloudflare_dns_record` and the target goes in `content`; a `ttl` of 1 means automatic. Older code written for version 4 uses `cloudflare_record`, so check which major version a repository pins before copying examples.

![Dependency chain from top to bottom. random_id.suffix produces a hex value like c770. aws_security_group.alb uses the suffix in its name. aws_lb.checkout, highlighted in yellow, has a dns_name known only after it is created. cloudflare_dns_record.checkout, in black, sets its content to the ALB dns_name.](../images/terraform-multiple-providers/1796031054748-337564627.png)

*Terraform builds this order from the references alone. No depends_on is needed.*

---

## 5. Running It: init, plan and apply

```bash
export AWS_PROFILE=decor-prod
export CLOUDFLARE_API_TOKEN="$(cat ~/.secrets/cf-dns-token)"
terraform init
terraform providers
```

*Credentials for both providers come from the environment. init downloads all three plugins in one go.*

```plaintext
Providers required by configuration:
.
├── provider[registry.terraform.io/hashicorp/random] ~> 3.6
├── provider[registry.terraform.io/hashicorp/aws] ~> 6.0
└── provider[registry.terraform.io/cloudflare/cloudflare] ~> 5.0
```

That is the real shape of `terraform providers` for this configuration; the order of lines can vary. After init, the lock file has three `provider` entries, one per plugin.

```bash
terraform apply
```

```plaintext
random_id.suffix: Creating...
random_id.suffix: Creation complete after 0s [id=x3A]
aws_security_group.alb: Creating...
aws_security_group.alb: Creation complete after 3s [id=sg-0a1b2c3d4e5f67890]
aws_lb.checkout: Creating...
aws_lb.checkout: Creation complete after 2m48s [id=arn:aws:elasticloadbalancing:ap-south-1:111122223333:loadbalancer/app/checkout-c770/5f1e9c2a7b3d4e60]
cloudflare_dns_record.checkout: Creating...
cloudflare_dns_record.checkout: Creation complete after 1s [id=3f9a1c7e5b2d48a6c0e1f2a3b4c5d6e7]

Apply complete! Resources: 4 added, 0 changed, 0 destroyed.
```

That output is trimmed and the IDs are made up; yours will differ. Look at the order. The Cloudflare record waited almost three minutes for the load balancer, because its content did not exist until the ALB did. If a later change replaces the ALB, the next plan shows the DNS record changing in the same run.

---

## 6. Credentials for Each Provider

Every provider authenticates separately, and every one of them is a door into production. Give each the smallest permission that works.

| Provider | Common way to authenticate | Least privilege tip |
|---|---|---|
| aws | AWS_PROFILE, CI role, assume_role | A deploy role limited to the services this stack uses |
| cloudflare | CLOUDFLARE_API_TOKEN | A token with DNS edit on one zone only, not the global API key |
| github | GITHUB_TOKEN or a GitHub App | Fine grained token for the repositories it manages |
| azurerm | az login, or ARM_CLIENT_ID with a service principal | Role assignment scoped to one resource group |
| google | gcloud auth application-default login, or a service account | Roles on one project, not the organisation |

A useful habit is to check each identity before a big apply. `aws sts get-caller-identity` confirms the AWS account, and Cloudflare offers a token verify endpoint in its API that confirms a token is active. Two quick checks take ten seconds and catch the classic mistake of a stale token from another project.

In CI, store each secret separately in the pipeline's secret store and expose it only to the job that runs Terraform. One leaked secret then opens one door, not all of them.

---

## 7. Kartik's Launch Day, Replayed

1. **Import the existing record:** add the `cloudflare_dns_record` resource and bring the live record under Terraform with an import block, so nothing is recreated.
2. **Declare the provider:** add `cloudflare/cloudflare` to `required_providers` and run `terraform init` again.
3. **Scope the token:** create a Cloudflare API token with DNS edit for the shop's zone only and store it in the CI secret store.
4. **Link the values:** set `content = aws_lb.checkout.dns_name` instead of a pasted hostname.
5. **Review one plan:** every change to the ALB now shows its DNS impact in the same pull request.

> 💡 **What changed**
> 
> In March the checkout ALB was replaced again during a migration. The plan showed the old ALB being destroyed, a new one created and the Cloudflare record updated, all in one list. The switch took the time Cloudflare needed to update the record, and nobody had to remember anything.

---

## 8. Common Myths

**✅ Pros**

- Reality: references work across providers exactly as they do inside one provider.
- Reality: one plan and one state can cover AWS, Cloudflare, GitHub and more together.
- Reality: providers that need no settings, like random, work without any provider block.
- Reality: each provider has its own version constraint and upgrades on its own schedule.

**❌ Cons**

- Myth: values cannot flow from an AWS resource into a Cloudflare resource.
- Myth: you need a separate Terraform project for every vendor you use.
- Myth: every declared provider must also have a provider block.
- Myth: all providers in a project must share one version number.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving out source for a non HashiCorp provider | init looks for hashicorp/cloudflare and fails | Always declare source in required_providers |
| Adding a provider but not running init | plan fails because the plugin is missing | Run terraform init after every provider change |
| Using the Cloudflare global API key | One leak gives full account access | Use a scoped API token per zone |
| Copying v4 examples into a v5 project | Unknown resource type or argument errors | Match examples to the pinned major version |
| Pasting a hostname instead of referencing it | DNS breaks when the resource is replaced | Reference the attribute, such as aws_lb.checkout.dns_name |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Can one configuration use several providers? | Yes, one entry each in required_providers, one plan, one graph, one state |
| How does Terraform pick a provider for a resource? | The resource type prefix matches the local name; the provider argument can override |
| How do values move between providers? | Normal references; Core orders the work from the dependency graph |
| Why must Cloudflare be in required_providers? | Without source, Terraform assumes the hashicorp namespace |
| How do you handle credentials for each provider? | Environment or CI secrets per provider, least privilege, nothing in HCL |

#### A weak answer and a strong one

> You can add more providers to the same file and Terraform will use them.

> Each provider gets an entry in required_providers with its own source and version, and a provider block if it needs settings. Terraform Core builds one graph across them, so an aws_lb dns_name can feed a cloudflare_dns_record and the record waits for the ALB. We gave each provider its own scoped credential in CI, which limited the blast radius of any single leak.

The strong answer explains how it works, gives a real cross provider reference and mentions security, which interviewers look for.

---

## 11. Try This Today

This exercise needs no cloud account and costs nothing. It uses two providers that run entirely on your machine.

```hcl
terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "random_pet" "server" {
  length = 2
}

resource "local_file" "hello" {
  filename = "${path.module}/hello.txt"
  content  = "Server name: ${random_pet.server.id}\n"
}
```

*main.tf: a value from the random provider flows into a file made by the local provider.*

- **Run:** `terraform init`, `terraform apply`, then `cat hello.txt`.
- **Look:** run `terraform providers` and open `.terraform.lock.hcl` to see two entries.
- **Experiment:** change `length` to 3 and apply again. Watch the file get replaced because its input changed.

---

## 12. Key Takeaways

- One Terraform configuration can use many providers, with one plan, one graph and one state.
- Each provider needs an entry in required_providers; non HashiCorp providers must state their source.
- The resource type prefix decides which provider manages a resource.
- References across providers work like any other reference, and Core orders the work.
- Give every provider its own least privilege credential, kept outside the code.
- Next up is **Provider Aliases**, which shows how to use two configurations of the same provider, such as two AWS regions or two accounts, in one project.
