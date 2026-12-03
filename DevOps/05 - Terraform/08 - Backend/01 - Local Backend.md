# Local Backend

*Terraform › Backend*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-local-backend

Saanvi was the only DevOps engineer at a small edtech startup in Indore. Over two months Saanvi had written Terraform code for the staging environment: one VPC with its subnets, four EC2 instances, an RDS database, a load balancer and its security groups. Twenty one resources in all, built from a MacBook, and the code lived in a private GitHub repository. Everything worked, so nobody asked where Terraform kept its memory.

Then the MacBook went in for a battery repair. On a borrowed laptop Saanvi cloned the repository, ran `terraform init` and then `terraform apply` to change one instance type. The plan said *Plan: 21 to add, 0 to change, 0 to destroy*. Saanvi was in a hurry and typed yes. The database and the load balancer failed because those names already existed, but a second VPC with its subnets and security groups and four new EC2 instances were created next to the old ones. They ran for six days and added about ₹5,000 to the AWS bill before anyone spotted them.

The cause was one file, `terraform.tfstate`, sitting on the MacBook at the repair shop. It was in `.gitignore`, so the clone never had it. Saanvi had been using the **local backend** all along without knowing it. This lesson explains exactly what it does, where its files go, and how to use it safely.

![Map of this topic. At the top is Local Backend. Below it are six parts in two rows inside a dashed box. Top row: the default backend, state on your own disk, in yellow. Files it writes, tfstate and backup. Explicit config, path and workspace_dir. Bottom row: locking on one machine, the lock.info file, in yellow. Workspaces and reading, tfstate.d and remote_state. And interview questions, what they really ask, in grey.](../images/terraform-local-backend/1796030188760-1706479.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Local Backend Actually Is

> 💡 **In one line**
> 
> The local backend is the default Terraform backend that stores state as a plain JSON file on the disk of the machine running Terraform, and locks it with an operating system file lock so two runs on that same machine cannot write at once.

Every Terraform project has a backend, even if you never write one. A backend decides two things: where the state file lives and how it is locked. When there is no `backend` block and no `cloud` block in your configuration, Terraform uses the local backend automatically.

The state file is Terraform's memory. It maps `aws_instance.web` in your code to `i-0b7c41d9e2a5f3801` in AWS. Without it, Terraform thinks nothing exists yet and plans to create everything from scratch. That is exactly the *21 to add* Saanvi saw on the borrowed laptop.

> The local backend is not a weak backend. It is a single machine backend, and trouble starts only when a second machine gets involved.

---

## 2. What Happens on Disk When You Apply

Here is the full flow of one `terraform apply` with the local backend.

![Flow of one apply on the local backend in two rows. Top row from left to right: terraform apply on your laptop, then take an operating system file lock which writes a lock.info file, highlighted in yellow, then read terraform.tfstate from the folder. Bottom row: call cloud APIs to create, update or delete, then save the old copy as terraform.tfstate.backup, highlighted in yellow, then write the new state and release the lock, shown in black.](../images/terraform-local-backend/1796030190531-212323458.png)

*The backup file always holds the state from just before the latest write.*

After a first apply, list the project folder. On a Mac with an AWS project the output looks like this; your sizes and dates will differ.

```bash
ls -la
```

*List every file, including hidden ones, in the Terraform project folder.*

```plaintext
drwxr-xr-x   9 saanvi  staff    288 Nov 28 11:42 .
drwxr-xr-x   3 saanvi  staff     96 Nov 28 10:05 ..
drwxr-xr-x   3 saanvi  staff     96 Nov 28 10:06 .terraform
-rw-r--r--   1 saanvi  staff   1406 Nov 28 10:06 .terraform.lock.hcl
-rw-r--r--   1 saanvi  staff   2214 Nov 28 10:05 main.tf
-rw-r--r--   1 saanvi  staff    389 Nov 28 10:05 outputs.tf
-rw-r--r--   1 saanvi  staff  31877 Nov 28 11:42 terraform.tfstate
-rw-r--r--   1 saanvi  staff  31120 Nov 28 11:41 terraform.tfstate.backup
-rw-r--r--   1 saanvi  staff    612 Nov 28 10:05 variables.tf
```

- **terraform.tfstate:** the current state. This is the file that matters most.
- **terraform.tfstate.backup:** the previous version, written just before the latest change. It appears from the second write onward.
- **.terraform/:** downloaded providers and modules. It does not hold your state when you use the default local backend.
- **.terraform.lock.hcl:** the provider dependency lock file. It pins provider versions and has nothing to do with state locking. Commit this one to Git.

---

## 3. Inside terraform.tfstate

State is plain JSON. You can read it, but never edit it by hand. The top of a real state file looks like this, written by Terraform after an apply.

```bash
head -12 terraform.tfstate
```

```plaintext
{
  "version": 4,
  "terraform_version": "1.14.3",
  "serial": 17,
  "lineage": "7f268400-4f90-31c7-88c8-38e21d8e16f5",
  "outputs": {
    "alb_dns_name": {
      "value": "staging-alb-1786543210.ap-south-1.elb.amazonaws.com",
      "type": "string"
    }
  },
  "resources": [
```

| Field | What it means | Why you care |
|---|---|---|
| version | Format of the state file itself | Changes only with big Terraform releases |
| terraform_version | Version that last wrote this state | An older CLI may refuse to read it |
| serial | Goes up by one on every write | Tells you which of two copies is newer |
| lineage | A UUID set when the state was first created | Two files with different lineage are unrelated states |
| resources | Every managed and data resource with all attributes | Holds secrets like database passwords in plain text |

Use the CLI to read state instead of opening the JSON. `terraform state list` shows resource addresses, `terraform show` prints everything in readable form, and `terraform state pull` prints the raw JSON from whichever backend is configured.

---

## 4. Configuring the Local Backend Explicitly

You can write the local backend out by name. This is useful when you want state in a known folder, or a different file per environment, while staying on one machine.

```hcl
terraform {
  backend "local" {
    path          = "state/staging.tfstate"
    workspace_dir = "state/workspaces"
  }
}
```

*`path` sets the state file for the default workspace. `workspace_dir` sets where other workspaces keep theirs.*

Changing the backend block always needs `terraform init` again. If state already exists in the old location, add `-migrate-state` so Terraform copies it across instead of starting empty.

```bash
terraform init -migrate-state
```

```plaintext
Initializing the backend...
Backend configuration changed!

Terraform has detected that the configuration specified for the backend
has changed. Terraform will now check for existing state in the backends.

Successfully configured the backend "local"! Terraform will automatically
use this backend unless the backend configuration changes.
```

When you write a backend block, init also records the backend settings in `.terraform/terraform.tfstate`. Despite the name, that small file holds only the backend configuration, not your resources. On Terraform 1.14 it looks like this.

```plaintext
{
  "version": 3,
  "terraform_version": "1.14.3",
  "backend": {
    "type": "local",
    "config": {
      "path": "state/staging.tfstate",
      "workspace_dir": "state/workspaces"
    },
    "hash": 388188182
  }
}
```

> **Note**
> 
> The old `-state`, `-state-out` and `-backup` flags on plan and apply are legacy options that work only with the local backend. Prefer the `path` setting in a backend block so every run uses the same file without anyone remembering a flag.

---

## 5. Locking on One Machine

Many people believe the local backend has no locking. It does. During a write operation Terraform holds an operating system file lock on the state file and writes the lock details into a hidden file named `.terraform.tfstate.lock.info`. A second run in the same folder is refused.

This is what a second `terraform plan` prints while an apply is still running in another terminal on the same Mac.

```plaintext
Error: Error acquiring the state lock

Error message: resource temporarily unavailable
Lock Info:
  ID:        f63614b1-9af2-1b08-74f0-4173109555f4
  Path:      terraform.tfstate
  Operation: OperationTypeApply
  Who:       saanvi@Saanvis-MacBook-Air.local
  Version:   1.14.3
  Created:   2026-11-28 06:13:39.818213 +0000 UTC
  Info:

Terraform acquires a state lock to protect the state from being written
by multiple users at the same time. Please resolve the issue above and try
again. For most commands, you can disable locking with the "-lock=false"
flag, but this is not recommended.
```

```bash
terraform plan -lock-timeout=60s
```

*Wait up to 60 seconds for the lock instead of failing straight away.*

Two limits matter. First, the lock protects only that one file on that one disk. A teammate's laptop has its own file and its own lock, so nothing stops two people applying at once. Second, `terraform force-unlock` is meant for remote backends. Because the local lock belongs to the operating system, it disappears when the Terraform process exits, even after a crash. Running force-unlock against a local lock just prints `Failed to unlock state: LocalState not locked`.

---

## 6. Workspaces and Reading Another Local State

With the default local backend, the `default` workspace uses `terraform.tfstate` in the project folder. Every other workspace gets its own file under `terraform.tfstate.d`.

```bash
terraform workspace new dev
terraform apply
find . -name '*.tfstate*' -not -path './.terraform/*'
```

```plaintext
Created and switched to workspace "dev"!
...
./terraform.tfstate
./terraform.tfstate.backup
./terraform.tfstate.d/dev/terraform.tfstate
```

One project can also read outputs from another project's local state with the `terraform_remote_state` data source. The name says remote, but it works with the local backend too.

```hcl
data "terraform_remote_state" "network" {
  backend = "local"

  config = {
    path = "../network/terraform.tfstate"
  }
}

output "vpc_id" {
  value = data.terraform_remote_state.network.outputs.vpc_id
}
```

*Reads only the root module outputs of the network project. The path is relative to the folder you run Terraform from.*

This works only while both folders sit on the same machine, which is one more sign that local state belongs to one person.

---

## 7. When Local Is Enough and When It Is Not

![Decision diagram. At the top, in yellow, the question: who runs apply on this infrastructure? Three answers below it in one row: only you on one laptop while learning, a short lab destroyed the same day, and a teammate or CI on more than one machine. The first two lead to a black box saying the local backend is fine, keep the file backed up. The third leads to a black box saying use a remote backend, shared, locked and versioned.](../images/terraform-local-backend/1796030192272-772836798.png)

*The number of machines that run apply decides the backend, not the size of the project.*

| Situation | Local backend? | Reason |
|---|---|---|
| Learning Terraform on your laptop | Yes | Zero setup, instant feedback |
| A lab you destroy the same evening | Yes | Nothing to protect after destroy |
| A module test that creates and destroys | Yes | State lives only for the test run |
| Staging that two people change | No | Each laptop gets its own copy of the truth |
| Anything a CI pipeline applies | No | Runners start clean and lose the file |
| Production with database passwords | No | Plain text secrets on a laptop disk |

---

## 8. Saanvi's Fix, Done Properly

When the MacBook came back, Saanvi cleaned up in under an hour.

1. **Recover the truth:** copied `terraform.tfstate` from the repaired MacBook into the project folder.
2. **Check it:** ran `terraform plan`, which now said *No changes* for all 21 original resources.
3. **Find the extras:** the borrowed laptop's state listed only the duplicate VPC, subnets, security groups and four instances, so `terraform state list` there showed exactly what to remove.
4. **Remove them:** ran `terraform destroy` on the borrowed laptop with its own state, which deleted only the duplicates.
5. **Make the location explicit:** added a `backend "local"` block with `path = "state/staging.tfstate"` and kept a dated copy after every apply.
6. **Plan the next step:** agreed with the CTO that staging would move to a shared remote backend before a second engineer joined.

> 💡 **The real lesson**
> 
> Saanvi's code was fine. The plan was honest too: 21 to add on an environment that already existed was a loud warning. The local backend did exactly what it promises. It kept state on one disk, and Saanvi ran Terraform from a different disk.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: the local backend locks state with an OS file lock on that machine.
- Reality: .terraform.lock.hcl pins provider versions and belongs in Git.
- Reality: the local backend is a sound choice for solo learning and short labs.
- Reality: sensitive values are hidden in output but stored in plain text in state.

**❌ Cons**

- Myth: the local backend has no locking at all.
- Myth: .terraform.lock.hcl is the state lock and should be ignored.
- Myth: real engineers never use the local backend.
- Myth: marking a variable sensitive keeps it out of the state file.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing terraform.tfstate to Git | Secrets leak and merges corrupt state | Ignore *.tfstate and *.tfstate.* in .gitignore |
| Applying from a fresh clone | Terraform plans to create everything again | Read the plan; a large add count on live infra means missing state |
| Deleting the .backup file to tidy up | You lose the only rollback copy | Leave it, and keep your own dated copies |
| Editing the JSON by hand | Broken serial or attributes, failed plans | Use terraform state mv, rm and import |
| Keeping shared staging on local state | Two copies drift and resources get orphaned | Move to a remote backend before a second person joins |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the default Terraform backend? | Local, used when no backend or cloud block exists, state in terraform.tfstate |
| Does the local backend lock state? | Yes, an OS file lock on that machine only, not across laptops |
| What is terraform.tfstate.backup? | The previous state, written just before each new write |
| Where do workspace states go locally? | terraform.tfstate.d/NAME/terraform.tfstate, or workspace_dir |
| Why not keep state in Git? | Plain text secrets, no locking, merge conflicts corrupt it |

#### A weak answer and a strong one

> The local backend stores the state file on your computer. It is not good for teams.

> The local backend is the default when there is no backend or cloud block. It writes terraform.tfstate in the working folder, keeps the previous copy as terraform.tfstate.backup, and locks with an OS file lock, so it is safe for one machine. It cannot share or lock across machines and keeps secrets in plain text, so I use it for labs and move shared environments to a remote backend. I once saw a fresh clone plan 21 creates on a live staging stack because the state was on another laptop.

The strong answer corrects the common no locking myth, names the real files and ends with a failure the candidate understood. That invites the follow up questions an interviewer wants to ask.

---

## 11. Try This Today

Everything below is free and creates nothing in any cloud. It uses `terraform_data`, a resource built into Terraform, so no provider download is needed.

- **Set up:** create a folder with a `main.tf` holding one `resource "terraform_data" "demo" { input = "hello" }` block, then run `terraform init` and `terraform apply`.
- **Inspect:** run `ls -la`, then `head -12 terraform.tfstate`. Note the serial and lineage.
- **Watch the backup appear:** change the input to `"hello again"`, apply again, and compare the serial in both files.
- **See the lock:** add a `local-exec` provisioner running `sleep 20`, start an apply, and run `terraform plan` in a second terminal.
- **Move it:** add a `backend "local"` block with a new `path` and run `terraform init -migrate-state`.

---

## 12. Key Takeaways

- The local backend is the default and stores state as JSON on the disk of the machine running Terraform.
- Each write keeps the previous state as terraform.tfstate.backup; workspaces live under terraform.tfstate.d.
- It does lock, with an OS file lock, but only for runs on that same machine.
- State holds secrets in plain text, so never commit it and never edit it by hand.
- A big add count on infrastructure that already exists means Terraform cannot see its state.
- Next up is **Remote Backend**, which moves state off one laptop into shared, locked and versioned storage that a whole team and its pipelines can use.
