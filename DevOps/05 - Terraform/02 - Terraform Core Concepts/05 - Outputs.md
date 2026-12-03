# Outputs

*Terraform › Terraform Core Concepts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-outputs

Saanvi was an SRE at a healthtech company in Chennai whose app let about 40,000 patients book clinic appointments each day. Terraform built the infrastructure well, but the last step of every release was manual. After `terraform apply`, someone opened the AWS console, copied the load balancer DNS name and the database endpoint, and pasted them into a Confluence page and the app's config.

One Friday evening, during a rushed release, the staging database endpoint was pasted into the production config. For 25 minutes, around 6,000 patients saw "Something went wrong" when they tried to book, while the app wrote to a database nobody looked at. The postmortem had one line Saanvi could not stop thinking about: Terraform already knew the right endpoint. Why was a human copying it?

![Map of this topic. At the top is a black header node, Outputs, pointing to six parts. The core idea, return values of code. Reading outputs, the -raw and -json flags. The output block, value and description. Module outputs, passing values upward. Secrets in outputs, the limits of sensitive. And interview questions, what they really ask.](../images/terraform-outputs/1796030199003-278906405.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Output Is

> 💡 **In one line**
> 
> An output value is a named result declared with an `output` block, which Terraform computes after apply, saves in the state file and exposes to people, scripts and other configurations, much like the return value of a function.

In the last topic, variables were the parameters of a configuration. Outputs are the other side: what the configuration gives back. A load balancer's DNS name, a database endpoint, a list of subnet IDs. Terraform knows all of them after apply, and outputs are how you get them out cleanly.

Outputs do three jobs. They print useful values after `apply`. They let scripts and pipelines read values without opening the console. And inside modules, they are the only way a child module can hand values back to its caller.

> If a human copies a value from the AWS console after every apply, that value should be an output.

---

## 2. Anatomy of an Output Block

By convention, outputs live in `outputs.tf`. Saanvi started with the three values people kept copying.

```hcl
output "alb_dns_name" {
  description = "Public DNS name of the application load balancer"
  value       = aws_lb.web.dns_name
}

output "db_endpoint" {
  description = "Connection endpoint of the bookings database"
  value       = aws_db_instance.bookings.endpoint
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}
```

*outputs.tf: each output has a name, a value expression and a description.*

- **value:** any expression: a resource attribute, a list from a splat like `[*].id`, a map, or a string built with interpolation.
- **description:** explains the output to whoever reads it, including module users and docs generators.
- **sensitive:** redacts the value in CLI output. Section 5 explains what it does not do.
- **precondition and depends_on:** optional extras for checks and rare ordering problems.

After a successful apply, Terraform prints every root output at the end. This is from Saanvi's staging environment in `ap-south-1`; your values will differ.

```plaintext
Apply complete! Resources: 9 added, 0 changed, 0 destroyed.

Outputs:

alb_dns_name = "bookings-web-1234567890.ap-south-1.elb.amazonaws.com"
db_endpoint = "bookings-staging.c9xk2abc1def.ap-south-1.rds.amazonaws.com:5432"
private_subnet_ids = [
  "subnet-0a1b2c3d4e5f60718",
  "subnet-0b2c3d4e5f6071829",
]
```

During a plan, before anything exists, the same outputs appear under `Changes to Outputs` with values that are known after apply:

```plaintext
Changes to Outputs:
  + alb_dns_name       = (known after apply)
  + db_endpoint        = (known after apply)
  + private_subnet_ids = [
      + (known after apply),
      + (known after apply),
    ]
```

---

## 3. Reading Outputs With terraform output

You do not need to scroll back through apply logs. `terraform output` reads the values straight from the current state.

| Command | What it prints | Best for |
|---|---|---|
| terraform output | Every root output, with sensitive ones shown as <sensitive> | A quick look by a human |
| terraform output db_endpoint | One value in HCL style, strings in quotes | Checking a single value |
| terraform output -raw alb_dns_name | A plain string with no quotes and no newline | Shell variables in scripts |
| terraform output -json | All outputs as JSON with sensitive, type and value | jq, Python and CI tools |
| terraform output -json private_subnet_ids | Just that value as JSON | Lists and maps in scripts |

```bash
terraform output -json
```

*Run in the project folder after apply. It needs access to the state, not to the cloud API.*

```plaintext
{
  "alb_dns_name": {
    "sensitive": false,
    "type": "string",
    "value": "bookings-web-1234567890.ap-south-1.elb.amazonaws.com"
  },
  "db_endpoint": {
    "sensitive": false,
    "type": "string",
    "value": "bookings-staging.c9xk2abc1def.ap-south-1.rds.amazonaws.com:5432"
  },
  "private_subnet_ids": {
    "sensitive": false,
    "type": [
      "tuple",
      [
        "string",
        "string"
      ]
    ],
    "value": [
      "subnet-0a1b2c3d4e5f60718",
      "subnet-0b2c3d4e5f6071829"
    ]
  }
}
```

Notice the type of `private_subnet_ids` is a tuple, because a splat over a counted resource builds a tuple. Scripts do not care; jq treats it as a normal JSON array.

This is the script that replaced the copy and paste step in Saanvi's pipeline:

```bash
#!/usr/bin/env bash
set -euo pipefail

ALB_DNS=$(terraform output -raw alb_dns_name)
DB_ENDPOINT=$(terraform output -raw db_endpoint)
SUBNETS=$(terraform output -json private_subnet_ids | jq -r 'join(",")')

curl -fsS "http://${ALB_DNS}/healthz"
echo "DB_HOST=${DB_ENDPOINT%%:*}" >> app.env
echo "Private subnets: ${SUBNETS}"
```

*set -euo pipefail stops the script if any command fails. ${DB_ENDPOINT%%:*} strips the :5432 port from the endpoint.*

One detail trips up new pipelines. `terraform output` reads whatever state the working folder points at, so in CI the job must run `terraform init` with the same backend settings first. With a remote backend such as S3, a fresh runner that skips init has no state to read, and the command warns that no outputs were found instead of printing your values. Saanvi made each environment's deploy job init against its own state key, so dev, staging and prod could never read each other's endpoints.

---

## 4. Outputs Between Modules

Inside a child module, resources are private. The root module cannot write `aws_vpc.this.id` for a VPC that lives inside `modules/network`. The child must export it as an output, and the caller reads it as `module.NAME.OUTPUT`.

```hcl
output "vpc_id" {
  description = "ID of the VPC created by this module"
  value       = aws_vpc.this.id
}
```

*modules/network/outputs.tf*

```hcl
module "network" {
  source = "./modules/network"
  cidr   = "10.30.0.0/16"
}

resource "aws_security_group" "web" {
  name   = "web"
  vpc_id = module.network.vpc_id
}

output "vpc_id" {
  description = "ID of the shared VPC"
  value       = module.network.vpc_id
}
```

*Root main.tf: the module's output feeds a resource and is passed up again as a root output.*

![How a value travels upward, from top to bottom. A resource in a child module, aws_vpc.this. The child module output, output vpc_id in outputs.tf. The root module reference, module.network.vpc_id, highlighted in yellow. The root module output, saved in the state file. And in black, visible outside Terraform: the CLI, scripts and other projects.](../images/terraform-outputs/1796030201008-853691496.png)

*Each module level must export a value explicitly. Only root outputs reach the world outside Terraform.*

> **Note**
> 
> Only root module outputs are printed after apply and shown by terraform output. A child module's outputs are visible only to the module that calls it, so re-export anything you need at the top.

---

## 5. Secrets in Outputs

If an output's value comes from something marked sensitive, Terraform refuses to show it unless you confirm your intent. Suppose a root output exposes a sensitive variable called `db_password` without saying so:

```plaintext
╷
│ Error: Output refers to sensitive values
│
│   on outputs.tf line 16:
│   16: output "db_password" {
│
│ To reduce the risk of accidentally exporting sensitive data that was intended
│ to be only internal, Terraform requires that any root module output
│ containing sensitive data be explicitly marked as sensitive, to confirm your
│ intent.
│
│ If you do intend to export this data, annotate the output value as sensitive
│ by adding the following argument:
│     sensitive = true
╵
```

```hcl
output "db_password" {
  description = "Master password, for the migration job only"
  value       = var.db_password
  sensitive   = true
}
```

*With sensitive = true, the apply output and the listing show it as <sensitive>.*

Here is the catch that surprises many teams. `sensitive` only hides the value in the listing. Asking for it by name prints it in plain text, and the state file always holds it.

```bash
terraform output
terraform output -raw db_password
```

```plaintext
alb_dns_name = "bookings-web-1234567890.ap-south-1.elb.amazonaws.com"
db_endpoint = "bookings-staging.c9xk2abc1def.ap-south-1.rds.amazonaws.com:5432"
db_password = <sensitive>
private_subnet_ids = [
  "subnet-0a1b2c3d4e5f60718",
  "subnet-0b2c3d4e5f6071829",
]
S3cretPassw0rd-Staging
```

*The listing hides the password. The last line comes from -raw, which prints it in plain text.*

> 💡 **Outputs are not a vault**
> 
> Anyone who can read the state can read every output, sensitive or not. Treat state access like secret access, and prefer giving consumers a pointer, such as a Secrets Manager secret ARN, instead of the secret itself. Terraform 1.10 also allows `ephemeral = true` on outputs of child modules, which are never saved, but root module outputs cannot be ephemeral.

---

## 6. Who Reads Your Outputs

Once root outputs are in state, three kinds of consumers use them.

![Root outputs in state, in black at the top, written on every apply. Three consumers below in one row: people, who use terraform output; scripts and CI, highlighted in yellow, which use -raw and -json; and other projects, which use terraform_remote_state.](../images/terraform-outputs/1796030203191-564427501.png)

*One set of outputs serves humans, automation and other Terraform projects.*

Another project can read these outputs with `data "terraform_remote_state"`, as you saw in the Data Sources topic. It reads only root outputs, never resources directly, so your outputs effectively become the public interface of the project. Name them carefully and avoid renaming them casually, because a rename breaks every consumer.

Outputs can also carry checks. A `precondition` fails the apply with a clear message if an assumption is wrong:

```hcl
output "web_url" {
  description = "Public URL of the booking site"
  value       = "http://${aws_lb.web.dns_name}"

  precondition {
    condition     = aws_lb.web.internal == false
    error_message = "The web load balancer must be internet facing."
  }
}
```

---

## 7. Common Myths

**✅ Pros**

- Reality: terraform output reads from state and makes no calls to the cloud.
- Reality: sensitive hides values in listings only; terraform output -raw NAME prints them.
- Reality: child module outputs stay inside Terraform unless the root re-exports them.
- Reality: outputs never change infrastructure, so adding one is a safe, zero risk change.

**❌ Cons**

- Myth: terraform output asks AWS for the latest values every time.
- Myth: a sensitive output can never be read by anyone.
- Myth: every module output is printed after apply.
- Myth: adding an output forces resources to be recreated.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying values from the console | Wrong environment values reach production | Read them with terraform output -raw in the pipeline |
| Parsing plain terraform output with grep | Quotes and formatting break the script | Use -raw for strings and -json with jq for the rest |
| Outputting secrets for convenience | Secrets spread to logs and remote state readers | Output a secret ARN and fetch the secret at run time |
| Renaming outputs casually | Remote state consumers and scripts break | Treat outputs as a public interface and deprecate slowly |
| Forgetting to re-export module outputs | The value is invisible to terraform output | Add a root output that points to module.NAME.OUTPUT |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are outputs used for? | Showing values after apply, feeding scripts and CI, module return values, remote state |
| How do you use an output in a shell script? | terraform output -raw for strings, -json with jq for lists and maps |
| Does sensitive = true protect a secret? | Hides it in listings only; terraform output NAME and the state still expose it |
| How does a root module get a value from a child? | The child declares an output; the root reads module.NAME.OUTPUT |
| Where are output values stored? | In the state file, updated on every apply |

#### A weak answer and a strong one

> Outputs print values after terraform apply so we can see them.

> Outputs are the return values of a configuration. Terraform stores root outputs in state, so terraform output reads them without calling the cloud. In pipelines I use -raw for strings and -json with jq for lists. Child modules return values through outputs that the caller reads as module.NAME.OUTPUT. I mark secret outputs sensitive, but I know that only hides them in listings, so I prefer exporting a Secrets Manager ARN instead of the secret.

The strong answer covers storage, automation, modules and a real security limit, which is the part interviewers like to probe.

#### How Saanvi fixed it for good

1. **List the copied values:** the load balancer DNS name, the database endpoint and the subnet IDs.
2. **Add outputs:** one output block each in `outputs.tf`, with descriptions.
3. **Wire the pipeline:** after apply, the deploy job reads `terraform output -raw db_endpoint` from that environment's own state.
4. **Remove the secret output:** the app reads the password from Secrets Manager, and Terraform outputs only the secret's ARN.
5. **Delete the Confluence page:** anyone who needs a value runs `terraform output` for that environment.

Since each environment's pipeline reads its own state, a staging endpoint can no longer reach production config. The next 30 releases went out with no copy and paste at all.

---

## 10. Try This Today

This uses the hashicorp/local provider, so no cloud account is needed and nothing costs money.

- **Create:** a `local_file` resource that writes a short note to `note.txt`.
- **Expose:** add outputs for `local_file.note.filename` and `local_file.note.content_md5`, and a third output marked `sensitive = true`.
- **Read:** run `terraform apply`, then try `terraform output`, `terraform output -raw` with each name, and `terraform output -json | jq`.
- **Observe:** compare how the sensitive output looks in the listing and when you ask for it by name.

---

## 11. Key Takeaways

- Outputs are the return values of a configuration, declared with output blocks.
- Root outputs are stored in state and printed after apply; terraform output reads them without calling the cloud.
- Use -raw for strings and -json with jq for lists and maps in scripts.
- Child modules return values only through outputs, read as `module.NAME.OUTPUT`.
- sensitive hides values in listings only; state readers can still see them, so prefer exporting pointers to secrets.
- Next up is **Locals**, which shows how to name computed values inside a configuration so expressions stay short and consistent.
