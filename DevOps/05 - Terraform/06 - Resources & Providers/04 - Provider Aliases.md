# Provider Aliases

*Terraform › Resources & Providers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-provider-aliases

Charvi was the platform engineer at a regional language streaming startup in Mumbai with about 3 lakh paying subscribers. Everything ran in `ap-south-1`, and the Terraform code had one simple AWS provider block. Then the team decided to serve video through CloudFront on a custom domain, `videos` on the company's site, with an HTTPS certificate from AWS Certificate Manager.

Charvi wrote the certificate and the distribution in the same file and ran `terraform apply`. The certificate was created in Mumbai, because that was the only region the provider knew. CloudFront rejected it with an `InvalidViewerCertificate` error, since CloudFront only accepts ACM certificates from `us-east-1`. The quick fix was a second Terraform folder pinned to North Virginia, a second state file, and a certificate ARN copied by hand into a tfvars file. Three months later someone recreated that certificate to add an extra domain, the copied ARN went stale, and a Friday release slipped by a day while Charvi spent three hours untangling two folders. The proper fix needed one word: `alias`.

![Map of this topic. At the top is a black header node, Provider Aliases, pointing to six parts. The core idea, one provider with two configs. Aliases in modules, passed in on purpose. Writing an alias, alias and provider. Cross account, one alias per role. The CloudFront case, a cert in us-east-1. And interview questions, what they really ask.](../images/terraform-provider-aliases/1796030958463-258248762.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Provider Alias Is

> 💡 **In one line**
> 
> A provider alias is an extra, named configuration of a provider you already use, such as a second AWS provider block for another region or account, which a resource or module selects with `provider = aws.NAME`.

In the last topic you used several *different* providers together. Aliases solve a different problem: you need the *same* provider twice, configured differently. Two AWS regions, two AWS accounts, two Kubernetes clusters, or two Azure subscriptions are the common cases.

Each provider can have one **default configuration**, the block without an `alias`, plus any number of aliased ones. Resources use the default unless told otherwise.

---

## 2. Writing an Aliased Provider

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}
```

*providers.tf: the default configuration in Mumbai and an aliased one in North Virginia.*

```hcl
resource "aws_acm_certificate" "cdn" {
  provider          = aws.us_east_1
  domain_name       = "videos.example.in"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}
```

*The provider meta argument picks the aliased configuration. The value is a bare reference, not a string.*

- **alias:** a name you choose. Use names that say what is different, like `us_east_1`, `prod` or `dns`, not `aws2`.
- **provider = aws.us_east_1:** goes on the resource or data source. It is written without quotes, as `local_name.alias`.
- **Everything else:** an aliased block takes exactly the same arguments as the default one: region, assume_role, default_tags and so on.

> **Note**
> 
> No new download is needed. An alias is a second configuration of a plugin that is already installed, so `required_providers` stays the same.

---

## 3. How Terraform Picks a Configuration

![Decision flow. A resource block, for example aws_acm_certificate, reaches a yellow question: is the provider argument set? If yes, for example aws.us_east_1, the aliased configuration with region us-east-1 is used. If no, the default configuration, the block without alias, is used. Both paths end in a black node: API calls go to that configuration's region and account.](../images/terraform-provider-aliases/1796030959781-219334999.png)

*No provider argument means the default configuration. There is no guessing beyond that.*

This is why the classic alias bug is silent, and why it hurts most in big configurations with dozens of resources. If you forget the `provider` line, Terraform does not complain. It simply uses the default configuration and builds the resource in the wrong region, which you only notice when something like CloudFront refuses it.

| What you need | Use | Why |
|---|---|---|
| A different cloud or service | Multiple providers | Different plugin, different API |
| Same provider, another account or credentials | Alias | Each alias carries its own assume_role or profile |
| Same provider, another region, many resources | Alias | One clear configuration for that region |
| One AWS resource in another region, same account | The resource's region argument in AWS provider 6.x, or an alias | Newer AWS provider versions let many resources set region directly |
| Two Kubernetes clusters | Alias on the kubernetes provider | Each alias points to its own kubeconfig context |

```hcl
resource "aws_s3_bucket" "videos_dr" {
  region = "ap-south-2"
  bucket = "streamkaro-videos-dr"
}
```

*With AWS provider 6.x, many resources accept a region argument. This disaster recovery bucket goes to Hyderabad without any alias.*

The resource level `region` is handy for one off resources in the same account. Aliases are still the tool when credentials, accounts or provider wide settings differ, and for every provider other than AWS.

---

## 4. The CloudFront Certificate, Done Properly

Here is Charvi's single configuration. The certificate and its validation use the North Virginia alias. The bucket and the distribution use the default provider.

```hcl
resource "aws_acm_certificate_validation" "cdn" {
  provider                = aws.us_east_1
  certificate_arn         = aws_acm_certificate.cdn.arn
  validation_record_fqdns = [for r in aws_route53_record.cdn_validation : r.fqdn]
}

resource "aws_s3_bucket" "videos" {
  bucket = "streamkaro-videos-prod"
}

resource "aws_cloudfront_distribution" "videos" {
  enabled = true
  aliases = ["videos.example.in"]

  origin {
    domain_name = aws_s3_bucket.videos.bucket_regional_domain_name
    origin_id   = "s3-videos"
  }

  default_cache_behavior {
    target_origin_id       = "s3-videos"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    cache_policy_id        = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.cdn.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}
```

*main.tf, trimmed. The cache policy ID is the AWS managed CachingOptimized policy. Origin access control is left out to keep the example short.*

The CloudFront distribution reads the certificate ARN straight from `aws_acm_certificate_validation`. There is no copied ARN anywhere, so if the certificate is ever replaced, the plan shows the distribution updating in the same run. The word `aliases` inside the distribution is CloudFront's list of custom domain names; it has nothing to do with provider aliases.

```bash
terraform apply
```

```plaintext
aws_acm_certificate.cdn: Creating...
aws_acm_certificate.cdn: Creation complete after 3s [id=arn:aws:acm:us-east-1:111122223333:certificate/8c1f4e2a-7b3d-4a9e-b5c6-0d2e7f9a1b34]
aws_route53_record.cdn_validation["videos.example.in"]: Creating...
aws_s3_bucket.videos: Creating...
aws_s3_bucket.videos: Creation complete after 2s [id=streamkaro-videos-prod]
aws_route53_record.cdn_validation["videos.example.in"]: Creation complete after 41s [id=Z0123456789ABCDEFGHIJ__a1b2c3d4e5f6.videos.example.in._CNAME]
aws_acm_certificate_validation.cdn: Creating...
aws_acm_certificate_validation.cdn: Creation complete after 28s [id=2026-11-30 10:42:17.511 +0000 UTC]
aws_cloudfront_distribution.videos: Creating...
aws_cloudfront_distribution.videos: Creation complete after 4m12s [id=E2QWRUHAPOMQZL]

Apply complete! Resources: 5 added, 0 changed, 0 destroyed.
```

That output is trimmed, with made up IDs, and the timings will differ for you. The proof is in the first line: the certificate ARN contains `us-east-1`, while the bucket was created by the default provider in Mumbai.

---

## 5. Passing Aliases into Modules

Modules do not inherit aliased providers automatically. A child module gets the default configuration of each provider implicitly, but an alias must be passed in on purpose.

```hcl
terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = ">= 6.0"
      configuration_aliases = [aws.us_east_1]
    }
  }
}
```

*modules/cdn/versions.tf: the module declares that it expects a second AWS configuration called aws.us_east_1.*

```hcl
module "cdn_images" {
  source = "./modules/cdn"
  domain = "images.example.in"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }
}
```

*Root module: the providers map wires the root configurations to the names the module expects.*

![Flow from top to bottom. The root module defines aws and aws.us_east_1. The module block, highlighted in yellow, passes a providers map of configurations. The child module declares configuration_aliases with aws.us_east_1. Inside the module, in black, the certificate goes to us-east-1 and the bucket goes to Mumbai.](../images/terraform-provider-aliases/1796030965794-954090899.png)

*Aliases flow down only through the providers map. Modules never define their own provider blocks.*

Inside the module, resources use `provider = aws.us_east_1` exactly as in the root. The left side of the map is the name inside the module; the right side is a configuration in the caller. That means the same module can be pointed at Virginia today and another region tomorrow without changing its code.

---

## 6. One Alias per Account

Charvi's company kept DNS in a separate shared networking account, which is a common pattern. The certificate validation records had to be written there, while everything else stayed in the media account. An alias with its own role solves it.

```hcl
provider "aws" {
  alias  = "dns"
  region = "ap-south-1"

  assume_role {
    role_arn = "arn:aws:iam::333344445555:role/route53-records-editor"
  }
}

resource "aws_route53_record" "cdn_validation" {
  provider = aws.dns
  for_each = {
    for o in aws_acm_certificate.cdn.domain_validation_options : o.domain_name => o
  }

  zone_id = var.zone_id
  name    = each.value.resource_record_name
  type    = each.value.resource_record_type
  records = [each.value.resource_record_value]
  ttl     = 60
}
```

*The dns alias assumes a narrow role in the networking account that can only edit Route 53 records.*

One plan now touches three configurations: the media account in Mumbai, the media account in North Virginia, and the networking account. Each one has the smallest role that works, and the reviewer sees all of it in one pull request.

---

## 7. Charvi's Fix, Step by Step

1. **Add the alias:** a second `provider "aws"` block with `alias = "us_east_1"` and `region = "us-east-1"`.
2. **Move the certificate in:** use `import` blocks to bring the North Virginia certificate into the main state, then delete the old folder's copy from its state with `terraform state rm`.
3. **Point it at the alias:** set `provider = aws.us_east_1` on the certificate and its validation.
4. **Replace the copied ARN:** reference `aws_acm_certificate_validation.cdn.certificate_arn` in the distribution.
5. **Plan and read it:** confirm the plan shows only the imports and no replacement of the certificate or the distribution.
6. **Retire the second folder** once the plan is clean.

> 💡 **What changed**
> 
> One folder, one state, one plan. When the team later added a second domain to the certificate, the plan showed a new certificate being created first, the distribution switching to it, and the old one being removed afterwards. Nobody copied an ARN, and the release went out on time.

---

## 8. Common Myths

**✅ Pros**

- Reality: an alias reuses the installed plugin; required_providers does not change.
- Reality: aliased configurations reach a module only through its providers map.
- Reality: a missing provider argument silently uses the default configuration.
- Reality: aliases work for any provider, including kubernetes, azurerm and google.

**❌ Cons**

- Myth: every alias is a new provider that needs another download.
- Myth: child modules automatically see every alias defined in the root.
- Myth: Terraform warns you when a resource should have used an alias.
- Myth: aliases are an AWS only feature for regions.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting provider on one resource | It lands in the default region or account | Review plans for region and account in ARNs |
| Writing provider = "aws.us_east_1" in quotes | Terraform warns that quoted references are deprecated | Write provider = aws.us_east_1 without quotes |
| Provider blocks inside reusable modules | The module becomes hard to reuse and to remove | Use configuration_aliases and a providers map |
| Vague alias names like aws2 | Nobody knows which region or account it is | Name by purpose: us_east_1, prod, dns |
| Separate folders to dodge aliases | Values get copied by hand and go stale | Keep related resources in one config with aliases |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a provider alias? | A second named configuration of the same provider, chosen with provider = local_name.alias |
| Classic AWS use case? | ACM certificate for CloudFront must be in us-east-1 while the rest stays regional |
| How do aliases reach a module? | configuration_aliases in the module, providers map in the module block |
| Alias or multiple providers? | Alias for the same provider configured differently; multiple providers for different services |
| What changed in AWS provider 6? | Many resources accept a region argument, so simple same account multi region cases need fewer aliases |

#### A weak answer and a strong one

> An alias is a nickname for a provider so you can use it twice.

> An alias is a second configuration of the same provider, for another region, account or cluster. Resources pick it with provider = aws.us_east_1, and modules get it through configuration_aliases and the providers map. I used it for a CloudFront certificate, which has to be in us-east-1, plus a dns alias assuming a role in our networking account, all in one plan instead of copying ARNs between folders.

The strong answer covers resources and modules, names the CloudFront rule that makes aliases necessary and shows a cross account setup the candidate actually ran.

---

## 11. Try This Today

This uses an AWS free tier account and only reads data, so it costs nothing.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "virginia"
  region = "us-east-1"
}

data "aws_availability_zones" "mumbai" {}

data "aws_availability_zones" "virginia" {
  provider = aws.virginia
}

output "zones" {
  value = {
    mumbai   = data.aws_availability_zones.mumbai.names
    virginia = data.aws_availability_zones.virginia.names
  }
}
```

*main.tf: two configurations of one provider, read side by side.*

- **Run:** `terraform init` and `terraform apply`, then compare the two zone lists in the output.
- **Break it:** delete the `provider` line from the virginia data source and apply again. Both lists now show Mumbai zones, with no warning.
- **Stretch:** move the two data sources into a small module and pass the alias in with a providers map.

---

## 12. Key Takeaways

- An alias is a second named configuration of the same provider, for another region, account or cluster.
- Resources choose it with provider = aws.NAME; without that line they silently use the default.
- CloudFront certificates must live in us-east-1, which makes this the classic alias use case.
- Modules receive aliases through configuration_aliases and the providers map, never automatically.
- In AWS provider 6.x, many resources accept region directly, but aliases remain the tool for different accounts and credentials.
- Next up is **Resource Dependencies**, which explains how Terraform orders creation and deletion from references, and when depends_on is really needed.
