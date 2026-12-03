# terraform output

*Terraform › Terraform CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-output

Aadhya was the only platform engineer at an edtech startup in Pune that ran live coding classes for about 18,000 students. The infrastructure was in Terraform, which felt modern. What happened after every `terraform apply` did not. Aadhya would open the AWS console, copy the load balancer DNS name, the RDS endpoint and the S3 bucket name, and paste them into the deploy script, the Ansible inventory and a Slack message for the backend team. Four environments, about 15 minutes each, every time something changed.

One Thursday evening, in a hurry before a big weekend batch, Aadhya pasted the staging database endpoint into the production config. The app came up, health checks passed, and 2,300 students logging in for a 7 PM class got errors for 25 minutes because their accounts did not exist in staging. The fix took two minutes. The apology email took two hours. The real lesson was that Terraform already knew every one of those values, and Aadhya had been copying them by hand from the wrong place.

![Map of this topic. At the top is terraform output. Below it are six parts: output blocks, which declare what to share. Where outputs live, inside the state file. Reading values in human, raw and JSON form. Sharing between stacks with remote state and modules. Scripts and pipelines, Aadhya's deploy job. And interview questions, what they really ask.](../images/terraform-terraform-output/1796030277160-212891217.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What terraform output Actually Is

> 💡 **In one line**
> 
> `terraform output` reads the output values of your root module from the current Terraform state and prints them, either as a readable list for people or as raw strings and JSON for scripts.

Terraform knows a lot after an apply: IDs, IP addresses, DNS names, ARNs, endpoints. Most of that sits in the state file, but the state is a large JSON document and not meant to be read by hand. An **output value** is you telling Terraform "this particular value matters, please expose it". The `terraform output` command is how you, your scripts and your pipeline read those exposed values back.

Two facts shape everything else in this lesson. First, the command only shows values you declared with `output` blocks in the root module. Second, it reads them from state. It does not call AWS, Azure or GCP, so it is fast and only needs access to the backend where state is stored.

---

## 2. Declaring Outputs: The output Block

Outputs usually live in a file called `outputs.tf`. The file name is only a convention, Terraform reads every `.tf` file in the folder. Here is what Aadhya added to the production stack.

```hcl
output "alb_dns_name" {
  description = "Public DNS name of the application load balancer"
  value       = aws_lb.app.dns_name
}

output "db_endpoint" {
  description = "RDS endpoint in host:port form"
  value       = aws_db_instance.main.endpoint
}

output "assets_bucket" {
  description = "Bucket that holds the built frontend"
  value       = aws_s3_bucket.assets.bucket
}

output "web_private_ips" {
  description = "Private IPs of the web servers"
  value       = aws_instance.web[*].private_ip
}

output "db_password" {
  description = "Master password for the app database"
  value       = random_password.db.result
  sensitive   = true
}
```

*outputs.tf: each block has a name, a value expression and an optional description.*

- **value:** any expression: a resource attribute, a splat like `aws_instance.web[*].private_ip`, a map you build, or a module output.
- **description:** shows up in documentation and module registries. Write it for the next engineer.
- **sensitive:** hides the value in plan, apply and the plain `terraform output` list. It does not encrypt anything in state.

If an output refers to something Terraform already treats as sensitive, such as `random_password.db.result` or a variable marked `sensitive = true`, and you forget `sensitive = true` on the output, plan stops with *Error: Output refers to sensitive values*. That is a guard rail, not a bug.

---

## 3. Reading Outputs: Names, Lists and Maps

After the apply, run the command with no arguments to see every root output. This is real output shape from Terraform 1.x; the values are from Aadhya's production stack.

```bash
terraform output
```

```plaintext
alb_dns_name = "learnhub-prod-alb-1849302211.ap-south-1.elb.amazonaws.com"
assets_bucket = "learnhub-prod-assets"
db_endpoint = "learnhub-prod.c9x2kq1mzt4b.ap-south-1.rds.amazonaws.com:5432"
db_password = <sensitive>
web_private_ips = [
  "10.20.1.14",
  "10.20.2.37",
]
```

Strings are shown in quotes, lists in square brackets, and the sensitive output is masked. Outputs are sorted by name, not by the order in your file. Now ask for one output by name.

```bash
terraform output db_endpoint
```

```plaintext
"learnhub-prod.c9x2kq1mzt4b.ap-south-1.rds.amazonaws.com:5432"
```

Notice the quotes. That is the human format, and it is exactly why `IP=$(terraform output app_ip)` breaks scripts: the variable ends up containing the quote characters. If you type a name that does not exist, you get *Error: Output "name" not found* along with a hint that new outputs only appear in state after `terraform apply`.

---

## 4. -raw and -json: Outputs for Scripts

Two flags turn the command into something a script can trust.

| Command | What it prints | Use it for |
|---|---|---|
| terraform output | All root outputs, sensitive ones masked | A quick look after apply |
| terraform output NAME | One value in HCL style, strings quoted | Reading one value yourself |
| terraform output -raw NAME | The plain string, no quotes, no trailing newline | Shell variables in scripts |
| terraform output -json | Every output with its type, sensitive flag and value | Tools that parse JSON |
| terraform output -json NAME | Only that value as compact JSON | Lists and maps piped into jq |
| terraform output -no-color | Same as above without colour codes | CI logs |

`-raw` works only for strings, numbers and booleans. Ask for a list with `-raw` and Terraform stops with *Unsupported value for raw output*, telling you to use `-json` for complex types. For lists, pair `-json` with `jq`.

```bash
terraform output -json web_private_ips
terraform output -json web_private_ips | jq -r '.[]'
```

```plaintext
["10.20.1.14","10.20.2.37"]
10.20.1.14
10.20.2.37
```

Here is the deploy script Aadhya wrote to replace 15 minutes of copy and paste per environment. It passed `shellcheck` cleanly.

```bash
#!/usr/bin/env bash
set -euo pipefail

cd infra/envs/prod
terraform init -input=false
terraform apply -input=false tfplan

ALB_DNS=$(terraform output -raw alb_dns_name)
DB_ENDPOINT=$(terraform output -raw db_endpoint)
BUCKET=$(terraform output -raw assets_bucket)

terraform output -json web_private_ips | jq -r '.[]' > ../../../ansible/web_hosts.txt

aws s3 sync ../../../frontend/dist "s3://${BUCKET}/" --delete
aws ssm put-parameter --name /learnhub/prod/db_endpoint --value "$DB_ENDPOINT" --type String --overwrite
curl -fsS "http://${ALB_DNS}/healthz"
```

*deploy.sh: every value comes from the same state the apply just wrote, so staging and production can never be mixed up.*

---

## 5. Where Outputs Live and When They Change

Output values are stored in the state file next to the resources. They are calculated during `terraform apply`, written to state, and read back by `terraform output`.

![Flow of an output value from top to bottom. Output blocks written in outputs.tf feed terraform apply, which evaluates every output value. The state file, highlighted in yellow, stores the outputs with the resources. terraform output, also yellow, reads state and makes no cloud calls. It then prints in one of three ways: no flag gives a readable list for humans, the raw flag gives one plain string for scripts, and the json flag gives lists and maps for jq.](../images/terraform-terraform-output/1796030285169-934305184.png)

*Outputs are written by apply and read from state, never fetched live from the cloud.*

This explains a few things beginners find confusing:

- **New output, no value:** adding an output block to the code changes nothing until an apply writes it to state. Run `terraform apply` and it appears, even if no resource changes.
- **Empty project:** with no outputs in state, Terraform prints a *No outputs found* warning instead of an error.
- **Stale values:** if someone changes a resource in the console, the output still shows the old value until a plan or apply refreshes state. The next lesson covers that in detail.
- **Workspaces:** each workspace has its own state, so `terraform output` answers for the workspace you have selected.

> 💡 **Why this saved Aadhya**
> 
> The wrong endpoint was pasted because the human was reading from the console, where staging and production look identical. A script reading `terraform output` inside `infra/envs/prod` can only ever see production state. The mistake became impossible instead of merely unlikely.

---

## 6. Sharing Outputs Between Stacks and Modules

Outputs are also how Terraform code talks to other Terraform code. Inside one configuration, a child module exposes values with its own output blocks and you read them as `module.vpc.vpc_id`. But `terraform output` only shows root outputs, so if you want a module value on the command line, re-export it.

```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name            = "learnhub-prod"
  cidr            = "10.20.0.0/16"
  azs             = ["ap-south-1a", "ap-south-1b"]
  private_subnets = ["10.20.1.0/24", "10.20.2.0/24"]
  public_subnets  = ["10.20.101.0/24", "10.20.102.0/24"]
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnet_ids" {
  value = module.vpc.private_subnets
}
```

*network stack: the module's outputs are re-exported as root outputs.*

Between separate stacks, the classic pattern is the `terraform_remote_state` data source. Aadhya's app stack reads the network stack's outputs straight from its S3 state file.

```hcl
data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "learnhub-tfstate"
    key    = "network/terraform.tfstate"
    region = "ap-south-1"
  }
}

resource "aws_instance" "api" {
  ami           = var.ami_id
  instance_type = "t3.small"
  subnet_id     = data.terraform_remote_state.network.outputs.private_subnet_ids[0]
}
```

*app stack: only root outputs of the other state are visible, under .outputs.*

![Two rows. Top row: the network stack outputs vpc_id and subnet IDs, which are saved in the S3 state file network/terraform.tfstate, highlighted in yellow. Bottom row: the app stack, also yellow, reads them with a terraform_remote_state data source, and the EC2 instance lands in the right subnet, shown as the black final outcome.](../images/terraform-terraform-output/1796030287140-376623240.png)

*One stack's outputs become another stack's inputs without anyone copying an ID.*

> **Note**
> 
> terraform_remote_state needs read access to the whole state file of the other stack, including any secrets in it. Many teams prefer to publish shared values to SSM Parameter Store or use HCP Terraform's tfe_outputs data source, so the reader sees only the outputs.

---

## 7. Sensitive Outputs: What Is Hidden and What Is Not

`sensitive = true` protects you from accidental display, not from someone who wants the value. Know exactly where it is masked.

| Where | Sensitive output shown? |
|---|---|
| terraform plan and apply summary | Masked as (sensitive value) |
| terraform output with no name | Masked, the value is replaced by the word sensitive |
| terraform output db_password | Shown in plain text |
| terraform output -raw db_password | Shown in plain text |
| terraform output -json | Shown in plain text with "sensitive": true |
| The state file itself | Stored in plain text |

So the real protection is around state: an encrypted S3 bucket with tight IAM, no state files in Git, and CI logs that never echo secret outputs. For a database password, the better pattern is to store it in AWS Secrets Manager and output only the secret's ARN.

---

## 8. Aadhya's Release, Done Properly

Three weeks after the Thursday incident, the weekend release ran like this. Nobody opened the AWS console.

1. **Plan in CI:** the pipeline runs `terraform plan -out=tfplan` for prod and a reviewer approves it.
2. **Apply:** `terraform apply tfplan` writes the new resources and the outputs to state.
3. **Read values:** `deploy.sh` reads the ALB name, DB endpoint and bucket with `-raw`, and the server IPs with `-json` and jq.
4. **Publish config:** the DB endpoint goes into SSM Parameter Store, where the app reads it at startup.
5. **Verify:** `curl -fsS` against `/healthz` on the ALB fails the pipeline if the app is not healthy.
6. **Tell people:** a Slack step posts the same values, read from outputs, for the backend team.

The four environments now take under a minute each after apply, and the wrong endpoint mistake has not happened again, because no human touches the values.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: terraform output reads state and makes no calls to the cloud provider.
- Reality: sensitive only masks display; -raw, -json and the state file show the value.
- Reality: a new output appears after the next apply, even with zero resource changes.
- Reality: only root module outputs are printed; re-export child module values.

**❌ Cons**

- Myth: terraform output fetches the latest values live from AWS.
- Myth: sensitive = true encrypts the value so nobody can read it.
- Myth: you must change a resource before a new output shows up.
- Myth: every module's outputs are listed by terraform output.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the plain format in scripts | Variables contain quote characters and URLs break | Use -raw for single values |
| Using -raw on a list | Terraform errors with Unsupported value for raw output | Use -json NAME with jq |
| Outputting secrets for convenience | Passwords end up in CI logs and terminal history | Output a Secrets Manager ARN instead |
| Running output in the wrong folder or workspace | You read staging values while deploying prod | cd into the env folder and check terraform workspace show |
| Huge outputs of whole resources | Noisy state and leaked attributes | Output only the fields others actually need |

---

## 10. Interview Questions on This Topic

Outputs come up whenever an interviewer asks how Terraform fits into a CI/CD pipeline or how stacks share data.

| Question | What a strong answer includes |
|---|---|
| What does terraform output do? | Prints root output values from state, no cloud calls |
| Difference between -raw and -json? | -raw for plain strings, numbers and bools; -json for any type, with jq |
| How are outputs used across stacks? | terraform_remote_state reads root outputs; SSM or tfe_outputs as safer options |
| Does sensitive = true protect secrets? | Masks display only; state is plain text, so secure the backend |
| Why is a new output missing? | Outputs are written on apply; run apply to record it |

#### A weak answer and a strong one

> terraform output shows the outputs of my Terraform code, like IP addresses.

> terraform output reads the root module's output values from state, so it is fast and needs only backend access. In pipelines I use -raw for single values like an ALB DNS name and -json with jq for lists. Sensitive outputs are masked in the list view, but -raw, -json and state still hold them in plain text, so I output a Secrets Manager ARN rather than a password. Moving our deploy script to outputs stopped people from pasting staging values into prod.

The strong answer explains where values come from, picks the right flag for each case, knows the limits of sensitive, and ends with a real result.

---

## 11. Try This Today

You can do this in about 15 minutes on your laptop with no cloud account, because the built in `terraform_data` resource and the local provider cost nothing.

- **Write:** a `main.tf` with a `local_file` resource, a `terraform_data` resource with `count = 2`, and outputs for a string, a list, a map and one `sensitive = true` value.
- **Apply:** run `terraform init` and `terraform apply`, and look at the Outputs section at the end.
- **Compare formats:** run `terraform output`, then `terraform output NAME`, `-raw NAME` and `-json`. Note where the sensitive value is masked and where it is not.
- **Break it:** try `-raw` on the list output and read the error, then fix it with `-json NAME | jq -r '.[]'`.
- **Add one:** add a new output, run `terraform output`, see it missing, then apply and see it appear.

---

## 12. Key Takeaways

- Output blocks decide which values a configuration exposes; terraform output prints them.
- Values come from state, written during apply, so the command is fast and makes no cloud calls.
- Use -raw for single strings in scripts and -json with jq for lists and maps.
- sensitive = true masks display only; protect the state file and avoid outputting secrets.
- Outputs connect stacks through terraform_remote_state, SSM or tfe_outputs, so nobody copies IDs by hand.
- Next up is **terraform refresh (Concept)**, which explains how Terraform updates state when real infrastructure changes outside your code, and why the standalone command is deprecated.
