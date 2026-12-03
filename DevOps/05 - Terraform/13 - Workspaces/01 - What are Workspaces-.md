# What are Workspaces?

*Terraform › Workspaces*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-what-are-workspaces

Advik was a DevOps engineer at a food delivery startup in Hyderabad. The orders service ran on four EC2 instances behind a load balancer, all managed from one Terraform folder with its state in S3. Two weeks before a big cricket final, the product team asked for a full copy of the stack to run a load test of 20,000 orders a minute, without touching production.

Advik did what felt natural. Advik copied the whole folder to `orders-loadtest/`, changed the instance names, and ran `terraform plan`. The plan said *3 to add, 4 to change, 2 to destroy*. Something felt off. The copied folder still pointed at the same S3 key, so Terraform was reading production's state, and the plan would have renamed live servers and destroyed two of them during lunch hour, when the app takes about 900 orders a minute. Advik cancelled it with a racing heart.

A senior engineer looked at the screen and said one word: workspaces. This lesson explains what that word means.

![Map of this topic. A black header node, What are Workspaces?, points to six parts. One config, many states, the core idea. What it does not isolate, credentials, backend and code. The default workspace, you already have one. Advik's load test, a safe copy of prod. Where state lives, local folders and S3 prefixes. Interview questions, what they really ask.](../images/terraform-what-are-workspaces/1796030825925-155486312.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Workspace Is

> 💡 **In one line**
> 
> A Terraform workspace is a named state inside the same configuration and backend, so one set of .tf files can create and track several independent copies of the same infrastructure.

Terraform knows what it manages only through state. Point the same code at a different, empty state and Terraform believes nothing exists yet, so it creates a fresh copy. A workspace is simply a clean, built in way to keep several such states side by side and switch between them by name.

Your code stays the same. Your backend stays the same. Only the state file that plan and apply read and write changes. For Advik, that meant the load test copy could live in a `loadtest` workspace, while production stayed exactly where it was.

![One configuration, highlighted in yellow, with the same .tf files and the same backend, feeds three workspaces in a row. The default workspace uses the state key orders/app.tfstate and tracks 4 t3.large production servers. The loadtest workspace uses env:/loadtest/orders/app.tfstate and tracks 2 t3.medium load test servers. The staging workspace uses env:/staging/orders/app.tfstate and tracks staging servers that exist only in that state.](../images/terraform-what-are-workspaces/1796030827143-450666434.png)

*Same code, separate states. Each workspace tracks its own copy of the resources.*

> Same recipe, separate kitchens.

---

## 2. You Already Have One: default

Every Terraform configuration starts in a workspace called `default`, even if you have never typed the word workspace. All the state you have created so far lives in it. The outputs below come from Terraform 1.17 on a Mac; Linux prints the same text.

```bash
terraform workspace show
terraform workspace list
```

*show prints the current workspace. list prints all of them, with a star on the current one.*

```plaintext
default
* default
```

The `default` workspace is special in two ways. It always exists, and it can never be deleted. Many teams keep production in default for that reason, while others leave default empty and give every environment a clear name. Either works, as long as the team agrees.

---

## 3. Where Each Workspace Keeps Its State

Workspaces are a feature of the backend. The two you will meet most often store them like this.

#### Local backend

```bash
find . -name '*.tfstate' -o -name environment
```

*Run in a project folder after creating a second workspace called demo.*

```plaintext
./terraform.tfstate
./.terraform/environment
./terraform.tfstate.d/demo/terraform.tfstate
```

- **terraform.tfstate:** the state of the default workspace, in the usual place.
- **terraform.tfstate.d/NAME/:** one folder per extra workspace, each with its own state file.
- **.terraform/environment:** a tiny file holding the name of the current workspace. This is how Terraform remembers where you are between commands.

#### S3 backend

```hcl
terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "biryanibox-tfstate"
    key          = "orders/app.tfstate"
    region       = "ap-south-1"
    use_lockfile = true
  }
}
```

*Advik's backend. use_lockfile turns on S3 native locking, available from Terraform 1.10.*

```bash
aws s3 ls s3://biryanibox-tfstate --recursive
```

*Listing the bucket after the loadtest workspace was applied. Your dates and sizes will differ.*

```plaintext
2026-11-18 11:42:07      48213 env:/loadtest/orders/app.tfstate
2026-11-02 16:20:51      51877 orders/app.tfstate
```

The default workspace uses the key exactly as written. Every other workspace gets the prefix `env:/NAME/` in front of it. You can change that prefix with the `workspace_key_prefix` setting. The azurerm and gcs backends support workspaces in a similar way, each with its own naming rule.

---

## 4. Reading the Name with terraform.workspace

Inside your code, `terraform.workspace` returns the name of the current workspace. Use it to keep names unique and to size each copy differently.

```hcl
locals {
  sizes = {
    default  = { instance_type = "t3.large", count = 4 }
    loadtest = { instance_type = "t3.medium", count = 2 }
  }
  env = local.sizes[terraform.workspace]
}

resource "aws_instance" "orders_api" {
  count         = local.env.count
  ami           = var.orders_ami_id
  instance_type = local.env.instance_type

  tags = {
    Name        = "orders-api-${terraform.workspace}-${count.index}"
    Environment = terraform.workspace
  }
}
```

*One map holds the size of every copy. The workspace name picks the row.*

Indexing the map directly is deliberate. If someone creates a workspace that is not in the map, the plan fails early instead of guessing:

```plaintext
Error: Invalid index

  on sizes.tf line 6, in locals:
   6:   env = local.sizes[terraform.workspace]
    ├────────────────
    │ local.sizes is object with 2 attributes
    │ terraform.workspace is "qa"

The given key does not identify an element in this collection value.
```

> **Note**
> 
> You cannot use terraform.workspace inside the backend block. Backend settings are read before any expressions are evaluated, which is exactly why the backend adds the env:/ prefix for you.

---

## 5. How a Plan Picks Its State

Every plan and apply goes through the same short lookup before it compares anything.

![How a plan picks its state, in two rows. First row: you run terraform plan. Terraform reads the current workspace from the TF_WORKSPACE environment variable or from .terraform/environment, highlighted in yellow. The backend then finds the state path for that workspace. Second row: Terraform compares the code with that state only, in yellow, and produces a plan for one copy, in black, leaving the other workspaces untouched.](../images/terraform-what-are-workspaces/1796030828599-235631991.png)

*The workspace name decides which state is read. Everything after that is a normal plan.*

The `TF_WORKSPACE` environment variable wins over the saved file, which makes it handy in CI. A pipeline can run `TF_WORKSPACE=loadtest terraform plan` without ever calling `terraform workspace select`.

---

## 6. What a Workspace Does Not Isolate

This is where most confusion starts. A workspace separates state and nothing else.

- **Same credentials:** every workspace uses the same AWS profile or role, so it can reach the same account.
- **Same backend:** every workspace's state sits in the same bucket, readable by anyone who can read the bucket.
- **Same code version:** a change merged for loadtest is also in the code that production will plan next.
- **Same provider settings:** region and account stay the same unless your code reads them from the workspace name.

HashiCorp's documentation says CLI workspaces are not a good fit when deployments need separate credentials and access controls. Also note that HCP Terraform uses the word workspace for something bigger: there, each workspace has its own state, variables, run history and team permissions. Same word, different scope.

| Approach | What is separate | Good for |
|---|---|---|
| CLI workspaces | State only | Short lived copies, feature or load test stacks |
| Separate folders or root modules | State, backend key, variables, code path | Dev, staging and prod with different settings |
| Separate cloud accounts | Credentials, billing, blast radius | Production that must be locked down |
| HCP Terraform workspaces | State, variables, runs, permissions | Teams that want managed runs and access control |

---

## 7. Advik's Load Test, Done Properly

With the map in place, the load test took one afternoon and touched nothing in production.

1. **Go back to the original folder:** delete the copied `orders-loadtest/` folder.
2. **Create the workspace:** `terraform workspace new loadtest`. The new state is empty.
3. **Plan:** `terraform plan` shows only additions, nothing to change or destroy, and every name ends in loadtest.
4. **Apply and test:** the team ran the 20,000 orders a minute test against the copy for two days.
5. **Destroy:** `terraform destroy` inside loadtest removed only the copy.
6. **Clean up:** `terraform workspace select default`, then `terraform workspace delete loadtest`.

> 💡 **Why this was safe**
> 
> The danger in the copied folder was a shared state key hiding behind a different folder name. With a workspace, the separation is explicit: a different name means a different state path, and terraform workspace show tells you which one you are in before you apply.

The copy cost about ₹9,000 for two days, the load test found a connection pool limit that would have failed at around 14,000 orders a minute, and production never noticed a thing. On the night of the final the service handled its peak without an incident.

---

## 8. Common Myths

**✅ Pros**

- Reality: a workspace separates state only; credentials and backend are shared.
- Reality: every configuration already has a workspace called default.
- Reality: CLI workspaces and HCP Terraform workspaces are related but different things.
- Reality: workspaces shine for short lived copies; long lived prod usually gets its own folder or account.

**❌ Cons**

- Myth: a workspace is a fully isolated environment.
- Myth: you only have workspaces after running terraform workspace new.
- Myth: a workspace in HCP Terraform is exactly the same as a CLI workspace.
- Myth: every environment, including production, should be a workspace.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying a folder to get a new environment | The copy can share the same backend key and state | Use a workspace or change the key deliberately |
| Hardcoding resource names | Two workspaces clash on S3 bucket or IAM names | Add terraform.workspace to names |
| Applying without checking the workspace | Changes land in the wrong copy | Run terraform workspace show first, or show it in your prompt |
| Using lookup with a silent fallback | A typo in a workspace name builds a production sized copy | Index the map directly so unknown names fail |
| Trusting workspaces to protect prod | Anyone with the same credentials can switch to it | Keep prod in its own account or folder |

---

## 10. Interview Questions on This Topic

Workspaces come up whenever an interviewer asks how you manage several environments with Terraform.

| Question | What a strong answer includes |
|---|---|
| What is a Terraform workspace? | A named state for the same config and backend; default always exists |
| Where is workspace state stored? | terraform.tfstate.d locally; env:/NAME/ prefix in S3, set by workspace_key_prefix |
| How does code know the workspace? | terraform.workspace, used in names, tags and maps |
| Would you use workspaces for prod? | Usually not; they share credentials and backend, so prod gets its own folder or account |
| CLI vs HCP Terraform workspaces? | CLI separates state only; HCP adds variables, runs and permissions |

#### A weak answer and a strong one

> Workspaces are used to create different environments like dev and prod in Terraform.

> A workspace is a separate state for the same configuration and backend. Locally it lives under terraform.tfstate.d, and in S3 under an env:/ prefix. I use terraform.workspace in names and a size map so copies do not clash. They do not separate credentials, so I use them for short lived copies like a load test, and keep production in its own account and root module.

The strong answer explains the mechanism, shows how state is laid out and draws a clear line around what workspaces should not be trusted with.

---

## 11. Try This Today

This needs no cloud account and takes about 10 minutes. Put this `main.tf` in an empty folder.

```hcl
resource "terraform_data" "env" {
  input = "hello from ${terraform.workspace}"
}

output "message" {
  value = terraform_data.env.output
}
```

- **Apply in default:** run `terraform init` and `terraform apply`, and note the message.
- **Add a workspace:** run `terraform workspace new demo` and apply again. The message now says demo.
- **Look at the files:** run `find . -name '*.tfstate' -o -name environment` and `cat .terraform/environment`.
- **Override it:** run `TF_WORKSPACE=default terraform output` and see the default message while demo is still selected.

```plaintext
Created and switched to workspace "demo"!

You're now on a new, empty workspace. Workspaces isolate their state,
so if you run "terraform plan" Terraform will not see any existing state
for this configuration.
...
Outputs:

message = "hello from demo"
```

---

## 12. Key Takeaways

- A workspace is a named state for the same configuration and backend.
- Every configuration starts in a workspace called default, which can never be deleted.
- Locally, extra workspaces live in terraform.tfstate.d; in S3 they sit under an env:/ prefix.
- terraform.workspace lets code keep names unique and size each copy.
- Workspaces do not separate credentials or backends, so production usually deserves its own folder or account.
- Next up is **Create Workspace**, which walks through terraform workspace new, its flags and naming rules in detail.
