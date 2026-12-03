# What is Terraform?

*Terraform › Terraform Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-what-is-terraform

Kartik worked as a cloud engineer at an edtech company in Pune that served about two lakh students. Production ran on AWS in the Mumbai region: 12 EC2 servers, a load balancer, a PostgreSQL database on RDS and a tangle of security groups. All of it had been built by hand in the AWS console over two years, mostly by an engineer who had since left. There was no document, only a few screenshots in an old Confluence page.

Two weeks before board exam results day, the product head asked for a staging copy of production so the team could load test the results page. Kartik spent three full days clicking through the console. On the morning of the test, the staging app could not reach the database because one inbound rule on port 5432 was missing. Two hours went into finding it. A month later the AWS bill showed four t3.large servers that someone had launched for a quick test and forgotten, about ₹22,000 burnt for nothing.

Kartik's manager said one sentence that stuck: "If you cannot rebuild it from a file, you do not really own it." That sentence is the whole reason Terraform exists, and it is where this course begins.

![Map of this topic. A black header node, What is Terraform, points to six parts. The core idea, infrastructure written as code. The workflow, init, plan, apply and destroy. How it works, core, providers and state. Terraform versus other tools such as OpenTofu, CloudFormation and Ansible. Your first .tf file, a real EC2 server. And interview questions, what they really ask.](../images/terraform-what-is-terraform/1796029480607-707311241.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Terraform Actually Is

> 💡 **In one line**
> 
> Terraform is an Infrastructure as Code tool from HashiCorp that lets you describe servers, networks, databases and other cloud resources in text files, and then creates, changes or deletes the real resources so they match those files.

You write `.tf` files in **HCL**, the HashiCorp Configuration Language. HCL reads almost like plain English: a block names the kind of thing you want, gives it a local name, and lists its settings. You say *what* should exist, not the click by click steps to create it. This style is called **declarative**.

Terraform was first released in 2014. It is a single binary that runs on your laptop or in a CI pipeline, and it talks to cloud platforms through plugins called **providers**. There are providers for AWS, Azure, Google Cloud, Kubernetes, Cloudflare, GitHub, Datadog and thousands more on the Terraform Registry. One tool, one language and one workflow cover all of them.

Two facts are worth knowing early. Since version 1.6 in 2023, Terraform is released under the Business Source License, not a classic open source licence. In response, the community created **OpenTofu**, an open source fork that stays very close to Terraform and runs under the Linux Foundation. And HashiCorp itself is now part of IBM. For daily work none of this changes the commands you type.

---

## 2. How Terraform Works Under the Hood

Terraform has three moving parts, and once you see them most of its behaviour makes sense.

- **Terraform Core:** the `terraform` binary. It reads your `.tf` files, works out which resource depends on which, compares what you want with what exists, and decides the order of changes.
- **Providers:** separate plugins downloaded by `terraform init`. The AWS provider knows how to turn `aws_instance` into calls to the EC2 API. Core never speaks to AWS directly.
- **State:** a JSON file, `terraform.tfstate` by default, that records every resource Terraform created and its real ID. Without it, Terraform would not know that `aws_instance.web` is server `i-0a1b2c3d4e5f67890`.

![How Terraform works, from top to bottom. Your .tf files hold the desired state in HCL and feed Terraform Core, highlighted in yellow, which compares and builds a plan. The state file, which records what Terraform already created, is read and written by Core in both directions. Core passes work to the provider plugin, hashicorp/aws. The provider calls the cloud API, AWS EC2, VPC, S3 and IAM. At the bottom, in black, is the real infrastructure: servers, networks and buckets.](../images/terraform-what-is-terraform/1796029481269-700716066.png)

*Core decides what to change. Providers do the talking. State remembers what was built.*

Terraform is not an agent running inside your AWS account. It only looks at reality when you run a command, and it uses the same public APIs the console uses behind its buttons, with whatever credentials you give it.

---

## 3. Your First Terraform Configuration

Here is a small but real configuration: one security group that allows web traffic and one Ubuntu 24.04 server in Mumbai. Save it as `main.tf` in an empty folder.

```hcl
terraform {
  required_version = ">= 1.9"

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

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_security_group" "web" {
  name        = "staging-web-sg"
  description = "Allow HTTP from anywhere"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "web" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.web.id]

  tags = {
    Name = "staging-web"
    Env  = "staging"
  }
}

output "web_public_ip" {
  value = aws_instance.web.public_ip
}
```

*main.tf: a provider, a data source, two resources and an output.*

| Block | What it does here |
|---|---|
| `terraform` | Pins the Terraform version and says the AWS provider must come from `hashicorp/aws`, any 6.x release |
| `provider "aws"` | Configures the provider, here the Mumbai region `ap-south-1` |
| `data "aws_ami"` | Reads something that already exists: the newest official Ubuntu 24.04 image from Canonical's account |
| `resource` | Something Terraform creates and manages. Type first (`aws_instance`), then your local name (`web`) |
| `output` | Prints a value after apply, such as the server's public IP |

Notice `aws_security_group.web.id` inside the instance. That reference tells Terraform the server depends on the security group, so it creates the group first. You never write the order yourself.

---

## 4. The Core Workflow: init, plan, apply, destroy

Almost all Terraform work follows the same loop.

![The Terraform workflow in two rows. First row, left to right: write main.tf in Git, then terraform init downloads providers, then terraform plan, highlighted in yellow, shows plus, tilde and minus changes. The plan leads to the second row: review, where a human reads the plan, then terraform apply, highlighted in yellow, calls the cloud APIs, and finally in black, state updated, where the infrastructure matches the code.](../images/terraform-what-is-terraform/1796029481977-544518298.png)

*Every change goes through a plan that a human reads before anything is touched.*

#### terraform init

```bash
terraform init
```

*Run once per folder, and again whenever you add a provider or module.*

On a Mac with Terraform 1.17 the output looks like this; the provider version you get may be newer.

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

The provider binary lands in a hidden `.terraform` folder, which you never commit. The `.terraform.lock.hcl` file you do commit, so every teammate gets the same provider version.

#### terraform plan

```bash
terraform fmt
terraform validate
terraform plan
```

*`fmt` tidies formatting, `validate` catches syntax and type errors, `plan` shows what would change.*

Here is the plan for the file above, trimmed to the important lines. IDs are examples; yours will differ.

```plaintext
data.aws_ami.ubuntu: Reading...
data.aws_ami.ubuntu: Read complete after 1s [id=ami-0f58b397bc5c1f2e8]

Terraform will perform the following actions:

  # aws_instance.web will be created
  + resource "aws_instance" "web" {
      + ami           = "ami-0f58b397bc5c1f2e8"
      + instance_type = "t3.micro"
      + public_ip     = (known after apply)
    }

  # aws_security_group.web will be created
  + resource "aws_security_group" "web" {
      + name = "staging-web-sg"
    }

Plan: 2 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + web_public_ip = (known after apply)
```

Read the symbols: `+` create, `~` update in place, `-` destroy, and `-/+` destroy and recreate. The last one deserves a second look every time, because recreating a database means losing its data.

#### terraform apply and destroy

```bash
terraform apply
terraform destroy
```

*`apply` shows the plan again and waits for you to type `yes`. `destroy` removes everything this folder manages.*

```plaintext
aws_security_group.web: Creating...
aws_security_group.web: Creation complete after 3s [id=sg-0c2e5a9f1b7d43e10]
aws_instance.web: Creating...
aws_instance.web: Creation complete after 14s [id=i-07b3d9e1c4a2f6b58]

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.

Outputs:

web_public_ip = "13.233.41.27"
```

> **Note**
> 
> Run apply a second time without changing anything and Terraform says "No changes. Your infrastructure matches the configuration." That is idempotence: the same file gives the same result no matter how many times you run it.

---

## 5. Terraform Compared With Other Tools

Terraform is not the only way to manage infrastructure. Interviewers love asking where it fits.

| Tool | Style | Clouds | Where state lives | Best at |
|---|---|---|---|---|
| Terraform | Declarative HCL | Almost any, via providers | State file, local or remote | Provisioning across many platforms |
| OpenTofu | Declarative HCL | Same providers as Terraform | State file, can be encrypted | Teams that want an open source licence |
| AWS CloudFormation | Declarative YAML or JSON | AWS only | Managed by AWS as stacks | AWS only shops |
| Azure Bicep | Declarative Bicep language | Azure only | Managed by Azure deployments | Azure only shops |
| Pulumi | Real languages: TypeScript, Python, Go | Many clouds | Pulumi Cloud or your own backend | Teams that prefer loops and classes |
| Ansible | Mostly procedural YAML tasks | Servers and many clouds | No state file | Configuring software inside servers |

A common pattern in Indian product companies is Terraform to create the servers, networks and Kubernetes clusters, and Ansible or Helm to configure what runs on them.

---

## 6. Kartik's Staging Environment, Done Properly

After the results day scare, Kartik rebuilt staging the right way. It took two weeks of evenings, but only once.

1. **Import the truth:** list every production resource and write matching `.tf` files for the VPC, subnets, security groups, load balancer, EC2 servers and RDS.
2. **Use variables:** instance sizes and counts come from `staging.tfvars` and `prod.tfvars`, so staging uses t3.micro and two servers.
3. **Keep it in Git:** every change goes through a pull request, and the plan output is pasted into the review.
4. **Write the missing rule once:** port 5432 from the app security group to the database security group now lives in code and cannot be forgotten.
5. **Build on demand:** `terraform apply -var-file=staging.tfvars` creates staging in about seven minutes.
6. **Tear it down nightly:** `terraform destroy` after each test, so no forgotten servers keep billing.

> 💡 **What changed**
> 
> AWS did not change and the console did not change. What changed is that the environment now lives in a file that anyone on the team can read, review, rerun and delete. The forgotten ₹22,000 servers cannot hide, because anything not in the code stands out in the next plan.

---

## 7. Common Myths

**✅ Pros**

- Reality: Terraform works with AWS, Azure, GCP, Kubernetes, GitHub, Cloudflare and thousands of other providers.
- Reality: HCL is small; most beginners write useful files in their first week.
- Reality: Terraform only acts when you run a command, and always shows a plan first.
- Reality: Terraform creates infrastructure; tools like Ansible configure software inside it, and teams often use both.

**❌ Cons**

- Myth: Terraform is an AWS tool.
- Myth: you must be a programmer to write Terraform.
- Myth: Terraform runs in the background and changes things on its own.
- Myth: Terraform replaces every configuration management tool.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing terraform.tfstate to Git | State can hold passwords and keys in plain text, and two people overwrite each other | Use a remote backend such as S3 with locking, covered later in this course |
| Skipping the plan | A `-/+` replace deletes a database you meant to tweak | Always read the plan, and use `plan -out` in pipelines |
| Fixing things in the console afterwards | Code and reality drift apart and the next apply undoes the fix | Change the `.tf` file and apply |
| Putting AWS keys inside provider blocks | Secrets leak through Git history | Use an AWS profile, SSO or a CI role |
| Not pinning provider versions | A new major provider release breaks a working setup | Use `version = "~> 6.0"` and commit the lock file |

---

## 9. Interview Questions on This Topic

"What is Terraform?" opens almost every DevOps interview that touches cloud work.

| Question | What a strong answer includes |
|---|---|
| What is Terraform? | Declarative IaC tool, HCL, providers, plan before apply, works across clouds |
| What is a provider? | A plugin that maps resources to a platform's API, downloaded by init and pinned in the lock file |
| What is the state file for? | Maps resources in code to real IDs, used to calculate the plan; keep it remote and private |
| Terraform vs Ansible? | Provisioning vs configuration, state file vs no state, declarative vs mostly procedural |
| Terraform vs CloudFormation? | Multi cloud vs AWS only, your own state vs AWS managed stacks |

#### A weak answer and a strong one

> Terraform is a tool to create servers on AWS using code.

> Terraform is a declarative Infrastructure as Code tool. I describe resources in HCL, init downloads providers like hashicorp/aws, plan compares my code with the state file and the real cloud, and apply makes only the needed changes. It works across AWS, Azure and Kubernetes. In my last project I moved a hand built staging setup into Terraform so we could create it in seven minutes and destroy it every night.

The strong answer names the moving parts, explains plan before apply, and ends with something real the candidate did.

---

## 10. Try This Today

You can learn the full workflow without an AWS account or any bill, using the `local` provider that writes files on your own machine.

- **Install:** on a Mac run `brew tap hashicorp/tap` then `brew install hashicorp/tap/terraform`; on Ubuntu follow the HashiCorp apt repository steps on the official install page. Check with `terraform version`.
- **Write:** create a folder with the `main.tf` below.
- **Run:** `terraform init`, `terraform plan`, `terraform apply`, then open `hello.txt`.
- **Experiment:** change the content, run plan again and spot the `-/+` symbol, then run `terraform destroy` and watch the file disappear.

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "local_file" "hello" {
  filename = "${path.module}/hello.txt"
  content  = "Hello from Terraform, built by Kartik\n"
}

output "file_path" {
  value = local_file.hello.filename
}
```

*A zero cost practice config.*

```plaintext
Plan: 1 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + file_path = "./hello.txt"
```

---

## 11. Key Takeaways

- Terraform turns infrastructure into declarative HCL files that live in Git.
- Core plans the changes, providers talk to each platform's API, and state remembers what was built.
- The daily loop is init, plan, apply, and destroy when you are done.
- Always read the plan, especially any `-/+` replace.
- Terraform provisions infrastructure; tools like Ansible configure what runs on it.
- Next up is **Why Terraform?**, which looks at the real problems that push teams from console clicks and scripts to Terraform.
