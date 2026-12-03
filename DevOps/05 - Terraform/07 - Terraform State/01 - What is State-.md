# What is State?

*Terraform › Terraform State*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-what-is-state

Yuvan worked as a cloud engineer at an HR software company in Chennai with about 400 business customers. The staging environment was small but complete: a VPC, 6 EC2 app servers, an RDS PostgreSQL database, an S3 bucket for payslip PDFs and the usual security groups, 23 resources in all, every one of them built by Terraform from Yuvan's laptop.

In September the IT team replaced that laptop. Yuvan cloned the repository on the new machine, ran `terraform init` and then `terraform plan`. The plan said **Plan: 23 to add, 0 to change, 0 to destroy**. Yuvan assumed something small had changed and ran apply. Terraform built a second VPC, a subnet, two security groups and 6 brand new EC2 instances, and then failed on the S3 bucket with `BucketAlreadyOwnedByYou` and on the database with `DBInstanceAlreadyExists`. By morning the duplicates had cost about ₹1,100 and the team lead wanted to know why Terraform had tried to build an environment that already existed.

The answer was one file that had never been in Git: `terraform.tfstate`. It was still sitting on the old laptop. This lesson explains what that file is and why Terraform is blind without it.

![Map of this topic. At the top is What is State. Below it are six parts: the core idea, Terraform's memory. Why it exists, IDs, order and speed. Inside the file, serial, lineage and resources. How plan uses it, code, state and reality. Reading it safely, state list, show and output. And interview questions, what they really ask.](../images/terraform-what-is-state/1796030165633-435492649.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What State Actually Is

> 💡 **In one line**
> 
> Terraform state is a JSON file that records every object Terraform manages, linking each resource address in your code, like `aws_instance.app[0]`, to the real object in the cloud, like `i-0c4b7e2a9f1d35e86`, along with its last known attributes.

Your `.tf` files describe what you want. The cloud holds what actually exists. State sits between them and remembers which real objects Terraform created and owns. Without that record, Terraform cannot tell an EC2 instance it built from one somebody launched by hand, so it assumes it owns nothing and plans to create everything.

That is exactly what happened to Yuvan. The new laptop had the code but an empty state, so Terraform believed none of the 23 resources existed.

> Code is the wish list. State is Terraform's memory of what it already bought.

---

## 2. Why Terraform Needs State

People sometimes ask why Terraform does not simply scan the cloud each time. There are four good reasons.

| Job of state | What it means | What breaks without it |
|---|---|---|
| Mapping | Each resource address points to one real ID | Terraform creates duplicates of everything |
| Ownership | Only objects in state are Terraform's to change or delete | It cannot tell its servers from hand made ones |
| Dependencies | Records what each object depended on | Destroy order is unknown once code is deleted |
| Performance | Caches attributes so large stacks plan faster | Every plan must query every object in full |

The dependency point is subtle. If you delete a subnet and its instances from your code in the same change, the code no longer says which depends on which. State still remembers, so Terraform destroys the instances before the subnet.

---

## 3. What Is Inside the State File

Here is the stack Yuvan wrote, trimmed to the app servers.

```hcl
resource "aws_instance" "app" {
  count         = 6
  ami           = var.ami_id
  instance_type = "t3.large"
  subnet_id     = aws_subnet.private.id

  tags = {
    Name = "hrms-app-${count.index + 1}"
  }
}

output "app_private_ips" {
  value = aws_instance.app[*].private_ip
}
```

After apply, the state file holds a JSON record like the one below. It is heavily trimmed: a real `aws_instance` entry has well over 50 attributes.

```json
{
  "version": 4,
  "terraform_version": "1.17.2",
  "serial": 41,
  "lineage": "6b1f0c3e-9a2d-4e7b-8c51-2f3d9e0a7b64",
  "outputs": {
    "app_private_ips": {
      "value": ["10.20.1.14", "10.20.1.37"],
      "type": ["list", "string"]
    }
  },
  "resources": [
    {
      "mode": "managed",
      "type": "aws_instance",
      "name": "app",
      "provider": "provider[\"registry.terraform.io/hashicorp/aws\"]",
      "instances": [
        {
          "index_key": 0,
          "schema_version": 1,
          "attributes": {
            "id": "i-0c4b7e2a9f1d35e86",
            "instance_type": "t3.large",
            "private_ip": "10.20.1.14",
            "subnet_id": "subnet-0a1b2c3d4e5f60718"
          },
          "sensitive_attributes": [],
          "dependencies": ["aws_subnet.private"]
        }
      ]
    }
  ]
}
```

*A trimmed terraform.tfstate. Never edit this file by hand.*

- **version:** the format of the state file itself. It has been 4 since Terraform 0.12.
- **terraform_version:** the Terraform release that last wrote the file.
- **serial:** a counter that goes up every time state is written. A higher serial means a newer copy.
- **lineage:** a unique ID set when the state was first created. Two files with different lineages are different histories, and Terraform refuses to push one over the other.
- **outputs:** the current values of your output blocks.
- **resources:** one entry per resource block, with `mode` set to managed for resources and data for data sources, and one item in `instances` per count or for_each copy.
- **dependencies:** the addresses this object depended on, used for destroy order.

> **Note**
> 
> State stores every attribute in plain text, including database passwords and private keys that a resource returns. Marking a variable `sensitive` only hides it in CLI output. Treat the state file like a secret, which is why it never belongs in Git.

---

## 4. How Plan Uses State

Every `terraform plan` brings three things together: your code, the recorded state and the real cloud.

![How a plan uses state, in two rows. First row: your .tf code, what you want. Then the state file, what was built, highlighted in yellow. Then refresh, where Terraform asks the cloud about each object. Second row: compare code against the refreshed state, highlighted in yellow. Then the plan, a list of add, change and destroy actions. Finally apply, where new state is saved and the serial goes up, shown in black.](../images/terraform-what-is-state/1796030167492-312870856.png)

*State is read first, refreshed against reality, then compared with your code.*

- **Read:** Terraform loads state and finds every address it owns.
- **Refresh:** for each object, it calls the provider to read the current real values. If someone changed an instance type in the console, the refreshed state shows it.
- **Compare:** it diffs your code against the refreshed state and prints the actions.
- **Write:** apply makes the changes and saves new state with a higher serial. The local backend keeps the previous copy as `terraform.tfstate.backup`.

An object that is in your code but missing from state is planned as a create. An object in state but missing from your code is planned as a destroy. Objects that exist only in the cloud are invisible to Terraform altogether.

---

## 5. Reading State Safely

You should almost never open the JSON directly. Terraform gives you read only commands that work the same with local or remote state. The outputs below are from Yuvan's staging stack after the fix; your IDs will differ.

#### Which objects does Terraform manage?

```bash
terraform state list
```

```plaintext
aws_db_instance.main
aws_instance.app[0]
aws_instance.app[1]
aws_instance.app[2]
aws_instance.app[3]
aws_instance.app[4]
aws_instance.app[5]
aws_s3_bucket.payslips
aws_security_group.app
aws_security_group.db
aws_subnet.private
aws_vpc.main
```

*Trimmed to 12 of the 23 addresses.*

#### What does Terraform remember about one object?

```bash
terraform state show 'aws_instance.app[0]'
```

*Quote the address so the shell does not treat the square brackets as a pattern.*

```plaintext
# aws_instance.app[0]:
resource "aws_instance" "app" {
    ami                    = "ami-0a1b2c3d4e5f67890"
    id                     = "i-0c4b7e2a9f1d35e86"
    instance_type          = "t3.large"
    private_ip             = "10.20.1.14"
    subnet_id              = "subnet-0a1b2c3d4e5f60718"
    tags                   = {
        "Name" = "hrms-app-1"
    }
}
```

*Trimmed. The real output lists every attribute in state.*

#### Scripting against state

```bash
terraform output app_private_ips
terraform show -json | jq -r '.values.root_module.resources[].address' | head -3
```

*`terraform show -json` prints the whole state as structured JSON for tools like jq.*

```plaintext
[
  "10.20.1.14",
  "10.20.1.37",
  "10.20.1.52",
  "10.20.1.68",
  "10.20.1.83",
  "10.20.1.91",
]
aws_db_instance.main
aws_instance.app[0]
aws_instance.app[1]
```

---

## 6. Where State Lives

By default Terraform uses the local backend: `terraform.tfstate` in your working folder, plus a `.backup` of the previous version. That is fine for learning alone. Teams move state to a remote backend, which you will build in the coming lessons.

|  | Local state | Remote state |
|---|---|---|
| Where | terraform.tfstate on one disk | S3, Azure Blob, Cloud Storage or HCP Terraform |
| Shared with the team | No | Yes, everyone reads one copy |
| Locking | Only on that machine | Supported by the main backends |
| Survives a lost laptop | No | Yes, with versioning on the bucket |
| Good for | Learning and quick experiments | Any team, any CI pipeline |

---

## 7. Yuvan's Recovery, Step by Step

The failed apply had left Yuvan with two state files describing two different sets of objects in the same account.

![The recovery picture. At the top, in black, one AWS account with 23 originals plus 10 duplicates. On one side, the old state file, highlighted in yellow, tracks the 23 originals. On the other side, the new state file tracks only the 10 new ones. From the new state, terraform destroy removes just the 10. The old state is restored, highlighted in yellow, and the plan says No changes. Both paths end in black at one state and one truth, moved to a remote backend.](../images/terraform-what-is-state/1796030169173-76988837.png)

*Each state file only knows what it recorded, which made the clean up safe.*

1. **Freeze:** nobody runs apply on staging until the clean up is done.
2. **Remove the duplicates first:** the new state tracks only the 10 objects the failed apply created, the extra VPC, subnet, security groups and instances, so `terraform destroy` on the new laptop deletes exactly those and nothing else. Read the plan to confirm it says 10 to destroy.
3. **Recover the real state:** copy `terraform.tfstate` from the old laptop into the project folder.
4. **Check it:** `terraform state list` shows all 23 addresses and `terraform plan` says *No changes. Your infrastructure matches the configuration.*
5. **Protect it:** move state to a remote backend with locking and versioning, and add `*.tfstate*` to `.gitignore`.

> 💡 **What changed**
> 
> Same code, same AWS account, same engineer. The difference was understanding that Terraform's view of the world is the state file, not the cloud. Once Yuvan treated state as the precious, single source of truth, the duplicate problem could not happen again.

---

## 8. Common Myths

**✅ Pros**

- Reality: Terraform only manages objects recorded in state; everything else in the account is invisible to it.
- Reality: state holds secrets in plain text, so it needs encryption and tight access, never Git.
- Reality: state is updated through commands like apply, import and state mv, never by hand.
- Reality: losing state does not delete anything in the cloud; it makes Terraform forget, which can cause duplicates.

**❌ Cons**

- Myth: Terraform scans your whole cloud account on every plan.
- Myth: state is just a cache, so committing it to Git is harmless.
- Myth: editing the JSON is a quick way to fix problems.
- Myth: deleting the state file deletes your infrastructure.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping state only on a laptop | A lost or replaced laptop means lost state | Use a remote backend with versioning |
| Committing terraform.tfstate to Git | Secrets leak and merges corrupt state | Add *.tfstate* to .gitignore |
| Applying a plan full of creates on existing infra | Duplicates and name conflict errors | Stop and ask where the state went |
| Editing the JSON by hand | Broken serial or lineage, corrupted state | Use terraform state commands |
| Sharing one state file across unrelated stacks | Huge blast radius and slow plans | One state per stack and environment |

---

## 10. Interview Questions on This Topic

State questions show up in almost every Terraform interview because they reveal real hands on experience.

| Question | What a strong answer includes |
|---|---|
| What is Terraform state? | JSON mapping of addresses to real IDs and attributes, Terraform's source of truth |
| Why not just query the cloud? | Mapping, ownership, dependency order on destroy, performance |
| What are serial and lineage? | Serial counts writes, lineage identifies one state history |
| Why keep state out of Git? | Plain text secrets, no locking, merge conflicts |
| What happens if state is lost? | Nothing is deleted, but Terraform plans to recreate everything; recover from backup or import |

#### A weak answer and a strong one

> State is a file where Terraform stores the infrastructure details.

> State is Terraform's record of what it manages. It maps each address, like aws_instance.app[0], to a real ID and caches attributes, dependencies and outputs. Plan refreshes it against the cloud and diffs it with the code. It holds secrets in plain text, so I keep it in an encrypted, versioned remote backend with locking. I once saw a lost local state file make Terraform plan 23 creates for resources that already existed.

The strong answer covers what state stores, how plan uses it, how to protect it and a real failure, which is what interviewers are listening for.

---

## 11. Try This Today

You can look inside a real state file in ten minutes with no cloud account, using the built in `terraform_data` resource.

- **Step 1:** in an empty folder, write a main.tf with `resource "terraform_data" "app" { input = "payments-api" }` and an output that returns `terraform_data.app.output`.
- **Step 2:** run `terraform init`, `terraform apply -auto-approve`, then open `terraform.tfstate` and find version, serial, lineage, outputs and resources.
- **Step 3:** run `terraform apply -replace=terraform_data.app -auto-approve`. Compare the serial in `terraform.tfstate` and `terraform.tfstate.backup`, and check that the lineage stayed the same.
- **Step 4:** rename the state file to `old.tfstate` and run `terraform plan`. Watch Terraform plan to create something that already exists, just like Yuvan.

---

## 12. Key Takeaways

- State is a JSON record linking every resource address to a real object and its attributes.
- Terraform only manages what is in state; an empty state makes it plan to create everything again.
- Every plan reads state, refreshes it against the cloud and compares it with your code.
- Serial counts writes and lineage identifies one state history.
- State holds secrets in plain text, so keep it out of Git and read it with state list, state show and show -json.
- Next up is **State Locking**, which explains how Terraform stops two people from writing the same state at the same time.
