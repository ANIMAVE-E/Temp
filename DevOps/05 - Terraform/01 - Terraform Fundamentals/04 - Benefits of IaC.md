# Benefits of IaC

*Terraform › Terraform Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-benefits-of-iac

Saanvi was the only DevOps engineer at an edtech startup in Pune that runs a results portal for coaching institutes. Over two years, staging and production had been built by hand in the AWS console. Every server, security group and load balancer rule came from someone clicking through screens, and nobody had written down which boxes they ticked.

Two days before a big result day, the team cloned four extra production servers by hand to handle the rush. On the morning itself, 1.8 lakh students tried to log in within 20 minutes. Three of the eight servers threw errors, because the new security group was missing one rule and two servers were launched from an old image. It took 40 minutes to find the difference, around 26,000 logins failed, and support got 900 angry messages. That evening the CTO asked one more question: if the Mumbai region went down, how long would it take to rebuild everything somewhere else? Nobody could answer. Saanvi guessed a week.

![Map of this topic. A black header node reads Benefits of IaC and points to six parts in a dashed box. Consistency, the same code everywhere. Drift detection, catching hand edits. Speed, clicks become minutes. Recovery and cost, rebuild and stop waste. History and review, who changed what. And interview questions, what they really ask.](../images/terraform-benefits-of-iac/1796030414566-950680847.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What IaC Actually Buys You

> 💡 **In one line**
> 
> Infrastructure as Code means your servers, networks and permissions are described in text files kept in Git, so they can be reviewed, repeated, rebuilt and checked against reality, instead of living only in someone's memory of console clicks.

You already know what IaC is. This topic is about why teams bother. The benefits are not abstract. Each one fixes a specific pain that Saanvi felt on result day, and each one has a command or a habit behind it.

| Question | Built by clicking | Built with Terraform |
|---|---|---|
| Is staging the same as production? | Nobody knows without checking every screen | Both come from the same module, so yes, except the values you chose |
| Who opened port 22 last month? | Maybe CloudTrail, if someone digs | git log shows the commit, the author and the reason |
| What will this change break? | You find out after clicking Save | terraform plan lists every create, change and destroy first |
| Can we rebuild in another region? | A week of guessing | Run the same code with a different region |
| Did someone change prod by hand? | Only when it breaks | A scheduled plan reports drift every night |

---

## 2. Consistency: One Definition, Many Environments

The result day outage came from two environments that were supposed to be the same but were not. With IaC you write the stack once as a **module**, then call it once per environment with different values. A common layout looks like this.

```plaintext
infra/
  modules/
    web/
      main.tf
      variables.tf
  envs/
    staging/
      main.tf
    prod/
      main.tf
```

Here is the heart of `modules/web/main.tf`. The security group rules live here and nowhere else, so staging and production cannot disagree about port 443.

```hcl
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_security_group" "web" {
  name   = "${var.env}-web"
  vpc_id = var.vpc_id

  ingress {
    from_port   = 443
    to_port     = 443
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
  count                  = var.instance_count
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_ids[count.index % length(var.subnet_ids)]
  vpc_security_group_ids = [aws_security_group.web.id]

  tags = {
    Name = "${var.env}-web-${count.index + 1}"
  }

  lifecycle {
    ignore_changes = [ami]
  }
}
```

*The AMI lookup finds the latest Ubuntu 24.04 image from Canonical's account. `ignore_changes = [ami]` stops a newer image from replacing running servers by surprise.*

Production then calls the module with its own sizes. Staging has the same file with `t3.small`, an instance count of 2 and its own subnets.

```hcl
provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = "results-portal"
      Environment = "prod"
      ManagedBy   = "terraform"
    }
  }
}

module "web" {
  source         = "../../modules/web"
  env            = "prod"
  vpc_id         = "vpc-0d3f5a7c9e1b24680"
  subnet_ids     = ["subnet-0a11b22c33d44e55f", "subnet-0f66e77d88c99b00a"]
  instance_type  = "t3.large"
  instance_count = 8
}
```

*`default_tags` stamps every resource with the project, environment and owner, which matters later for cost reports.*

If someone wants a new firewall rule, they add it to the module. Staging gets it first, gets tested, and production gets the identical rule on the next apply. There is no second copy to forget.

---

## 3. Speed and Repeatability

Building eight servers, a security group and the tags by hand took Saanvi most of an afternoon. With the code above it is one command, and Terraform creates independent resources in parallel, up to 10 at a time by default.

```bash
cd infra/envs/prod
terraform init
terraform apply
```

The end of a first apply looks like this; the IDs and timings on your account will differ.

```plaintext
module.web.aws_security_group.web: Creating...
module.web.aws_security_group.web: Creation complete after 3s [id=sg-0a4c1e9f2b7d63e15]
module.web.aws_instance.web[0]: Creating...
module.web.aws_instance.web[1]: Creating...
module.web.aws_instance.web[0]: Creation complete after 14s [id=i-0b8f3c2a91d4e7f60]
module.web.aws_instance.web[1]: Creation complete after 15s [id=i-07d2e5a1c3b9f8462]
...

Apply complete! Resources: 9 added, 0 changed, 0 destroyed.
```

Nine resources: one security group and eight servers. The real win is not the first run. It is that the tenth run behaves exactly like the first, whether Saanvi runs it, a teammate runs it, or a pipeline runs it at 3 AM.

---

## 4. History, Review and Audit

Once infrastructure lives in Git, every change has an author, a time and a reason. Teams usually wire it into pull requests so nobody applies straight from a laptop.

![A change flow in two rows. Top row from left to right: edit .tf files on a feature branch, open a pull request with a clear reason, then CI runs terraform plan and posts the diff, highlighted in yellow. Bottom row: a reviewer reads the plan and approves or asks questions, the change is merged to main and the pipeline runs apply, and finally the state is updated and the change is in Git history, shown in black.](../images/terraform-benefits-of-iac/1796030416284-309924844.png)

*Every production change passes through a branch, a plan and a human review.*

Weeks later, when someone asks why production changed, the answer is one command away.

```bash
git log --oneline -- infra/envs/prod/ infra/modules/web/
```

```plaintext
4f2c9e1 Raise prod web servers from 4 to 8 for result day traffic
9b07d3a Allow 443 only, remove temporary port 8080 rule
c61e8f5 Move prod web servers to t3.large after load test
2ad4b70 Add default_tags for cost reports
```

This also helps with audits. When an auditor asks how firewall changes are approved, the answer is a link to the pull request with the plan, the approver and the merge time. Nobody has to reconstruct it from memory.

---

## 5. Safety: See Changes Before They Happen, and Catch Drift

#### Plan before apply

Clicking Save in a console changes things immediately. `terraform plan` shows you what will happen first. Here Saanvi raises production servers to `t3.xlarge`.

```plaintext
  # module.web.aws_instance.web[0] will be updated in-place
  ~ resource "aws_instance" "web" {
        id                                   = "i-0b8f3c2a91d4e7f60"
      ~ instance_type                        = "t3.large" -> "t3.xlarge"
        tags                                 = {
            "Name" = "prod-web-1"
        }
        # (31 unchanged attributes hidden)
    }

Plan: 0 to add, 8 to change, 0 to destroy.
```

The `~` means an in place update and the summary says nothing will be destroyed. If the summary had said *8 to destroy*, the reviewer would stop the merge. That one line has saved many teams from deleting a database.

#### Drift detection

**Drift** is when real infrastructure no longer matches the code, usually because someone changed it in the console. A refresh only plan shows the difference without proposing any fix.

```bash
terraform plan -refresh-only
```

```plaintext
Note: Objects have changed outside of Terraform

Terraform detected the following changes made outside of Terraform since the
last "terraform apply" which may have affected this plan:

  # module.web.aws_security_group.web has changed
  ~ resource "aws_security_group" "web" {
        id                     = "sg-0a4c1e9f2b7d63e15"
      ~ ingress                = [
          + {
              + cidr_blocks      = [
                  + "0.0.0.0/0",
                ]
              + from_port        = 22
              + protocol         = "tcp"
              + to_port          = 22
                # (4 unchanged attributes hidden)
            },
            # (1 unchanged element hidden)
        ]
        name                   = "prod-web"
        # (7 unchanged attributes hidden)
    }
```

Someone opened SSH to the whole internet by hand. A normal `terraform apply` would remove that rule again, because the code is the source of truth. To get warned every night, run a plan with `-detailed-exitcode`, which exits with 0 for no changes, 1 for an error and 2 when changes exist.

```bash
#!/usr/bin/env bash
set -uo pipefail

cd envs/prod || exit 1
terraform init -input=false > /dev/null
terraform plan -detailed-exitcode -input=false -lock=false > plan.txt
status=$?

if [ "$status" -eq 2 ]; then
  echo "Drift found in prod. See plan.txt"
  exit 2
elif [ "$status" -ne 0 ]; then
  echo "Plan failed with exit code $status"
  exit 1
fi
echo "No drift in prod"
```

*A nightly CI job. Exit code 2 means drift, so the job fails and alerts the team.*

---

## 6. Disaster Recovery and Cost Control

Because the whole stack is code, a new environment is just another call to the same module. This is what finally answered the CTO's question.

![A yellow node at the top reads modules/web, one definition of the stack. It points to three white environment nodes: staging in Mumbai with 2 t3.small servers, production in Mumbai with 8 t3.large servers, and disaster recovery in Hyderabad built on demand. All three point down to a black outcome node: same rules everywhere, only sizes and regions differ.](../images/terraform-benefits-of-iac/1796030417468-114889339.png)

*One module, many environments. Disaster recovery becomes a copy of the env folder with a new region.*

For disaster recovery, Saanvi copied `envs/prod` to `envs/dr`, set the provider region to `ap-south-2` (Hyderabad), and pointed it at a VPC there. The AMI lookup finds the right Ubuntu image in each region automatically. Data still needs its own plan, such as cross region database replicas or S3 replication, because Terraform rebuilds infrastructure, not the data inside it.

Cost control comes from the same idea. Staging cost about ₹38,000 a month running all week. It only needs to exist from 9 AM to 9 PM on weekdays, which is 60 of 168 hours. A scheduled pipeline now runs `terraform destroy` every evening and `terraform apply` every morning, which saves close to 60% of that bill. The `default_tags` from earlier also make AWS Cost Explorer reports split cleanly by project and environment.

> **Note**
> 
> Destroying and recreating works well for stateless servers. Never put a database with real data in a stack that gets destroyed every night.

---

## 7. Saanvi's Result Day, Replayed

Three months later the next result day arrived. This time the whole preparation was a pull request.

1. **Change one value:** `instance_count = 8` became `instance_count = 14` in `envs/prod/main.tf`.
2. **Open a pull request:** the message said why, with a link to the traffic forecast.
3. **Read the plan:** CI posted *Plan: 6 to add, 0 to change, 0 to destroy.*
4. **Review and merge:** the CTO approved, and the pipeline applied it in about 6 minutes.
5. **Check drift first thing that morning:** the nightly job reported no drift in prod.
6. **Scale back down:** after results went out, a second pull request set the count back to 8.

Around 2.1 lakh students logged in that morning and every server behaved the same. A week later the team ran a disaster recovery drill and rebuilt the full stack in Hyderabad in 22 minutes, compared with Saanvi's guess of a week.

> 💡 **What changed**
> 
> The servers were the same type and the cloud was the same. What changed was that the infrastructure now had one written definition, every change went through a plan and a review, and reality was checked against the code every night.

---

## 8. Common Myths

**✅ Pros**

- Reality: even a two person team gains, because the code is the documentation of what exists.
- Reality: plan and review make changes safer, because a human sees the impact before it happens.
- Reality: the first module takes a few days; every environment after that takes minutes.
- Reality: IaC only stays true if console changes stop, so access and drift checks matter as much as the code.

**❌ Cons**

- Myth: IaC only pays off for big companies with hundreds of servers.
- Myth: automation means changes go live without anyone looking.
- Myth: writing Terraform is always slower than clicking in the console.
- Myth: once the code is written, the infrastructure will always match it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fixing prod in the console during an incident and never updating code | The next apply undoes the fix, or drift piles up | Make the emergency change, then raise a pull request the same day |
| Copy pasting the same resources into each env folder | Environments slowly drift apart again | Put the stack in a module and pass different values |
| Approving plans without reading the summary line | A hidden destroy deletes a database | Read the add, change and destroy counts on every plan |
| Commit messages like "fix" or "update" | The history exists but explains nothing | Write why the change was made, not only what |
| Never testing disaster recovery | The code fails on the one day it is needed | Run a rebuild drill in another region at least twice a year |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the main benefits of IaC? | Consistency, speed, Git history and review, plan before apply, drift detection, recovery |
| How does IaC keep staging and prod alike? | One module called per environment with different variable values |
| What is drift and how do you detect it? | Real infra differs from code; terraform plan -refresh-only or a nightly plan with -detailed-exitcode |
| How does IaC help disaster recovery? | Same code applied in another region; data needs separate replication |
| Can IaC save money? | Destroy non production stacks off hours, tag everything for cost reports |

#### A weak answer and a strong one

> IaC is good because it automates infrastructure and saves time.

> IaC gives one reviewed definition of our infrastructure. At my last project staging and prod both called the same Terraform module, so they could not disagree about firewall rules. Every change went through a pull request where CI posted the plan, and a nightly plan with -detailed-exitcode caught console changes. We also rebuilt the full stack in a second region in about 20 minutes during a drill.

The strong answer names concrete mechanisms, such as modules, plan in CI and drift checks, and ends with a measurable result.

---

## 11. Try This Today

You can feel these benefits in 15 minutes without a cloud account, using the free `local` provider, which manages files on your own machine. Save this as `main.tf` in an empty folder.

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "env" {
  type = string
}

resource "local_file" "config" {
  filename = "${path.module}/out/${var.env}.conf"
  content  = "env=${var.env}\nport=8080\nreplicas=2\n"
}
```

- **Repeat it:** run `terraform init`, then `terraform apply -var=env=staging` and `terraform apply -var=env=staging` again. The second run reports no changes.
- **See the plan:** change `replicas=2` to `replicas=3` and run `terraform plan -var=env=staging` to see the change before it happens.
- **Create drift:** delete `out/staging.conf` by hand, run the plan again, and watch Terraform notice the file is missing and plan to create it.
- **Clean up:** run `terraform destroy -var=env=staging`.

---

## 12. Key Takeaways

- IaC turns infrastructure into reviewed text in Git, which gives consistency, speed and a full history.
- One module called per environment keeps staging and production alike, with only the values changing.
- terraform plan shows every create, change and destroy before anything happens, so read the summary line.
- Drift is real; catch it with terraform plan -refresh-only or a nightly plan using -detailed-exitcode.
- The same code rebuilds a region for disaster recovery and lets you destroy idle environments to save money.
- Next up is **Declarative vs Imperative**, which explains why Terraform describes the end state instead of a list of steps, and why that makes reruns safe.
