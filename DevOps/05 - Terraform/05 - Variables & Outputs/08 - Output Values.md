# Output Values

*Terraform › Variables & Outputs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-output-values

Esha was the only cloud engineer at a test prep startup in Pune with about 3 lakh students. Esha had built the platform in Terraform: a VPC, two private subnets, an Application Load Balancer and a PostgreSQL database on Amazon RDS. The app team deployed their API on ECS with a separate pipeline, and that pipeline needed four values from Esha's work: the VPC ID, the subnet IDs, the load balancer address and the database endpoint.

So every week the same Slack messages arrived. "Can you send the prod DB endpoint?" "Which subnets should staging use?" Esha would open the AWS console, copy an ID and paste it into the chat. It happened about 15 times a week. Then one Sunday, during a national mock test with 18,000 students online, a developer used an endpoint pasted months earlier. It was the staging database. For 25 minutes, answers were saved to the wrong place, and reconciling the scores took two people most of Monday.

The real problem was not carelessness. Terraform already knew every one of those values, and it knew the correct ones. Nobody had asked Terraform to hand them over. That is exactly what output values do.

![Map of this topic. A black header node, Output Values, points to six parts. The core idea, print values after apply. Sensitive outputs, hidden but not encrypted. The output block, with value, description and sensitive. Sharing between stacks, using remote state and modules. Reading outputs with the -raw and -json flags. And interview questions, what they really ask.](../images/terraform-output-values/1796030708326-72426278.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Output Values Are

> 💡 **In one line**
> 
> An output value is a named value that a Terraform module exposes after it runs, such as a VPC ID or a load balancer DNS name, so that people, scripts, parent modules and other Terraform stacks can use it without copying it by hand.

If input variables are the parameters of a function, outputs are its return values. You declare them with an `output` block. When `terraform apply` finishes, Terraform prints every root module output at the end of the run and saves it in the state file. Later you can read them any time with `terraform output`, without touching the cloud at all.

Outputs do not create or change infrastructure. Adding or changing one never adds a resource to your plan. They are a read side feature: a clean, documented way to say "these are the values other people will need from this code".

---

## 2. Anatomy of an Output Block

Most teams keep outputs in a file called `outputs.tf`. Terraform does not care about the file name, but everyone looks there first. Here is the file Esha wrote for the platform stack.

```hcl
output "vpc_id" {
  description = "ID of the main VPC"
  value       = aws_vpc.main.id
}

output "private_subnet_ids" {
  description = "Private subnet IDs for app servers"
  value       = aws_subnet.private[*].id
}

output "alb_dns_name" {
  description = "Public DNS name of the load balancer"
  value       = aws_lb.web.dns_name
}

output "db_endpoint" {
  description = "RDS endpoint as host:port"
  value       = aws_db_instance.main.endpoint
}
```

*outputs.tf in the platform stack. The splat expression `[*].id` turns two subnets into a list of two IDs.*

The label after `output` is the name people will use, so pick names that read well from outside: `db_endpoint`, not `x` or `rds1`. The `value` can be any expression: a resource attribute, a list, a map, a string built with interpolation, or a call to a function like `join()`.

| Argument | What it does | Example |
|---|---|---|
| value (required) | The expression whose result is exposed | aws_lb.web.dns_name |
| description | Explains the output to users and in module docs | "RDS endpoint as host:port" |
| sensitive | Hides the value in plan and apply output | sensitive = true |
| depends_on | Adds an explicit dependency that the value expression does not show | depends_on = [aws_route.nat] |
| precondition | A check that must pass before the output is saved | condition = length(...) >= 2 |
| ephemeral | Terraform 1.10 and later, child modules only: pass a value without saving it to state | ephemeral = true |

A precondition is handy when an output only makes sense if something else is true. If the check fails, the apply reports an error with your message instead of quietly saving a value nobody can use.

```hcl
output "app_url" {
  description = "Base URL for smoke tests"
  value       = "http://${aws_lb.web.dns_name}"

  precondition {
    condition     = length(aws_subnet.private) >= 2
    error_message = "The load balancer needs at least two subnets."
  }
}
```

---

## 3. Where Outputs Go

Outputs behave differently depending on which module declares them, and this trips up a lot of beginners.

![Flow of output values from top to bottom. Resources such as aws_lb and aws_db_instance, and child module outputs such as module.network.vpc_id, both feed the root output blocks in outputs.tf, highlighted in yellow. Root outputs are saved in the state file. From the state file they go two ways: to the terraform output command with its -raw and -json flags, and to other stacks through terraform_remote_state. The terraform output command feeds the CI pipeline, which runs smoke tests and deploys, shown in black.](../images/terraform-output-values/1796030710797-173608545.png)

*Only root module outputs reach the state file, the CLI and other stacks.*

- **Root module outputs:** the ones in the folder where you run `terraform apply`. They are printed after apply, saved in state and readable with `terraform output`.
- **Child module outputs:** the way a module returns values to whoever called it. The caller reads them as `module.<name>.<output>`. They are not printed on their own and the CLI cannot read them directly.

So if you want a child module's value on the command line, you pass it up with a root output of your own.

```hcl
module "network" {
  source   = "./modules/network"
  vpc_cidr = "10.30.0.0/16"
}

output "network_private_subnet_ids" {
  description = "Private subnets from the network module"
  value       = module.network.private_subnet_ids
}
```

*In the root module. The network module must declare an output called `private_subnet_ids` for this to work.*

> **Note**
> 
> A module without outputs is a black box. If you write a module and forget outputs, the caller cannot attach anything to the resources it created. A good module returns at least the IDs and ARNs of its main resources.

---

## 4. Reading Outputs From the CLI

After the first apply, the end of the run looks like this. This output is from Terraform 1.x on Esha's platform stack; your IDs will differ. Outputs are sorted by name.

```plaintext
Apply complete! Resources: 9 added, 0 changed, 0 destroyed.

Outputs:

alb_dns_name = "examprep-prod-alb-1384920571.ap-south-1.elb.amazonaws.com"
db_endpoint = "examprep-prod-db.c7kq2mx9ab1d.ap-south-1.rds.amazonaws.com:5432"
private_subnet_ids = [
  "subnet-0a1b2c3d4e5f60718",
  "subnet-0f1e2d3c4b5a69788",
]
vpc_id = "vpc-0c2f9a7d81e4b3a56"
```

Three forms of the `terraform output` command cover nearly every use.

```bash
terraform output
terraform output -raw alb_dns_name
terraform output -json private_subnet_ids
```

*No arguments lists everything. `-raw` prints a plain string with no quotes. `-json` prints machine readable JSON.*

```plaintext
alb_dns_name = "examprep-prod-alb-1384920571.ap-south-1.elb.amazonaws.com"
db_endpoint = "examprep-prod-db.c7kq2mx9ab1d.ap-south-1.rds.amazonaws.com:5432"
private_subnet_ids = [
  "subnet-0a1b2c3d4e5f60718",
  "subnet-0f1e2d3c4b5a69788",
]
vpc_id = "vpc-0c2f9a7d81e4b3a56"
examprep-prod-alb-1384920571.ap-south-1.elb.amazonaws.com["subnet-0a1b2c3d4e5f60718","subnet-0f1e2d3c4b5a69788"]
```

Look at the last line. `-raw` does not add a newline at the end, so the next command's output starts on the same line. That is exactly what you want inside `$(...)` in a script. Also, `-raw` only works for strings, numbers and booleans. Try it on a list and Terraform refuses.

```plaintext
Error: Unsupported value for raw output

The -raw option only supports strings, numbers, and boolean values, but
output value "private_subnet_ids" is tuple.

Use the -json option for machine-readable representations of output values
that have complex types.
```

Here is the script Esha added to the app team's pipeline. It reads values straight from Terraform, so nobody pastes anything.

```bash
#!/usr/bin/env bash
set -euo pipefail

cd infra/prod
APP_URL=$(terraform output -raw app_url)
SUBNETS=$(terraform output -json private_subnet_ids | jq -r 'join(",")')

echo "Smoke testing ${APP_URL}/health"
curl --fail --silent --show-error --max-time 10 "${APP_URL}/health"
echo
echo "Deploying into subnets: ${SUBNETS}"
```

*smoke.sh. The runner needs read access to the state backend, which `terraform init` sets up.*

---

## 5. Sensitive Outputs and the State File

Esha also needed to hand the database password to the app's secret store. If a root output's value comes from something marked sensitive, such as `random_password.db.result` or a sensitive variable, Terraform stops you unless you say you mean it.

```plaintext
Error: Output refers to sensitive values

  on outputs.tf line 21:
  21: output "db_password" {

To reduce the risk of accidentally exporting sensitive data that was
intended to be only internal, Terraform requires that any root module
output containing sensitive data be explicitly marked as sensitive, to
confirm your intent.
```

```hcl
output "db_password" {
  description = "Master password for the app database"
  value       = random_password.db.result
  sensitive   = true
}
```

Now `terraform apply` and plain `terraform output` show `db_password = <sensitive>`. But here is the part many engineers miss. In a local test with Terraform 1.x, both of these print the real password:

```bash
terraform output db_password
terraform output -json | jq '.db_password'
```

```plaintext
"Xk29fLq8vRt3Wm7pZa1cNe0d"
{
  "sensitive": true,
  "type": "string",
  "value": "Xk29fLq8vRt3Wm7pZa1cNe0d"
}
```

> 💡 **Hidden is not encrypted**
> 
> `sensitive = true` only stops the value from appearing in normal plan and apply output and logs. The value is stored in plain text in the state file, and anyone who can read the state or run `terraform output` with a name can see it. Protect the state backend with encryption and tight IAM, and prefer a secrets manager for real secrets.

---

## 6. Sharing Outputs Between Stacks

Large teams split Terraform into several stacks with separate state files: platform, data, apps. Outputs are the contract between them. The app stack can read the platform stack's root outputs using the `terraform_remote_state` data source.

![Two rows. Top row from left to right: the platform stack runs terraform apply, its root outputs such as subnets and the DB host are highlighted in yellow, and they are saved in the S3 backend as the platform state. An arrow goes down to the bottom row. Bottom row from left to right: the app stack uses a remote state data source, highlighted in yellow, reads the private_subnet_ids output, and the ECS service, shown in black, lands in the right subnets.](../images/terraform-output-values/1796030714094-652771783.png)

*One stack writes outputs into its state. Another stack reads them. No copy and paste in between.*

```hcl
data "terraform_remote_state" "platform" {
  backend = "s3"

  config = {
    bucket = "examprep-tfstate"
    key    = "prod/platform/terraform.tfstate"
    region = "ap-south-1"
  }
}

resource "aws_ecs_service" "api" {
  name            = "examprep-api"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.api.arn
  desired_count   = 3
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = data.terraform_remote_state.platform.outputs.private_subnet_ids
    security_groups = [aws_security_group.api.id]
  }
}
```

*In the app stack. Only root outputs of the platform stack appear under `.outputs`.*

| Way to share | How it works | Good for |
|---|---|---|
| terraform output in scripts | CI reads values with -raw or -json | Smoke tests, deploy scripts, Ansible inventories |
| Module outputs | Child module returns values to its caller | Wiring modules together inside one stack |
| terraform_remote_state | One stack reads another stack's root outputs | Small teams with trusted, shared state access |
| Publish to SSM Parameter Store | Write the value with aws_ssm_parameter, read it with a data source | Many teams, where reading the whole state is too much access |

One caution with `terraform_remote_state`: the reader needs permission to read the whole state snapshot, which can include sensitive values. That is why larger organisations often publish selected values to SSM Parameter Store instead.

---

## 7. Esha's Pipeline, Fixed Properly

Here is what Esha changed over two afternoons.

1. **Write outputs.tf** in the platform stack with clear names and a description for every output.
2. **Run terraform apply** once. The plan showed only *Changes to Outputs* and no resource changes, so it was safe in the middle of the week.
3. **Mark db_password sensitive** and move the app to read it from AWS Secrets Manager instead of from the output.
4. **Switch the app stack** to `terraform_remote_state` so subnet and VPC IDs come from the platform state.
5. **Add smoke.sh** to the deploy job so the load balancer URL always comes from `terraform output -raw app_url`.
6. **Lock down the S3 state bucket** with encryption and read access only for the two CI roles.

The Slack requests dropped from 15 a week to zero. Three months later the load balancer was recreated during a migration, and its DNS name changed. Nobody noticed, because the next deploy read the new name from the output automatically. The staging endpoint mistake could not happen again, since no human typed an endpoint anywhere.

---

## 8. Common Myths

**✅ Pros**

- Reality: adding an output changes no infrastructure; the plan shows only Changes to Outputs.
- Reality: sensitive values still sit in plain text in state, so the backend must be protected.
- Reality: terraform output reads saved values from state and never queries the cloud provider APIs.
- Reality: child module outputs are part of the module's interface, as important as its variables.

**❌ Cons**

- Myth: changing outputs is risky because Terraform will touch resources.
- Myth: sensitive = true encrypts the value.
- Myth: terraform output calls AWS to fetch fresh values every time.
- Myth: outputs are only for printing something nice at the end of apply.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Expecting child module outputs in terraform output | The value never shows up on the CLI | Re export it with a root output |
| Using -raw on a list or map | Terraform errors with Unsupported value for raw output | Use -json and parse with jq |
| Trusting sensitive = true as security | Password is readable in state and with terraform output name | Encrypt state, restrict access, use a secrets manager |
| Renaming an output without warning | Other stacks and scripts break on the next run | Treat output names as an API; add the new one before removing the old |
| Outputting whole resource objects | Huge, noisy outputs and leaked attributes | Output only the specific IDs and endpoints people need |

---

## 10. Interview Questions on This Topic

Outputs come up whenever an interviewer asks how you structure Terraform across teams or modules.

| Question | What a strong answer includes |
|---|---|
| What are output values used for? | Return values of a module, printed after apply, saved in state, read by scripts and other stacks |
| Root vs child module outputs? | Only root outputs reach state and the CLI; child outputs are read as module.name.output |
| Does sensitive = true protect a secret? | It hides display only; state holds plain text; protect the backend |
| How do two stacks share values? | terraform_remote_state, or publishing to SSM Parameter Store, with the access trade off |
| How do you use outputs in CI? | terraform output -raw for strings, -json with jq for lists and maps |

#### A weak answer and a strong one

> Outputs print values at the end of terraform apply so you can see them.

> Outputs are a module's return values. Root outputs are saved in state, so CI can read them with terraform output -raw or -json, and other stacks can read them with terraform_remote_state. Child modules use outputs to hand IDs back to the caller. Marking one sensitive only hides it in the CLI, since state still stores it in plain text. In my last role I replaced copy pasted subnet IDs with platform outputs, and the deploy pipeline stopped breaking when resources were recreated.

---

## 11. Try This Today

This exercise is free and runs entirely on your laptop. It needs no cloud account.

- **Step 1:** create an empty folder with a `main.tf` that declares a sensitive variable with a default, plus three outputs: a string, a list of two strings, and one that returns the sensitive variable.
- **Step 2:** run `terraform init` and `terraform apply`. Read the error for the sensitive output, then add `sensitive = true` and apply again.
- **Step 3:** run `terraform output`, then `-raw` on the string, then `-raw` on the list and read the error.
- **Step 4:** run `terraform output -json | jq .` and find your secret in plain text. Then open `terraform.tfstate` and find it there too.

---

## 12. Key Takeaways

- Output values are a module's return values, declared with output blocks, usually in outputs.tf.
- Root outputs are printed after apply, saved in state and read with terraform output; child outputs are read as module.name.output.
- Use -raw for strings in scripts and -json with jq for lists and maps.
- sensitive = true hides a value from display but the state file still holds it in plain text.
- Outputs plus terraform_remote_state or SSM parameters replace copy and paste between teams.
- Next up is **Local Values**, which shows how to name an expression once inside a module and reuse it everywhere, so tags and prefixes stay consistent.
