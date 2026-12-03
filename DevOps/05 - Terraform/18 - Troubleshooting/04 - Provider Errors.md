# Provider Errors

*Terraform › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-provider-errors

Samar was the only DevOps engineer at a diagnostics company in Hyderabad that ran 140 sample collection labs. All of its AWS infrastructure, 212 resources in total, lived in one Terraform repository that nobody had touched for 14 months. On a Monday at 10 AM a partner lab needed a new IP allowed in a security group. A one line change. Samar opened a pull request, and the GitHub Actions plan job failed in 38 seconds with nine red errors, all saying `Unsupported argument`.

The repository said `version = ">= 5.0"` for the AWS provider, and the lock file was in `.gitignore`, so the fresh runner had quietly downloaded the newest 6.x provider. Samar pinned the root to `~> 5.0`. Now `terraform init` failed because a shared module wanted 6.x. Then a teammate switched runners and got `No valid credential sources found`. Three different provider errors in one morning, and the partner lab waited three hours for one IP address. This lesson is the calm version of that morning.

![Map of this topic. At the top is Provider Errors. Below it are six parts: what a provider error is, coming from the plugin or the cloud API. Version and lock errors, where init stops early. Schema errors, after a major upgrade. Credential errors, no valid sources found. API errors at apply, such as 403s and throttling. And interview questions, what they really ask.](../images/terraform-provider-errors/1796031855582-927542099.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Provider Error Really Is

> 💡 **In one line**
> 
> A provider error is any failure that comes from the provider plugin or the cloud API it calls, rather than from Terraform Core reading your HCL, and the fix almost always lives in your version constraints, lock file, credentials, provider configuration or cloud permissions.

Terraform Core reads your files, builds a graph and keeps state. It knows nothing about EC2 or S3. That knowledge sits in a separate program, the **provider**, such as `hashicorp/aws`. Core downloads it during `terraform init`, starts it as a child process and talks to it over gRPC. The provider then calls the real AWS APIs.

So when something breaks, the first question is: who complained? A message that names `provider["registry.terraform.io/hashicorp/aws"]`, says `api error`, or appears while finding provider versions is a provider problem.

---

## 2. The Four Families of Provider Errors

Every provider error Samar met that Monday belongs to one of four families. Each family shows up at a predictable command.

![The Terraform run path in two rows. First row: terraform init, where version, lock file and source address errors appear. Then terraform validate, where schema errors appear. Then terraform plan, highlighted in yellow, where credential, region and alias errors appear. Second row: terraform apply, also yellow, where 403 errors, service limits and throttling appear. Finally a clean apply with the state saved.](../images/terraform-provider-errors/1796031856504-748079560.png)

*Where each family of provider error first shows up. The earlier it appears, the cheaper it is.*

| Family | Shows up in | Typical message | First thing to check |
|---|---|---|---|
| Install and version | terraform init | no available releases match the given constraints | terraform providers and the lock file |
| Schema | terraform validate or plan | An argument named "vpc" is not expected here | The provider upgrade guide |
| Credentials and config | Start of plan | No valid credential sources found | Which identity and region the run is using |
| Cloud API | During apply, sometimes plan | api error UnauthorizedOperation | IAM policy, quotas and the request ID |

---

## 3. Install and Version Errors During init

These are the most common provider errors in CI. They happen before any infrastructure is touched.

#### Two modules want different major versions

Samar pinned the root module to `~> 5.0` while the shared network module said `~> 6.0`. Terraform needs one provider version that satisfies every constraint in the whole tree, and none exists. The output below is from Terraform 1.17 on a laptop; the module names will match your repository.

```plaintext
Initializing provider plugins...
- Finding hashicorp/aws versions matching "~> 5.0, ~> 6.0"...

Error: Failed to query available provider packages

Could not retrieve the list of available versions for provider hashicorp/aws:
no available releases match the given constraints ~> 5.0, ~> 6.0

To see which modules are currently depending on hashicorp/aws and what
versions are specified, run the following command:
    terraform providers
```

Do exactly what it says. `terraform providers` prints the constraint tree, so you can see who is asking for what.

```bash
terraform providers
```

```plaintext
Providers required by configuration:
.
├── provider[registry.terraform.io/hashicorp/aws] ~> 5.0
└── module.network
    └── provider[registry.terraform.io/hashicorp/aws] ~> 6.0
```

#### The lock file disagrees with the constraint

`.terraform.lock.hcl` records the exact version and checksums chosen last time. If you change a constraint so the locked version no longer fits, `init` refuses to guess.

```plaintext
- Reusing version 6.74.0 of hashicorp/aws from the dependency lock file

Error: Failed to query available provider packages

Could not retrieve the list of available versions for provider hashicorp/aws:
locked provider registry.terraform.io/hashicorp/aws 6.74.0 does not match
configured version constraint ~> 5.0; must use terraform init -upgrade to
allow selection of new versions
```

If you skip `init` and run `plan`, you get `Error: Inconsistent dependency lock file` with the same advice. Run `terraform init -upgrade` on purpose, review the lock file diff, and commit it.

#### The provider has no source address

A child module used `kubectl_manifest` without a `required_providers` entry. Terraform assumed the `hashicorp` namespace, which does not publish that provider.

```plaintext
- Finding latest version of hashicorp/kubectl...

Error: Failed to query available provider packages

Could not retrieve the list of available versions for provider
hashicorp/kubectl: provider registry registry.terraform.io does not have a
provider named registry.terraform.io/hashicorp/kubectl
```

The fix is to declare the real source inside that module, because every module must say where its providers come from.

```hcl
terraform {
  required_providers {
    kubectl = {
      source  = "gavinbunney/kubectl"
      version = ">= 1.14"
    }
  }
}
```

*modules/k8s/versions.tf: a full source address stops Terraform from guessing the hashicorp namespace.*

---

## 4. Schema Errors After a Major Upgrade

A provider's schema is its list of resources and arguments. Major versions remove deprecated arguments, and old code then fails validation. This is what Samar's nine errors looked like with AWS provider 6.x; it is exactly what `terraform validate` prints.

```plaintext
Error: Unsupported argument

  on main.tf line 15, in resource "aws_eip" "nat":
  15:   vpc = true

An argument named "vpc" is not expected here.

Error: Unsupported argument

  on main.tf line 21, in resource "aws_instance" "reports":
  21:   cpu_core_count  = 1

An argument named "cpu_core_count" is not expected here.
```

The upgrade guide for each major version lists the replacements. Here `vpc = true` became `domain = "vpc"`, and the CPU arguments moved into a `cpu_options` block.

```hcl
resource "aws_eip" "nat" {
  domain = "vpc"
}

resource "aws_instance" "reports" {
  ami           = "ami-0f58b397bc5c1f2e8"
  instance_type = "c6i.xlarge"

  cpu_options {
    core_count       = 2
    threads_per_core = 1
  }
}
```

*The same resources written for AWS provider 6.x. terraform validate passes on this.*

> **Note**
> 
> Schema errors are not bugs. They are the provider telling you the contract changed. Upgrade one major version at a time, in a branch, with the upgrade guide open.

---

## 5. Credential and Configuration Errors at Plan Time

The provider configures itself at the start of `plan`. If it cannot find an identity, nothing else runs. On a runner with no AWS credentials the output looks like this:

```plaintext
Error: No valid credential sources found

  with provider["registry.terraform.io/hashicorp/aws"],
  on providers.tf line 10, in provider "aws":
  10: provider "aws" {

Please see https://registry.terraform.io/providers/hashicorp/aws
for more information about providing credentials.

Error: failed to refresh cached credentials, no EC2 IMDS role found,
operation error ec2imds: GetMetadata, request canceled, context deadline exceeded
```

Read it from the bottom. The AWS SDK tried environment variables, shared config files, and finally the EC2 metadata service, and found nothing. On a GitHub hosted runner there is no metadata service, so the fix is to hand the job a role through OIDC before Terraform starts.

```yaml
name: terraform-plan

on:
  pull_request:
    branches: [main]

permissions:
  id-token: write
  contents: read

jobs:
  plan:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4

      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-terraform-plan
          aws-region: ap-south-1

      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2

      - run: terraform init -input=false -lockfile=readonly

      - run: terraform plan -input=false -no-color
```

*.github/workflows/terraform-plan.yml: id-token: write lets the job get an OIDC token, and -lockfile=readonly fails the run if the lock file would change.*

Before blaming Terraform, check who you are. `aws sts get-caller-identity` prints the account and role ARN in use. A wrong account here explains most "resource not found" surprises.

#### A missing provider alias

If a resource says `provider = aws.hyderabad_dr` but no provider block has `alias = "hyderabad_dr"`, Terraform reports `Provider configuration not present`. The same error appears when you delete an alias while state still holds resources created through it. Re-add the alias, destroy or move those resources, then remove it.

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "hyderabad_dr"
  region = "ap-south-2"
}

resource "aws_s3_bucket" "reports_dr" {
  provider = aws.hyderabad_dr
  bucket   = "acme-lab-reports-dr"
}
```

*A default provider in Mumbai and an aliased one in Hyderabad (ap-south-2) for disaster recovery.*

---

## 6. API Errors During Apply

These come from the cloud itself. The provider just passes them on, wrapped with the operation name. A role without EC2 launch permission gets something like this; the request ID and encoded message will differ:

```plaintext
Error: creating EC2 Instance: operation error EC2: RunInstances, https response
error StatusCode: 403, RequestID: 4f0c2a7e-91d3-4b1e-8a52-2c7d6e0f9b31, api
error UnauthorizedOperation: You are not authorized to perform this operation.
Encoded authorization failure message: 3dXk9...

  with aws_instance.reports,
  on main.tf line 5, in resource "aws_instance" "reports":
   5: resource "aws_instance" "reports" {
```

The part after `api error` is the real cause. Common ones you will meet:

| API error | What it means | What to do |
|---|---|---|
| AccessDenied or UnauthorizedOperation | The identity lacks a permission | Decode the message, fix the IAM policy |
| Throttling or RequestLimitExceeded | Too many calls per second | Lower -parallelism, retry later |
| VcpuLimitExceeded, LimitExceeded | Account quota reached | Request a quota increase in Service Quotas |
| InvalidAMIID.NotFound | Wrong region or deleted image | Check the region and AMI ID |
| BucketAlreadyExists | S3 names are global | Pick a unique bucket name |

```bash
aws sts decode-authorization-message --encoded-message "$ENCODED" --query DecodedMessage --output text
terraform apply -parallelism=4
```

*The first command shows which action and resource were denied. The second lowers concurrent API calls from the default of 10.*

#### Turning on provider logs

When the message is vague, ask the provider to talk. `TF_LOG_PROVIDER` logs only the plugin, and `TF_LOG_PATH` keeps the noise out of your terminal.

```bash
TF_LOG_PROVIDER=DEBUG TF_LOG_PATH=./tf-provider.log terraform plan -no-color
grep -n "HTTP Response" ./tf-provider.log | head
```

*Debug logs can contain tokens and request bodies. Never upload them as CI artifacts without checking.*

If you see `Plugin did not respond` with a Go stack trace, the provider itself crashed. Upgrade to a newer minor version, and if it still crashes, report it on the provider's GitHub with the log.

---

## 7. Samar's Monday, Replayed Properly

Here is how the same morning goes once Samar knows which family each error belongs to. The fix took 25 minutes instead of three hours.

![Decision flow for a provider error. It starts with a provider error and a red pipeline. Next, which command failed, read the first Error line, in yellow. Three branches follow. If init failed, check constraints and the lock file with terraform providers. If plan failed, check credentials and config with aws sts get-caller-identity. If apply failed, read the api error code from the cloud. All three lead to the final step: fix, then plan again, and never skip the plan.](../images/terraform-provider-errors/1796031857414-414159682.png)

*One question routes almost every provider error to the right fix.*

1. **Read the first error, not the ninth:** all nine were `Unsupported argument`, so this was a schema change from a new major version.
2. **Confirm the version:** `terraform version` on the runner showed AWS provider 6.x.
3. **Pick one major for the whole tree:** the shared module already needed 6.x, so Samar set `~> 6.0` in the root too and checked `terraform providers`.
4. **Fix the schema:** followed the upgrade guide for `aws_eip` and `aws_instance`; `terraform validate` passed.
5. **Fix identity:** added the OIDC step and `id-token: write` to the workflow.
6. **Commit the lock file:** removed it from `.gitignore` and used `-lockfile=readonly` in CI.
7. **Plan and read it:** the plan showed only the security group rule change and zero replacements, so it was safe to apply.

> 💡 **What actually fixed it**
> 
> Nothing clever. Samar stopped treating every red line as one big mystery and asked a simple question first: did init, plan or apply fail? Each answer points to a different file, and the lock file in Git makes sure next year's runner downloads the same provider as today's.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: most provider errors are version, credential or permission problems you can fix in minutes.
- Reality: the lock file belongs in Git so every machine installs the same provider build.
- Reality: a major provider upgrade is a planned change with an upgrade guide, done in a branch.
- Reality: the api error code in the message usually names the exact cause.

**❌ Cons**

- Myth: a provider error means Terraform itself is broken.
- Myth: .terraform.lock.hcl is a generated file you should ignore.
- Myth: always running the latest provider is the safest choice.
- Myth: you need TF_LOG=TRACE for every error.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Constraint like >= 5.0 with no upper bound | A fresh runner pulls a new major and breaks | Use ~> 6.0 to stay within one major |
| Ignoring the lock file in Git | Laptops and CI run different provider builds | Commit it and use -lockfile=readonly in CI |
| Running init -upgrade casually | Several providers jump versions at once | Upgrade on purpose and review the lock diff |
| Long lived access keys in CI secrets | Keys leak and never expire | Use OIDC with a short lived role |
| Fixing every error line one by one | You chase symptoms of one root cause | Group errors by family and fix the cause |

---

## 10. Interview Questions on This Topic

Troubleshooting rounds love this topic because it shows whether you have run Terraform in a real pipeline.

| Question | What a strong answer includes |
|---|---|
| Provider error vs Core error? | Core parses HCL and builds the graph; providers call cloud APIs over gRPC |
| What is .terraform.lock.hcl for? | Exact provider versions and checksums, committed to Git, changed with init -upgrade |
| How do you upgrade a major provider version? | Branch, upgrade guide, validate, plan with no unexpected replacements |
| CI says No valid credential sources found. Steps? | Check the identity chain, add OIDC role, verify with sts get-caller-identity |
| How do you debug a vague provider failure? | TF_LOG_PROVIDER with TF_LOG_PATH, read the HTTP response, decode 403s |

#### A weak answer and a strong one

> If I get a provider error I delete the .terraform folder and run init again, and if that fails I upgrade Terraform.

> First I check which command failed. Init errors are constraints or the lock file, so I run terraform providers. Plan start errors are credentials or provider config, so I check sts get-caller-identity. Apply errors come from the cloud API, so I read the api error code and decode any 403. Last year an unpinned constraint pulled AWS provider 6 into our pipeline; I pinned ~> 6.0, fixed the schema from the upgrade guide and committed the lock file.

---

## 11. Try This Today

Reproduce three provider errors on your laptop in about 20 minutes. No AWS account and no cost.

- **Version conflict:** create a folder with `hashicorp/aws` pinned to `~> 6.0` and a local module pinned to `~> 5.0`, run `terraform init`, then run `terraform providers`.
- **Lock mismatch:** fix the module, init, then change the root to `~> 5.0` and run `terraform plan` to see the inconsistent lock file error.
- **Schema error:** add `resource "aws_eip" "nat" { vpc = true }` and run `terraform validate`, then fix it with `domain = "vpc"`.
- **Credentials:** with no AWS credentials set and `AWS_EC2_METADATA_DISABLED=true`, run `terraform plan` and read the error from the bottom up.

---

## 12. Key Takeaways

- Provider errors come from the plugin or the cloud API, not from Terraform Core.
- Init errors mean constraints, lock file or source address; run terraform providers.
- Schema errors after an upgrade are fixed with the provider's upgrade guide.
- Credential errors at plan start mean the run has no identity; use OIDC in CI and check sts get-caller-identity.
- The api error code in an apply failure names the real cause.
- Next up is **Variable Errors**, which covers missing values, type mismatches, failed validation rules and tfvars surprises.
