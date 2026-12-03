# Terraform Architecture

*Terraform › Terraform Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-architecture

Esha joined a digital lending startup in Hyderabad as its second DevOps engineer. The loan app served about 3 lakh users, and its AWS setup was fully in Terraform: a VPC, subnets, NAT gateways, an EKS cluster and an RDS database, 31 resources in the network folder alone. On day one Esha cloned the repo, ran `terraform init` and `terraform plan`, and froze. The plan said `Plan: 31 to add, 0 to change, 0 to destroy.` Terraform wanted to build the entire network again, even though it was already running.

It took an afternoon to find out why. The state file had lived only on the laptop of Rohit, the engineer who had built everything and had left the company a month earlier. The laptop had been wiped. Without that file, Terraform had no memory of what it had created. Worse, a developer had already run `apply` once from a fresh clone, and a duplicate NAT gateway was quietly costing about ₹3,500 a month. On top of that, every CI run spent nearly three minutes inside `terraform init` downloading the AWS provider again.

Each of these problems lived in a different part of Terraform. To fix them properly, Esha had to understand how Terraform is actually built. That is this lesson.

![Map of this topic. A black header node, Terraform Architecture, points to six parts. Terraform Core: config, graph and plan. State and backends: memory kept in S3. Provider plugins: separate binaries talking over RPC. One apply, end to end: from the CLI to the cloud API. Inside .terraform: the plugin cache and the lock file. And interview questions, what they really ask.](../images/terraform-terraform-architecture/1796029914489-500818716.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Terraform Architecture Means

> 💡 **In one line**
> 
> Terraform is a small core program that reads your configuration and state, builds a dependency graph and plans changes, plus separate provider plugins that talk to each platform's API, with state stored in a backend so the team shares one memory of what exists.

The key design choice is the split. **Terraform Core**, the `terraform` binary you install, knows nothing about AWS, Azure or GitHub. It understands HCL, variables, modules, state and dependency graphs. Everything platform specific lives in **providers**, which are separate programs downloaded at `terraform init`. That is how one tool manages thousands of different services.

The third piece is **state**, the record of what Terraform built, and the **backend** that decides where that record lives. Esha's 31 to add plan was purely a state problem. Core and providers were working perfectly.

---

## 2. The Building Blocks at a Glance

| Part | What it is | Where it lives | What breaks without it |
|---|---|---|---|
| Terraform Core | The terraform CLI binary, written in Go | Installed on your laptop or CI runner | Nothing runs at all |
| Providers | Plugin binaries, one per platform | .terraform/providers after init | Core cannot reach any API |
| State | JSON record of managed resources | terraform.tfstate or a remote backend | Terraform tries to create everything again |
| Backend | Where state is stored and locked | Local disk, S3, Azure Blob, GCS, HCP Terraform | Teammates overwrite each other |
| Lock file | Pinned provider versions and hashes | .terraform.lock.hcl in Git | CI silently gets a different provider |
| Registry | Catalogue of providers and modules | registry.terraform.io | init cannot find hashicorp/aws |

---

## 3. Terraform Core: The Brain

Core does four jobs in order. It **loads** every `.tf` file in the folder as one configuration. It **builds a graph** of resources from the references between them. It **diffs** that configuration against state and real infrastructure. Then it **walks the graph**, asking providers to create, update or delete things in the right order.

![Terraform architecture from top to bottom. The .tf configuration, with resources, variables and modules, feeds Terraform Core. The backend, an S3 bucket with a lockfile, exchanges state with Core in both directions. Terraform Core, highlighted in yellow, builds the graph, diffs, plans and walks the graph. Core talks in both directions with two separate plugin processes: the AWS provider over gRPC and the Cloudflare provider. Both providers call the platform APIs, shown in black: EC2, S3 and DNS over HTTPS.](../images/terraform-terraform-architecture/1796029918050-570910172.png)

*Core never calls a cloud API itself. Providers do that, each as a separate process.*

The graph is how Terraform knows a subnet must wait for its VPC. Nobody writes the order by hand; references like `vpc_id = aws_vpc.main.id` create the edges. Here is a small network config from Esha's repo, with its S3 backend.

```hcl
terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "lendkart-tf-state-prod"
    key          = "prod/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }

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

resource "aws_vpc" "main" {
  cidr_block = "10.40.0.0/16"

  tags = {
    Name = "prod-vpc"
  }
}

resource "aws_subnet" "app" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.40.1.0/24"
  availability_zone = "ap-south-1a"
}

resource "aws_security_group" "app" {
  name   = "prod-app-sg"
  vpc_id = aws_vpc.main.id
}
```

*main.tf: the backend block tells Core where state lives; the references build the graph.*

```bash
terraform graph
```

*Prints the dependency graph in DOT format. Pipe it to `dot -Tsvg` from Graphviz to draw it.*

On Terraform 1.17 the output for this file is:

```plaintext
digraph G {
  rankdir = "RL";
  node [shape = rect, fontname = "sans-serif"];
  "aws_security_group.app" [label="aws_security_group.app"];
  "aws_subnet.app" [label="aws_subnet.app"];
  "aws_vpc.main" [label="aws_vpc.main"];
  "aws_security_group.app" -> "aws_vpc.main";
  "aws_subnet.app" -> "aws_vpc.main";
}
```

Both the subnet and the security group depend on the VPC, but not on each other. So Core creates the VPC first, then builds the subnet and security group at the same time. By default it runs up to 10 operations in parallel, which you can change with `-parallelism=N`.

---

## 4. Providers: Plugins That Speak Each API

A provider is a separate executable. When you run plan or apply, Core starts each provider as a child process and talks to it over gRPC using Terraform's plugin protocol. The provider holds the schema for every resource type, such as which `aws_instance` arguments exist and which ones force replacement, and it makes the real HTTPS calls to the platform.

Providers are named by a source address: `registry.terraform.io/hashicorp/aws`, usually shortened to `hashicorp/aws`. Run `terraform providers` to see what a folder needs.

```plaintext
Providers required by configuration:
.
└── provider[registry.terraform.io/hashicorp/aws] ~> 6.0
```

#### Inside the .terraform folder

After `init`, the binary sits in a path that encodes host, namespace, name, version and platform. This listing is from a Mac with Apple silicon.

```plaintext
.terraform/providers/registry.terraform.io/hashicorp/aws/6.74.0/darwin_arm64/
    LICENSE.txt
    terraform-provider-aws_v6.74.0_x5
```

That single AWS provider binary is over 700 MB once unpacked, which is why Esha's CI spent minutes in `init`. The `_x5` suffix is the plugin protocol major version the build reports. The lock file records the chosen version and checksums:

```hcl
provider "registry.terraform.io/hashicorp/aws" {
  version     = "6.74.0"
  constraints = "~> 6.0"
  hashes = [
    "h1:EXAMPLEHASHVALUEFORDOCUMENTATIONONLY000000=",
  ]
}
```

*.terraform.lock.hcl, trimmed. Real files list one h1 hash and several zh hashes.*

> **Note**
> 
> Because providers are separate, they release on their own schedule. A new AWS service can appear in the AWS provider in a weekly release without any change to Terraform Core.

---

## 5. State: Terraform's Memory

State maps each resource address in your code to a real object. Without it, Terraform cannot tell that `aws_vpc.main` is `vpc-0c7d2e91a4b3f5108`, so it assumes nothing exists. That is exactly what Esha saw.

```json
{
  "version": 4,
  "terraform_version": "1.17.2",
  "serial": 42,
  "lineage": "6d5c0dac-2d70-e805-3fe2-7730f06fd9e2",
  "resources": [
    {
      "mode": "managed",
      "type": "aws_vpc",
      "name": "main",
      "provider": "provider[\"registry.terraform.io/hashicorp/aws\"]",
      "instances": [
        {
          "attributes": {
            "id": "vpc-0c7d2e91a4b3f5108",
            "cidr_block": "10.40.0.0/16"
          }
        }
      ]
    }
  ]
}
```

*terraform.tfstate, heavily trimmed. Never edit it by hand.*

- **serial:** goes up by one on every write, so Terraform can spot an older copy.
- **lineage:** a unique ID set when the state is first created, so two unrelated state files are never mixed up.
- **attributes:** every value the provider returned, including secrets such as database passwords, in plain text.

Use `terraform state list` and `terraform state show ADDRESS` to read state safely instead of opening the file.

---

## 6. Backends and Locking

A **backend** decides where state is stored. The default `local` backend writes `terraform.tfstate` next to your code, which is fine for learning and dangerous for a team. Remote backends such as `s3`, `azurerm`, `gcs` and HCP Terraform keep one shared copy and **lock** it during writes.

Since Terraform 1.10 the S3 backend can lock with a small `.tflock` object in the same bucket using `use_lockfile = true`. The older DynamoDB table method is deprecated. If a teammate is mid apply when you start, you see this (trimmed):

```plaintext
Error: Error acquiring the state lock

Lock Info:
  ID:        0f3c9a52-7d1e-4b8a-9c61-2e5f8d7a4b13
  Path:      lendkart-tf-state-prod/prod/network/terraform.tfstate
  Operation: OperationTypeApply
  Who:       ci@runner-7
  Version:   1.17.2
  Created:   2026-11-18 10:42:15.123456 +0000 UTC
```

Wait for that run to finish. Use `terraform force-unlock LOCK_ID` only when you are sure the run holding it has died.

| Backend | Locking | Typical use |
|---|---|---|
| local | Lock file on one machine only | Learning and quick experiments |
| s3 | use_lockfile in the same bucket | Teams on AWS |
| azurerm | Blob lease | Teams on Azure |
| gcs | Built in lock object | Teams on Google Cloud |
| HCP Terraform (cloud block) | Managed by the service | Teams wanting runs, policies and UI |

---

## 7. One Apply, End to End

Put the pieces together and follow one `terraform apply` through the architecture.

![One terraform apply in two rows. First row, left to right: terraform apply, run by you or CI. Then lock and read state from the backend. Then build the graph, highlighted in yellow, for example the VPC before the subnet. This leads to the second row: provider calls, highlighted in yellow, up to 10 in parallel. Then write new state and release the lock. Finally in black, apply complete, where infrastructure and state agree.](../images/terraform-terraform-architecture/1796029919095-155344511.png)

*Every apply locks state, walks the graph through providers and writes state back.*

1. Core loads the configuration and the backend settings from the `terraform` block.
2. Core takes the lock and reads the latest state from the backend.
3. Core starts each provider process and asks it to refresh the real objects.
4. Core builds the graph and the diff, and shows the plan for approval.
5. Core walks the graph, and providers make the API calls, up to 10 at a time.
6. Core writes the new state to the backend and releases the lock.

---

## 8. Esha's Fix, Replayed Properly

With the architecture clear, Esha fixed each problem in the part where it lived.

1. **State:** wrote `import` blocks for all 31 existing resources and ran plan until it said `31 to import, 0 to add`. Two days of careful work, but no rebuild.
2. **Duplicate:** found the extra NAT gateway with `terraform state list`, removed it from code and destroyed it, saving the ₹3,500 a month.
3. **Backend:** added the S3 backend with `use_lockfile = true`, a versioned and encrypted bucket, then ran `terraform init -migrate-state`.
4. **Providers:** committed `.terraform.lock.hcl` and turned on a plugin cache in CI.

```bash
export TF_PLUGIN_CACHE_DIR="$HOME/.terraform.d/plugin-cache"
mkdir -p "$TF_PLUGIN_CACHE_DIR"
terraform init -input=false
```

*With a cache directory that CI restores between runs, init reuses the provider instead of downloading it again.*

```plaintext
Initializing the backend...
Do you want to copy existing state to the new backend?
  Pre-existing state was found while migrating the previous "local" backend to the
  newly configured "s3" backend. No existing state was found in the newly
  configured "s3" backend. Do you want to copy this state to the new "s3"
  backend? Enter "yes" to copy and "no" to start with an empty state.

  Enter a value: yes

Successfully configured the backend "s3"!
```

*The migrate step from the local backend to S3, trimmed.*

> 💡 **What changed**
> 
> Esha did not rewrite a single resource. The fix was knowing which part owns which job: state remembers, the backend shares and locks that memory, and providers are cached binaries pinned by the lock file. CI init dropped from about three minutes to under 20 seconds, and the next plan from a fresh clone said No changes.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: Core only plans and orders work; providers make every API call.
- Reality: state is required; Terraform does not scan your account to find what it owns.
- Reality: a remote backend with locking is the normal setup for any team of two or more.
- Reality: providers version separately from Core, so pin both.

**❌ Cons**

- Myth: Terraform Core has AWS support built in.
- Myth: state is just a cache you can delete and rebuild anytime.
- Myth: local state is fine as long as everyone is careful.
- Myth: upgrading Terraform upgrades all your providers too.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping state on one laptop | Laptop dies, Terraform forgets everything | Use a remote backend from day one |
| Committing terraform.tfstate to Git | Secrets leak and merges corrupt state | Store it in S3, GCS or Azure Blob |
| Editing state JSON by hand | Broken serial or lineage, lost resources | Use terraform state and import blocks |
| Using force-unlock on a live run | Two writers corrupt the state | Confirm the holder has really stopped |
| No lock file in Git | CI uses an untested provider version | Commit .terraform.lock.hcl |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain Terraform's architecture. | Core, providers as gRPC plugins, state, backend, registry |
| What is the job of a provider? | Resource schemas and real API calls for one platform |
| Why does Terraform need state? | Maps code addresses to real IDs, tracks metadata, speeds up plans |
| How is state locked on AWS today? | S3 backend with use_lockfile; DynamoDB locking is deprecated |
| How does Terraform order resources? | Dependency graph from references, parallel walk, default 10 |

#### A weak answer and a strong one

> Terraform reads the code and creates resources on AWS. It stores a tfstate file.

> Terraform Core reads HCL and state, builds a dependency graph and plans the diff. Providers are separate plugin processes that Core talks to over gRPC, and they make the real API calls. State maps addresses to real IDs and lives in a backend; on AWS we use S3 with use_lockfile so two applies cannot collide. I once rebuilt lost local state with import blocks for 31 resources.

---

## 11. Try This Today

Explore the architecture on your own laptop for free in about 20 minutes, using the `hashicorp/local` provider so no cloud account is needed.

- **Write:** a `main.tf` with two `local_file` resources where the second one's content uses the first one's `filename`.
- **Init and look:** run `terraform init`, then `find .terraform -maxdepth 6` and open `.terraform.lock.hcl`.
- **Graph:** run `terraform graph` and find the edge between the two files.
- **State:** apply, then run `terraform state list` and read `terraform.tfstate`. Note the serial.
- **Break it on purpose:** move the state file to another folder, run plan, and watch Terraform want to create everything again. Move it back.

---

## 12. Key Takeaways

- Terraform Core loads config, builds a dependency graph, diffs and walks it; it never calls a cloud API itself.
- Providers are separate plugin binaries that Core runs over gRPC, pinned by `.terraform.lock.hcl`.
- State maps code addresses to real IDs; lose it and Terraform wants to recreate everything.
- Backends store and lock state; on AWS use the S3 backend with `use_lockfile = true`.
- Most real Terraform pain is a state or backend problem, not a code problem.
- Next up is **Terraform vs CloudFormation**, which compares this architecture with AWS's own service managed approach and helps you choose between them.
