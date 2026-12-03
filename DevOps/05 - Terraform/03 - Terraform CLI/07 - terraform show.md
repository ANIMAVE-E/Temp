# terraform show

*Terraform › Terraform CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-show

Advik was an SRE at a logistics company in Chennai that tracked about 8,000 delivery vans for retail clients. One Monday a large bank client sent a security questionnaire. Question 14 asked for a list of every security group in production that allowed SSH from the internet, with proof, by Friday. Production lived in three Terraform projects across the Mumbai and Hyderabad AWS regions, with 41 security groups in total.

Advik opened the AWS console and started clicking. Two and a half hours later there was a spreadsheet with 39 rows, a headache, and no confidence at all. Two security groups had been missed because they sat in the Hyderabad region, and one rule allowed all traffic rather than port 22, so it did not look like SSH at first glance. The answer had been sitting in Terraform's state the whole time. Advik just needed the command that reads it.

![Map of this topic. In the centre is terraform show. Around it are six parts: what show does, read state or a plan. JSON output, for scripts and checks. Reading state, what Terraform owns. Queries with jq, Advik's audit. Reading a plan file, before you apply. And secrets in output, where they leak.](../images/terraform-terraform-show/1796030233143-250694139.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What terraform show Actually Does

> 💡 **In one line**
> 
> `terraform show` prints a readable view of either the current state or a saved plan file, and with `-json` it prints the same data as machine readable JSON that scripts and policy checks can use.

show is read only. It never calls cloud APIs to create, change or delete anything, and with no arguments it does not even refresh. It reads the state from your backend, whether that is a local `terraform.tfstate` or an S3 bucket, and prints every resource and output it finds.

Give it a plan file and it prints that plan, exactly as `terraform plan` showed it when the file was made. That makes show the bridge between a plan made in one place, such as a CI job, and the people or scripts that need to review it somewhere else.

> plan tells you what will happen. show tells you what is, and what was planned.

---

## 2. show and Its Neighbours

Several commands read state. Knowing which one to reach for saves a lot of scrolling.

| Command | What it prints | Best for |
|---|---|---|
| `terraform show` | Every resource and output in state, in full | A full picture of a small project |
| `terraform show tfplan` | The saved plan in readable form | Reviewing a plan made by CI |
| `terraform show -json` | State or plan as JSON | Scripts, audits, policy checks |
| `terraform state list` | Only resource addresses | Finding the exact address |
| `terraform state show ADDRESS` | One resource in full | Checking one resource quickly |
| `terraform output` | Only root outputs | Getting values like a load balancer DNS name |

show always works on the folder and workspace you are in. If the project uses an S3 backend, run `terraform init` first so show can read the remote state; you never need to download the state file by hand. You can also point show at a state file on disk, for example `terraform show old.tfstate`, which is handy when you compare a backup with today's state during an incident review. In every case the command only reads. Running it in production during a busy hour is as safe as running `cat` on a log file.

---

## 3. Reading the Current State

```bash
terraform show -no-color | less
```

*-no-color removes colour codes so the text is clean to page through, search or save.*

On a project using the AWS provider in ap-south-1, one resource in the output looks like this, shortened to the key lines. Your IDs and values will differ.

```plaintext
# aws_security_group.bastion:
resource "aws_security_group" "bastion" {
    arn                    = "arn:aws:ec2:ap-south-1:123456789012:security-group/sg-0b1c2d3e4f5a6b7c8"
    description            = "Bastion access"
    id                     = "sg-0b1c2d3e4f5a6b7c8"
    ingress                = [
        {
            cidr_blocks      = [
                "0.0.0.0/0",
            ]
            description      = "SSH"
            from_port        = 22
            ipv6_cidr_blocks = []
            prefix_list_ids  = []
            protocol         = "tcp"
            security_groups  = []
            self             = false
            to_port          = 22
        },
    ]
    name                   = "bastion"
    owner_id               = "123456789012"
    region                 = "ap-south-1"
    vpc_id                 = "vpc-0a1b2c3d4e5f60718"
}
```

Each block starts with the resource address as a comment, then every attribute Terraform stored, including computed ones like `arn` and `owner_id` that you never wrote in code. If state is empty, show simply prints *No state.*

> **Note**
> 
> show prints what Terraform recorded at the last apply or refresh. If someone edited a security group in the console since then, state is out of date. Run `terraform plan -refresh-only` first to see drift, and `terraform apply -refresh-only` to record it.

---

## 4. Inspecting a Saved Plan

```bash
terraform plan -out=tfplan
terraform show -no-color tfplan > plan.txt
```

*The plan file is binary. show is how you turn it back into text.*

This is the part of a plan where a reviewer should slow down. Output shortened; yours will differ.

```plaintext
  # aws_db_instance.orders must be replaced
-/+ resource "aws_db_instance" "orders" {
      ~ address               = "orders-db.c9x1y2z3a4b5.ap-south-1.rds.amazonaws.com" -> (known after apply)
      ~ id                    = "db-ABCDEFGHIJKLMNOPQRSTUV1234" -> (known after apply)
      ~ storage_encrypted     = false -> true # forces replacement
        # (41 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

The comment `# forces replacement` names the exact attribute that turns a small edit into a delete and recreate. On a database that means downtime and, without a snapshot, data loss. Reading show output for these lines is the single most valuable review habit in Terraform.

---

## 5. Machine Readable Output with -json

![Structure of terraform show json. At the top in black is terraform show json. It branches into two yellow boxes: on the state, when no file is given, and on a plan file, show json tfplan. Under the state branch is values dot root_module, holding resources and child_modules, and below it values dot outputs, each with a value and a sensitive flag. Under the plan branch is resource_changes, holding address and actions, and below it planned_values and prior_state.](../images/terraform-terraform-show/1796030234613-34901221.png)

*Two shapes of JSON. Scripts for state read values; scripts for plans read resource_changes.*

```bash
terraform show -json > state.json
terraform show -json tfplan > plan.json
jq 'keys' plan.json
```

On a small project with no variables or outputs, the top level keys of plan.json are these. Bigger projects also get keys such as `variables` and `output_changes`.

```plaintext
[
  "applyable",
  "complete",
  "configuration",
  "errored",
  "format_version",
  "planned_values",
  "prior_state",
  "resource_changes",
  "terraform_version",
  "timestamp"
]
```

- **values.root_module:** state resources sit in `resources`; resources from modules sit inside `child_modules`, which can nest.
- **resource_changes:** one entry per resource in a plan, with `address` and `change.actions`, such as `["create"]`, `["update"]`, `["delete"]`, `["no-op"]`, or `["delete","create"]` for a replacement.
- **format_version:** the JSON format is versioned, so scripts written today keep working across Terraform upgrades.

#### Secrets come out in plain text

Readable show output hides sensitive values as `(sensitive value)`. JSON output does not. It prints the real value and marks it with a flag. This is from a local test with a sensitive output named `db_password`, with the resource blocks trimmed:

```plaintext
$ terraform show
Outputs:

db_password = (sensitive value)

$ terraform show -json | jq '.values.outputs'
{
  "db_password": {
    "sensitive": true,
    "value": "s3cret",
    "type": "string"
  }
}
```

So never print show JSON straight into CI logs, and never upload plan.json as a public artifact. Write it to a file, query it, and delete it.

---

## 6. Querying with jq

With JSON, questions that took hours in the console become one line. These were run against a state with resources in nested modules.

#### Every resource address, including modules

```bash
terraform show -json | jq -r '.values.root_module | .. | .resources? // empty | .[].address'
```

*`..` walks the whole tree, so resources inside child modules are found too.*

```plaintext
aws_security_group.bastion
aws_security_group.web
module.tracking.aws_security_group.workers
module.tracking.aws_security_group.db
```

#### Security groups open to the internet on SSH

```bash
terraform show -json | jq -r '
  .values.root_module | .. | .resources? // empty | .[]
  | select(.type == "aws_security_group")
  | select(any(.values.ingress[];
      (.cidr_blocks | index("0.0.0.0/0")) and
      (.protocol == "-1" or (.from_port <= 22 and .to_port >= 22))))
  | "\(.address)  \(.values.id)"'
```

*Matches rules from 0.0.0.0/0 that cover port 22, plus all traffic rules, where protocol is -1.*

```plaintext
aws_security_group.bastion  sg-0b1c2d3e4f5a6b7c8
module.tracking.aws_security_group.workers  sg-0e9d8c7b6a5f4e3d2
```

If your code uses the newer standalone `aws_vpc_security_group_ingress_rule` resources, check their `cidr_ipv4`, `from_port` and `to_port` the same way.

#### What a plan will actually do

```bash
terraform show -json tfplan | jq -r '.resource_changes[] | select(.change.actions != ["no-op"]) | "\(.change.actions | join(",")) \(.address)"'
```

```plaintext
update aws_instance.app[0]
delete,create aws_db_instance.orders
create aws_s3_bucket.exports
```

---

## 7. Advik's Audit, Done Properly

![Plan check flow. First row from left to right: plan with out equals tfplan runs in CI. Then show json tfplan writes plan.json, highlighted in yellow. Then jq checks look for deletes and open ports, also yellow. Below, two outcomes: nothing risky, so the plan is posted for review, shown in black. Or risk found, the job fails and lists the resources, shown in grey.](../images/terraform-terraform-show/1796030236848-524993396.png)

*show -json turns every plan into data that a pipeline can check before a human even looks.*

For the bank's question, Advik ran `terraform plan -refresh-only` in each of the three projects to confirm state matched reality, then the SSH query above. It took four seconds per project and found two security groups, including the all traffic rule the console search had missed. Then Advik made sure the next risky change would be caught before apply with this script in CI:

```bash
#!/usr/bin/env bash
set -euo pipefail

trap 'rm -f plan.json' EXIT

terraform plan -input=false -out=tfplan
terraform show -json tfplan > plan.json

deletes=$(jq '[.resource_changes[] | select(.change.actions | index("delete"))] | length' plan.json)
echo "Resources to delete or replace: ${deletes}"

if [ "${deletes}" -gt 0 ]; then
  jq -r '.resource_changes[] | select(.change.actions | index("delete")) | "  \(.change.actions | join("/")) \(.address)"' plan.json
  echo "This plan deletes resources. A senior engineer must approve it."
  exit 1
fi

terraform show -no-color tfplan > plan.txt
```

*plan-check.sh. The trap removes plan.json on exit, because it can hold secrets.*

```plaintext
Resources to delete or replace: 1
  delete/create aws_db_instance.orders
This plan deletes resources. A senior engineer must approve it.
```

1. **Refresh first** with `terraform plan -refresh-only` so state matches reality.
2. **Export** state with `terraform show -json > state.json`.
3. **Query** it with jq for the exact question being asked.
4. **Save the evidence**: the query, the output and the date, for the auditor.
5. **Fix the findings** in code, then plan and apply as usual.
6. **Delete** the JSON files, since they may contain secrets.

> 💡 **What changed**
> 
> The answer to question 14 went out on Tuesday instead of Friday, with the query attached as proof. Three weeks later the same CI script stopped a pull request that would have replaced the orders database to turn on encryption. The team planned a snapshot restore in a maintenance window instead of losing an hour of delivery data.

---

## 8. Myths and Beginner Mistakes

**✅ Pros**

- Reality: show only reads; it never changes infrastructure.
- Reality: show reads state, which can be behind reality until you refresh.
- Reality: JSON output includes sensitive values in plain text.
- Reality: plan JSON is versioned and stable enough to build checks on.

**❌ Cons**

- Myth: running show is risky in production.
- Myth: show always reflects what is live in the cloud right now.
- Myth: sensitive = true hides values everywhere.
- Myth: you have to parse the coloured text output to automate reviews.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting show after console edits | The audit misses changed rules | Run plan -refresh-only first |
| Printing show -json in CI logs | Passwords appear in job logs | Write to a file, query it, delete it |
| Only reading root_module.resources | Resources inside modules are skipped | Walk child_modules with jq's .. |
| Grepping coloured text output | Escape codes break searches | Use -no-color, or better, -json |
| Ignoring # forces replacement | A database gets recreated | Search show output for it before every apply |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does terraform show do? | Reads state or a saved plan, read only, text or JSON |
| show vs state show? | show prints everything or a plan; state show prints one resource |
| How would you find risky changes in a plan automatically? | show -json tfplan, jq on resource_changes actions, fail on delete |
| Does show hide sensitive values? | Text output does, JSON output does not |
| Can show tell you about drift? | Not alone; it reads state, so refresh-only first |

#### A weak answer and a strong one

> terraform show shows the infrastructure that Terraform has created.

> terraform show reads the state, or a saved plan file, without changing anything. With -json it gives structured data, so in CI I run plan -out, then show -json, and jq checks resource_changes for any delete action before a human reviews it. I also used it for an audit, finding every security group open to SSH across nested modules in seconds. Two cautions: it reads state, so I refresh first, and the JSON includes secrets, so it never goes into logs.

The strong answer covers both inputs, shows automation, and mentions the two traps that catch people in real teams.

---

## 10. Try This Today

Practise locally for free with `terraform_data` and jq. No cloud account is needed.

```hcl
variable "db_password" {
  type      = string
  sensitive = true
  default   = "s3cret"
}

resource "terraform_data" "app" {
  input = "v1"
}

resource "terraform_data" "cache" {
  input = "redis"
}

output "db_password" {
  value     = var.db_password
  sensitive = true
}
```

*main.tf in an empty folder*

- **Step 1:** run `terraform init`, `terraform apply`, then `terraform show` and `terraform state list`.
- **Step 2:** run `terraform show -json | jq '.values.outputs'` and see the password in plain text.
- **Step 3:** change `v1` to `v2`, delete the cache block, and run `terraform plan -out=tfplan`.
- **Step 4:** run `terraform show -json tfplan | jq -r '.resource_changes[].change.actions'` and spot the update and the delete.

---

## 11. Key Takeaways

- terraform show is read only and prints either the state or a saved plan.
- Use -no-color for clean text and -json for scripts, audits and CI checks.
- State JSON lives under values.root_module, with modules in child_modules; plan JSON lists resource_changes with actions.
- show reads state, so refresh first when you need the truth about live infrastructure.
- JSON output reveals sensitive values, so keep it out of logs and artifacts.
- Next up is **terraform output**, which reads just the output values of a project, such as a load balancer address, for people and for other scripts.
