# State File

*Terraform › Terraform Core Concepts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-file

Yuvan was a DevOps engineer at a payments startup in Pune with about 30 engineers. The production setup was 64 resources in one Terraform folder: EC2 workers, an RDS PostgreSQL database, load balancers and security groups. The state file lived in the repository, committed to Git like any other file, because that was how the first engineer had set it up three years earlier.

One Monday a teammate needed to add a security group rule. They pulled an old branch, ran `terraform apply` from their laptop, and approved a plan without reading it closely. That branch carried a state file from months earlier, before three batch worker servers had been added. To Terraform, those three servers did not exist, so it created three more m6i.xlarge instances. Nobody noticed for nine days, until the AWS bill alert fired. The duplicates had cost about ₹11,000 and were processing the same settlement jobs twice.

While cleaning up, Yuvan opened the state file in Git history and found something worse: the RDS master password, in plain text, visible to every engineer and contractor with repository access. Both problems came from not understanding one file. This lesson is about that file.

![Map of this topic. A black header node, State File, points to six parts. The core idea, Terraform's memory. State commands, list, show, mv and rm. Inside the file, serial, lineage and resources. Secrets and safety, never commit state. How plan uses it, comparing config, state and reality. And interview questions, what they really ask.](../images/terraform-state-file/1796030404066-386130249.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the State File Is

> 💡 **In one line**
> 
> The state file is a JSON document in which Terraform records every resource it manages, mapping each address in your code, such as `aws_instance.web`, to the real object ID in the cloud, along with its last known attributes, dependencies and your outputs.

By default it is called `terraform.tfstate` and sits in the folder where you run Terraform. Every successful apply rewrites it, and Terraform keeps the previous version as `terraform.tfstate.backup`. You never edit it by hand. You read it and change it only through Terraform commands.

Your code says what you want. The cloud holds what exists. State is the link between the two.

---

## 2. Why Terraform Needs State at All

Why can Terraform not just look at AWS and work it out? Four reasons.

- **Mapping:** many resources have no unique name you could search by. State stores the exact ID for each address.
- **Deletions:** when you delete a resource block, Terraform knows to destroy the real object only because state still remembers it. Without state, a removed block would just be forgotten and keep costing money.
- **Dependency order:** state stores which resource depended on which, so Terraform can destroy things in the right order even after the code is gone.
- **Speed:** state caches attributes. On very large setups, teams sometimes plan with `-refresh=false` to skip thousands of API calls, trusting the cached values.

---

## 3. Looking Inside terraform.tfstate

Here is a trimmed state file for one EC2 instance managed with the AWS provider. Real files carry dozens more attributes per resource; the IDs here are examples.

```json
{
  "version": 4,
  "terraform_version": "1.14.0",
  "serial": 57,
  "lineage": "3f9c2a71-5b8e-4d1a-9c0e-7a2b6d4e8f13",
  "outputs": {
    "worker_private_ip": {
      "value": "10.0.2.41",
      "type": "string"
    }
  },
  "resources": [
    {
      "mode": "managed",
      "type": "aws_instance",
      "name": "worker",
      "provider": "provider[\"registry.terraform.io/hashicorp/aws\"]",
      "instances": [
        {
          "schema_version": 1,
          "attributes": {
            "id": "i-0a1b2c3d4e5f67890",
            "instance_type": "m6i.xlarge",
            "private_ip": "10.0.2.41",
            "subnet_id": "subnet-0f12ab34cd56ef789"
          },
          "sensitive_attributes": [],
          "dependencies": [
            "aws_security_group.worker"
          ]
        }
      ]
    }
  ]
}
```

*A trimmed terraform.tfstate. Every field here matters to Terraform.*

- **version:** the format of the state file itself. It has been 4 for every Terraform 1.x release.
- **terraform_version:** the Terraform release that last wrote this state. An older binary may refuse to work with state written by a newer one.
- **serial:** a counter that goes up every time state changes. Higher serial means newer.
- **lineage:** a unique ID set when the state was first created. Two files with different lineage are not versions of the same state at all.
- **outputs:** root module outputs, stored so `terraform output` and other configurations can read them.
- **resources:** each managed resource and data source, with its provider, attributes and dependencies. Resources inside modules carry a `module` field such as `module.network`.

In Yuvan's incident, the stale file from Git had serial 41 while the real latest state was at 57. Terraform cannot tell that you handed it an old copy when it is a plain local file. It just trusts what it is given.

---

## 4. How Plan Uses State

Every `terraform plan` brings three things together and works out the difference.

![How plan uses state. Three inputs flow into Terraform Core: the configuration, what you want; the state file, highlighted in yellow, what Terraform built; and the real infrastructure, read during refresh. Terraform Core compares all three and produces the plan, shown in black, listing what to create, update and destroy.](../images/terraform-state-file/1796030407444-414261801.png)

*Code says what you want, state says what Terraform built, refresh says what is really there.*

- **In config, not in state:** Terraform plans to **create** it. This is exactly why the stale state caused duplicate servers.
- **In state, not in config:** Terraform plans to **destroy** it.
- **In both, but different:** Terraform plans an **update in place** or a **replace**, depending on the attribute.
- **In state, changed in the cloud:** refresh notices the drift and the plan starts with *Objects have changed outside of Terraform*.

During apply, Terraform also protects the file itself. With a backend that supports locking, a run holds a lock for its whole duration and writes a new serial at the end.

![One apply and its state, in two rows. First row: lock state, if the backend supports it, then read state at serial 57, highlighted in yellow, then refresh by asking the cloud APIs. Second row: apply changes through the provider, then write state at serial 58, highlighted in yellow, then unlock, shown in black, so the next run can start.](../images/terraform-state-file/1796030413058-87343230.png)

*Each apply reads one serial and writes the next. Locking stops two people doing this at the same time.*

> **Note**
> 
> A local terraform.tfstate on a laptop has no shared lock. Two engineers with two copies can both apply, and neither run knows about the other. That is the gap remote backends close.

---

## 5. State Commands You Will Use

Terraform gives you safe commands for reading and changing state. Use them instead of a text editor.

| Command | What it does | When you use it |
|---|---|---|
| terraform state list | Lists every resource address in state | First look at an unfamiliar setup |
| terraform state show ADDRESS | Prints the stored attributes of one resource | Finding an instance ID or IP fast |
| terraform show | Prints the whole state in readable form; add -json for tools | Audits and scripts |
| terraform state mv FROM TO | Changes an address without touching the real object | Renames, though moved blocks are preferred |
| terraform state rm ADDRESS | Makes Terraform forget a resource; the real object stays | Handing a resource to another config |
| terraform import or an import block | Adds an existing cloud object to state | Adopting resources built by hand |
| terraform state pull | Prints the raw state JSON, even from a remote backend | Backups and inspection |

This is what the first two look like on Yuvan's production folder; your addresses and IDs will differ.

```bash
terraform state list | head -6
terraform state show aws_instance.worker[0]
```

```plaintext
aws_db_instance.payments
aws_instance.worker[0]
aws_instance.worker[1]
aws_instance.worker[2]
aws_lb.public
aws_lb_listener.https
# aws_instance.worker[0]:
resource "aws_instance" "worker" {
    ami                    = "ami-0f58b397bc5c1f2e8"
    id                     = "i-0a1b2c3d4e5f67890"
    instance_type          = "m6i.xlarge"
    private_ip             = "10.0.2.41"
    subnet_id              = "subnet-0f12ab34cd56ef789"
}
```

The real `state show` output has many more attributes. Commands that change local state, such as `state mv`, first write a timestamped backup like `terraform.tfstate.1796030276.backup`.

---

## 6. Secrets in State and Where State Should Live

State stores attributes exactly as the provider returns them. If a resource has a password argument, that password is in state in plain text. Marking a variable or output `sensitive = true` only hides it in CLI output. It is still written to the file.

The safer pattern is not to put the secret into Terraform at all. For RDS, AWS can create and rotate the master password in Secrets Manager for you:

```hcl
resource "aws_db_instance" "payments" {
  identifier                  = "payments-prod"
  engine                      = "postgres"
  engine_version              = "16"
  instance_class              = "db.t4g.medium"
  allocated_storage           = 50
  username                    = "payments_admin"
  manage_master_user_password = true
  final_snapshot_identifier   = "payments-prod-final"
}
```

*manage_master_user_password keeps the password in Secrets Manager, so no password argument sits in your code or state.*

Newer Terraform releases also offer ephemeral values and write only arguments on some resources, which are never saved to state. Even then, treat every state file as sensitive.

|  | Local state file | Remote backend (for example S3) |
|---|---|---|
| Where it lives | terraform.tfstate on one laptop or in Git | A shared, central location |
| Locking | None between people | Yes, so only one apply runs at a time |
| Encryption | Whatever the laptop has | Encryption at rest, such as S3 server side encryption |
| Access control | Anyone with the file or repository | IAM policies decide who can read and write |
| Version history | One .backup file | S3 versioning keeps every past version |
| Good for | Learning and throwaway labs | Any team or production setup |

---

## 7. Yuvan's Recovery, Step by Step

Yuvan did not panic and start deleting servers. This is the order that fixed both problems without touching anything healthy.

1. **Freeze applies:** one message in the team channel: nobody runs apply on payments until further notice.
2. **Find the true state:** compare serials. The file from main was at 57 and matched the real servers. The teammate's laptop had a new file at serial 42 that included the three duplicates.
3. **Remove only the duplicates:** in the teammate's folder, `terraform state list` showed the extra worker addresses, and a targeted destroy on that stale copy removed just those three instances.
4. **Stop tracking state in Git** and add ignore rules, as in the script below.
5. **Rotate the database password**, because Git history still holds the old one, and switch RDS to `manage_master_user_password`.
6. **Move state to S3** with encryption, versioning and locking, then run `terraform init -migrate-state` once.

```bash
#!/usr/bin/env bash
set -euo pipefail
git rm --cached terraform.tfstate terraform.tfstate.backup
printf '%s\n' '.terraform/' '*.tfstate' '*.tfstate.*' 'crash.log' >> .gitignore
git add .gitignore
git commit -m "Stop tracking Terraform state"
```

*untrack-state.sh: removes state from future commits. Old commits still contain it, which is why the password had to be rotated.*

```hcl
terraform {
  backend "s3" {
    bucket       = "paysetu-tf-state-ap-south-1"
    key          = "prod/payments/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

*A first look at a remote backend. use_lockfile turns on S3 native locking, available in recent Terraform versions.*

The next plan, run against the S3 state, read *No changes. Your infrastructure matches the configuration.* Two weeks later another teammate tried an apply while Yuvan's was running and got a lock error instead of duplicate servers. That error was the whole point.

> 💡 **What changed**
> 
> The infrastructure was the same 64 resources. What changed was that there was now exactly one state, in one place, with one lock and no secrets inside it. Terraform is only as correct as the state you give it.

---

## 8. Common Myths

**✅ Pros**

- Reality: state is a critical, sensitive file that should live in an encrypted remote backend.
- Reality: sensitive = true hides values on screen, but they are still stored in state.
- Reality: terraform state rm only makes Terraform forget; the real resource keeps running.
- Reality: deleting state does not delete infrastructure; it just makes Terraform blind to it.

**❌ Cons**

- Myth: state is a cache you can commit to Git like any other file.
- Myth: marking an output sensitive keeps it out of the state file.
- Myth: terraform state rm deletes the resource from the cloud.
- Myth: if state is messed up, delete it and run apply to start fresh.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing terraform.tfstate to Git | Secrets leak and stale copies cause duplicates | Ignore state files and use a remote backend |
| Editing the JSON by hand | A typo or wrong serial corrupts state | Use state mv, state rm and import |
| Deleting state to fix an error | Next apply tries to create everything again | Restore from backup or S3 versioning |
| Two people applying with local state | Both runs change the cloud, one state is lost | Shared backend with locking |
| Running state rm to delete a resource | The resource keeps running and billing | Remove the block and apply, or use destroy |
| Ignoring a drift note in the plan | Manual console changes get silently reverted | Read it and bring the change into code first |

---

## 10. Interview Questions on This Topic

State questions separate people who have only followed tutorials from people who have run Terraform with a team.

| Question | What a strong answer includes |
|---|---|
| What is Terraform state and why is it needed? | Maps addresses to real IDs, tracks deletions, dependencies and caching |
| What are serial and lineage? | Serial increases on each write; lineage identifies one state history |
| Is it safe to commit state to Git? | No: plain text secrets, no locking, stale copies cause duplicates |
| What is the difference between state rm and destroy? | state rm forgets the object; destroy deletes it in the cloud |
| Someone changed a resource in the console. What happens? | Refresh detects drift; plan proposes reverting it unless code is updated |

#### A weak answer and a strong one

> State is a file where Terraform stores information. We should keep it safe.

> State is a JSON file that maps every resource address to its real ID, with attributes, dependencies and outputs. Plan compares code, state and refreshed reality. It holds secrets in plain text, so it never goes in Git; it lives in an encrypted, versioned remote backend with locking. I once cleaned up duplicate EC2 workers caused by a stale state copy and moved that team to S3 state.

The strong answer covers what state holds, how plan uses it and where it should live, then adds a real story.

---

## 11. Try This Today

You can explore a real state file on your laptop with the built in `terraform_data` resource. It needs no provider download, no cloud account and costs nothing.

```hcl
resource "terraform_data" "release" {
  input = "payments-v42"
}

resource "terraform_data" "notify" {
  input = "deploy ${terraform_data.release.output}"
}

output "release" {
  value = terraform_data.release.output
}
```

*main.tf in an empty folder.*

- **Create state:** run `terraform init` and `terraform apply`, then open `terraform.tfstate`. Find `serial`, `lineage`, the output and the `dependencies` list on `notify`.
- **Read it safely:** run `terraform state list` and `terraform state show terraform_data.release`.
- **Change it safely:** run `terraform state mv terraform_data.notify terraform_data.announce` and notice the new timestamped backup file and the higher serial.
- **See the danger:** run `terraform plan`. Because the code still says `notify`, Terraform now wants to create one and destroy `announce`. State and code must agree.

---

## 12. Key Takeaways

- State maps every address in your code to a real object ID, with attributes, dependencies and outputs.
- Plan compares code, state and refreshed reality; anything missing from state gets created again.
- Serial counts versions of one state and lineage identifies which state it is.
- State holds secrets in plain text, so never commit it, and keep secrets out of Terraform where you can.
- Change state only with commands such as state mv, state rm and import, never by hand.
- Next up is **Backend**, which shows where state should live for a team, with S3, encryption, versioning and locking set up properly.
