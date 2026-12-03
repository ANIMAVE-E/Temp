# provider

*Terraform › Meta Arguments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-provider

Aadhya was the platform engineer at an edtech startup in Hyderabad that streamed recorded lectures to about 18,000 engineering students. Everything lived in the Mumbai region, `ap-south-1`, and the Terraform code had exactly one provider block. When the team moved videos behind CloudFront with a custom domain, Aadhya wrote an ACM certificate resource, pointed the distribution at it and ran apply. CloudFront rejected it with `InvalidViewerCertificate`. The certificate had been created in Mumbai, and CloudFront only accepts certificates from `us-east-1`.

The launch was due that evening, so a teammate clicked a certificate together in the console in N. Virginia and pasted its ARN into a variable. It worked, and everyone forgot about it. Eleven months later someone cleaned up "unused" DNS records in Route 53, including the CNAME that ACM needed to renew that certificate. Renewal failed quietly, the certificate expired on the morning of a semester exam, and students stared at browser security warnings for almost two hours.

Terraform could have managed that certificate in the right region all along, in the same code, with one line. That line is the `provider` meta-argument.

![Map of this topic. At the top is provider. Below it are six parts: what it does, pick one configuration. Aliased configurations, for regions and accounts. Default selection, with no alias and no argument. Passing to modules, using the providers map. Errors and limits, what Terraform refuses. And interview questions, what they really ask.](../images/terraform-provider/1796031482014-411500906.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the provider Meta-Argument Actually Is

> 💡 **In one line**
> 
> The `provider` meta-argument tells Terraform which provider configuration a single resource or data source must use, by naming an aliased configuration such as `aws.us_east_1` instead of the default one.

You already know `provider` blocks: they configure a plugin, for example which AWS region and credentials to use. A **provider configuration** is one such block. You can write several blocks for the same provider, each with a different region or account, as long as every extra one has an `alias`.

The `provider` meta-argument lives inside a `resource` or `data` block and picks one of those configurations. Like `count` and `depends_on`, it is read by Terraform itself. The AWS plugin never sees it; Terraform simply routes that resource's API calls through the chosen configuration.

- **Value:** a bare reference in the form `<provider name>.<alias>`, like `aws.us_east_1`. No quotes.
- **Where:** any `resource` or `data` block. Modules use a different argument, `providers`, with an s.
- **When you need it:** two regions, two accounts, or two sets of settings for the same provider in one configuration.

---

## 2. How Terraform Picks a Provider by Default

Most resources never mention a provider, and they still work. Terraform takes the first word of the resource type, so `aws_s3_bucket` belongs to the provider with local name `aws`, and then uses the **default configuration**: the `provider "aws"` block that has no alias. If you write no provider block at all, Terraform uses an empty default configuration, and the AWS provider falls back to environment variables like `AWS_REGION`.

![How Terraform picks a provider configuration, from top to bottom. In black, resource aws_acm_certificate, Terraform reads the block. In yellow, a check at plan time: is the provider argument set? If yes, it uses aws.us_east_1, the aliased configuration, and API calls go to us-east-1 in N. Virginia, shown in black. If no, it uses the default aws configuration, the block without alias, and API calls go to ap-south-1 in Mumbai, shown in black.](../images/terraform-provider/1796031483646-260494531.png)

*One resource, one configuration. The provider argument is the switch.*

This is exactly what bit Aadhya. The certificate block had no `provider` argument, so it went to the default configuration, which pointed at Mumbai. Terraform did what it was told.

---

## 3. Declaring Aliased Configurations

Here is the provider setup Aadhya ended up with. One default for Mumbai, one alias for N. Virginia and one for a disaster recovery copy in Hyderabad, `ap-south-2`, which is an opt in region and had to be enabled for the account first.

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
  alias  = "us_east_1"
  region = "us-east-1"
}

provider "aws" {
  alias  = "hyderabad"
  region = "ap-south-2"
}

provider "aws" {
  alias  = "audit"
  region = "ap-south-1"

  assume_role {
    role_arn     = "arn:aws:iam::222233334444:role/terraform-audit"
    session_name = "terraform"
  }
}
```

*providers.tf. The block without alias is the default. Every other block for the same provider must have a unique alias.*

- **alias:** a name you choose. Use names that say why the configuration exists, like `us_east_1` or `audit`, not `aws2`.
- **region:** the main reason for extra configurations. Each one is a separate client talking to a separate regional endpoint.
- **assume_role:** the second reason. The `audit` configuration assumes a role in another AWS account, so one apply can create resources in two accounts.

Declaring an alias does nothing on its own. No resource uses it until you point one at it.

---

## 4. Pointing Resources and Data Sources at a Configuration

Now the certificate goes to N. Virginia, its DNS validation records go to Route 53 through the default configuration, and the validation waits in N. Virginia again because it checks the same certificate.

```hcl
resource "aws_acm_certificate" "cdn" {
  provider          = aws.us_east_1
  domain_name       = "videos.example.in"
  validation_method = "DNS"
}

resource "aws_route53_record" "cdn_validation" {
  for_each = {
    for o in aws_acm_certificate.cdn.domain_validation_options : o.domain_name => o
  }

  zone_id = var.zone_id
  name    = each.value.resource_record_name
  type    = each.value.resource_record_type
  records = [each.value.resource_record_value]
  ttl     = 300
}

resource "aws_acm_certificate_validation" "cdn" {
  provider                = aws.us_east_1
  certificate_arn         = aws_acm_certificate.cdn.arn
  validation_record_fqdns = [for r in aws_route53_record.cdn_validation : r.fqdn]
}

data "aws_availability_zones" "dr" {
  provider = aws.hyderabad
  state    = "available"
}

output "cdn_certificate_arn" {
  value = aws_acm_certificate_validation.cdn.certificate_arn
}
```

*cert.tf. The certificate and its validation use the alias; the DNS records stay on the default.*

The data source shows that `provider` works on reads too. Without it, `aws_availability_zones` would list Mumbai zones, not Hyderabad ones. The distribution itself then uses the validated ARN:

```hcl
resource "aws_cloudfront_distribution" "videos" {
  enabled = true
  aliases = ["videos.example.in"]

  origin {
    domain_name = aws_s3_bucket.videos.bucket_regional_domain_name
    origin_id   = "videos-s3"
  }

  default_cache_behavior {
    target_origin_id       = "videos-s3"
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

*cdn.tf. CloudFront is a global service, so the default configuration is fine here. The cache policy ID is the AWS managed CachingOptimized policy.*

After apply, two quick checks prove each object landed where you meant. The ARN carries the region, and the state file records the configuration for every resource. Outputs below are trimmed, and your IDs will differ.

```bash
terraform output -raw cdn_certificate_arn
terraform state pull | jq -r '.resources[] | select(.mode == "managed") | "\(.type).\(.name)  \(.provider)"'
```

```plaintext
arn:aws:acm:us-east-1:111122223333:certificate/4f1c2a9e-7b3d-4c8e-9a61-2d5e8f0b7c34
aws_acm_certificate.cdn  provider["registry.terraform.io/hashicorp/aws"].us_east_1
aws_acm_certificate_validation.cdn  provider["registry.terraform.io/hashicorp/aws"].us_east_1
aws_cloudfront_distribution.videos  provider["registry.terraform.io/hashicorp/aws"]
aws_route53_record.cdn_validation  provider["registry.terraform.io/hashicorp/aws"]
aws_s3_bucket.videos  provider["registry.terraform.io/hashicorp/aws"]
```

---

## 5. Passing Configurations to Modules

Modules do not take `provider`. They take `providers`, a map from the names the child module expects to configurations in the caller. The default configuration is inherited automatically. Aliased ones are never inherited; you must pass them on purpose.

```hcl
module "cdn" {
  source      = "./modules/cdn"
  domain_name = "videos.example.in"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }
}

module "videos_dr" {
  source = "./modules/bucket"
  name   = "videos-dr"

  providers = {
    aws = aws.hyderabad
  }
}
```

*Root module. The second call makes the whole bucket module run in Hyderabad by handing it the alias as its default.*

The child module declares which extra configurations it needs with `configuration_aliases`, and never writes provider blocks of its own:

```hcl
terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      configuration_aliases = [aws.us_east_1]
    }
  }
}

variable "domain_name" {
  type = string
}

resource "aws_acm_certificate" "this" {
  provider          = aws.us_east_1
  domain_name       = var.domain_name
  validation_method = "DNS"
}

resource "aws_s3_bucket" "origin" {
  bucket_prefix = "cdn-origin-"
}
```

*modules/cdn/main.tf. The module says: give me a default aws and one called aws.us_east_1.*

![How configurations flow into a module, from top to bottom. In black, the root module with the default aws configuration and aws.us_east_1. In yellow, the module cdn block with its providers map. Then the child module, which declares configuration_aliases. The child creates two resources: the ACM certificate through aws.us_east_1 in Virginia, and the S3 origin bucket through the default aws configuration in Mumbai.](../images/terraform-provider/1796031484792-99057578.png)

*The root owns the provider blocks. Modules only receive them.*

---

## 6. Errors and Limits You Will Hit

If a resource names an alias that does not exist, `terraform validate` stops with this message on Terraform 1.x. The wording talks about removal because the same check guards resources already in state:

```plaintext
Error: Provider configuration not present

To work with aws_acm_certificate.cdn its original provider configuration at
provider["registry.terraform.io/hashicorp/aws"].virginia is required, but it
has been removed. This occurs when a provider configuration is removed while
objects created by that provider still exist in the state. Re-add the
provider configuration to destroy aws_acm_certificate.cdn, after which you
can remove the provider configuration again.
```

If the module call forgets an alias the child declared, plan fails before anything happens:

```plaintext
Error: Missing required provider configuration

  on main.tf line 19:
  19: module "cdn" {

The child module requires an additional configuration for provider
hashicorp/aws, with the local name "aws.us_east_1".
```

| You try to | What Terraform does | Use instead |
|---|---|---|
| provider = "aws.us_east_1" in quotes | Warning: Quoted references are deprecated | provider = aws.us_east_1 |
| provider = var.region_alias | Fails, the value must be a static reference | Separate resource or module blocks per region |
| Delete a provider block while its resources exist | Provider configuration not present | Destroy or move those resources first |
| provider = aws.x on a module block | Not valid on modules | providers = { aws = aws.x } |
| Change the alias on a live resource | The real object stays where it is | Plan carefully; an alias change never moves objects between regions |

> **Note**
> 
> Because the reference must be static, you cannot loop one resource block across regions with `for_each`. The usual pattern is one module call per region, each with its own `providers` map.

---

## 7. Aadhya's Certificate, Done Properly

After the exam morning, Aadhya brought the certificate back into code in one afternoon without breaking the live site.

1. **Add the alias:** a `provider "aws"` block with `alias = "us_east_1"` and `region = "us-east-1"`.
2. **Write the certificate** with `provider = aws.us_east_1` and DNS validation records managed by Terraform.
3. **Validate in the right region:** `aws_acm_certificate_validation` also gets `provider = aws.us_east_1`.
4. **Switch the distribution:** point `viewer_certificate` at the validated ARN and read the plan, which shows an in place update.
5. **Check the result:** the output ARN contains `us-east-1`, and `terraform state pull` shows the alias.
6. **Retire the console certificate** once CloudFront serves the new one.

> 💡 **What changed**
> 
> The validation CNAME now lives in Terraform next to the certificate. Nobody can delete it in a cleanup without a pull request showing that ACM depends on it, so automatic renewal keeps working. The fix was not a new tool, just routing one resource to the region AWS requires.

The same pattern later carried the disaster recovery bucket to Hyderabad through `providers = { aws = aws.hyderabad }`, with zero copy pasted modules.

---

## 8. Common Myths

**✅ Pros**

- Reality: one configuration can manage many regions and accounts through aliases.
- Reality: data sources accept the provider argument too.
- Reality: the default configuration flows into modules automatically, aliases do not.
- Reality: the value is a static reference, so no variables or conditions.

**❌ Cons**

- Myth: you need a separate Terraform folder for every AWS region.
- Myth: provider works only on resources, not on data blocks.
- Myth: modules automatically see every provider block in the root.
- Myth: you can choose the provider with a variable at plan time.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| ACM certificate for CloudFront on the default Mumbai provider | CloudFront rejects it with InvalidViewerCertificate | Use provider = aws.us_east_1 |
| Provider blocks inside reusable modules | The module cannot use count or for_each, and removing it breaks destroy | Keep provider blocks in the root, use configuration_aliases |
| Forgetting provider on the validation resource | It looks for the certificate in the wrong region | Give every related resource the same alias |
| Removing an alias before its resources | Provider configuration not present | Destroy or move resources first, then remove the block |
| Vague alias names like aws2 | Nobody knows which region or account it is | Name by purpose: us_east_1, audit, hyderabad |

---

## 10. Interview Questions on This Topic

Multi region questions are common in Terraform rounds, and this meta-argument is the answer to most of them.

| Question | What a strong answer includes |
|---|---|
| How do you create resources in two regions in one configuration? | Aliased provider blocks plus provider = aws.alias on the resources |
| How does a module get a non default provider? | providers map on the module call, configuration_aliases in the child |
| Why must a CloudFront certificate use an alias? | CloudFront only accepts ACM certificates from us-east-1 |
| Can the provider argument use a variable? | No, it must be a static reference known before evaluation |
| What if you delete a provider block too early? | Provider configuration not present, because state still needs it to destroy |

#### A weak answer and a strong one

> The provider meta-argument sets which provider a resource uses, like AWS or Azure.

> The provider meta-argument picks a configuration, not a plugin. I declare aliased aws blocks, one per region or assumed role, and set provider = aws.us_east_1 on resources that must live elsewhere, like ACM certificates for CloudFront. Modules get aliases through the providers map and declare configuration_aliases. The reference is static, so for many regions I call the module once per region.

The strong answer separates plugin from configuration, gives a real reason to use an alias and knows the static reference limit.

---

## 11. Try This Today

This uses only S3 buckets, which cost nothing while empty, on an AWS free tier account.

- **Step 1:** write a default `aws` provider for `ap-south-1` and an alias `virginia` for `us-east-1`.
- **Step 2:** create two `aws_s3_bucket` resources with `bucket_prefix`, one with `provider = aws.virginia`.
- **Step 3:** apply, then run `terraform state pull | jq -r '.resources[].provider'` and check that one line ends in `.virginia`.
- **Step 4:** change the alias to a name you never declared, run `terraform validate` and read the error.
- **Step 5:** fix it and run `terraform destroy` so nothing is left behind.

---

## 12. Key Takeaways

- A provider block configures a plugin; the provider meta-argument picks which configuration one resource or data source uses.
- The block without alias is the default, and every extra block needs a unique alias.
- Aliases solve multi region and multi account work, like ACM certificates in us-east-1 for CloudFront.
- Modules take a providers map and declare configuration_aliases; only the default is inherited.
- The reference is static, and a provider block must outlive the resources that use it.
- Next up is **lifecycle**, which lets you change how Terraform creates, replaces and destroys a resource, from refusing deletes to ignoring drift.
