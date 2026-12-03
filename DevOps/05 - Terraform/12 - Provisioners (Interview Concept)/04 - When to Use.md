# When to Use

*Terraform › Provisioners (Interview Concept)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-when-to-use

Aarav joined a travel booking company in Jaipur as its second platform engineer. On day three, a pull request landed with yet another `remote-exec` block, this one installing the CloudWatch agent on the search servers. Aarav ran a quick search through the Terraform repo and counted 14 provisioner blocks across 6 modules. A full apply from the pipeline took 26 minutes, and three incidents in the last quarter had started with a provisioner, including a search node that was tainted and replaced in the middle of a Diwali sale.

The easy reaction was a rule: no more provisioners, ever. But some of those 14 blocks were doing jobs nothing else in the stack could do, like releasing a paid licence seat when a node was destroyed. Deleting them blindly would have cost the company about ₹18,000 a month in seats that never got released. Aarav needed a way to decide, block by block, which ones were wrong and which ones were simply the right tool.

This lesson is that decision process. You already know how `remote-exec`, `file` and `local-exec` work. Now the question is when to reach for them at all.

![Map of this topic. At the top is When to Use, shown in black. Below it are six parts in a dashed box: the real question, the right tool for the step. Four questions, a quick decision path. Handing off to Ansible, local-exec done right. Cleanup and one offs, destroy time steps, CDN invalidation and actions. Aarav's audit, 14 blocks down to 3. And interview questions, what they really ask.](../images/terraform-when-to-use/1796031666312-89518235.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Real Question Behind When to Use

> 💡 **In one line**
> 
> Use a provisioner only for a step that must happen at the moment a resource is created or destroyed, that no provider resource, machine image, boot time config or pipeline step can handle, and that is safe to run exactly once.

HashiCorp's documentation calls provisioners a last resort. Last resort does not mean never. It means you check the other options first, in a fixed order, and only fall through to a provisioner when none of them fits.

The useful way to think about it is to ask what the step is *tied to*. If it is tied to what runs inside a server, it belongs to the image or the boot config. If it is tied to an API object, it belongs to a provider resource. If it is tied to every release, it belongs to CI. A provisioner is for steps tied to a resource's birth or death, and nothing else.

> Do not ask whether a provisioner can do it. Ask whether anything else should.

---

## 2. Four Questions Before You Write a Provisioner

Aarav turned the decision into four questions and put them in the team's pull request template. Answer them in order and stop at the first yes.

![Decision path from top to bottom. It starts with a step to automate, found in a provisioner, shown in black. First question: does a provider resource exist for it? If yes, use the resource. If no, next question: is it work inside the server? If yes, use an image or cloud-init. If no, next question: does it run on every deploy? If yes, make it a CI pipeline step. If no, and the step is tied to create or destroy, a provisioner is fine, on terraform_data or as an action, highlighted in yellow.](../images/terraform-when-to-use/1796031668099-556992813.png)

*Fall through the questions in order. Most steps stop long before the last box.*

1. **Is there a provider resource for it?** Creating a Postgres role, a Kubernetes namespace or a DNS record all have real resources. A resource shows up in plan and is tracked in state.
2. **Does it belong inside the server?** Packages and agents go into a Packer image. Per server values go into user_data with cloud-init. Ongoing changes go to Ansible or AWS Systems Manager.
3. **Does it run on every deploy?** Uploading a build, running migrations or smoke tests belong in the CI pipeline, where they run each time and have their own logs and retries.
4. **Is it tied to create or destroy, with no API?** Then a provisioner is reasonable. Put it on a `terraform_data` resource so you control exactly when it reruns.

---

## 3. Where a Provisioner Is the Right Call

After the audit, every block that survived matched one of these patterns. They are the cases experienced teams accept in production.

| Situation | Why a provisioner fits | Typical form |
|---|---|---|
| Hand new servers to a config tool | The tool needs the new IPs, which exist only after create | local-exec running ansible-playbook |
| Release something external on destroy | No provider exists and the step must happen before deletion | local-exec with when = destroy |
| One off call after a change | A single API call, not a lasting object | local-exec, or a Terraform action |
| Legacy machine with no image or boot config | Nothing else can reach inside it | remote-exec, kept small and checked |
| Labs and prototypes | Speed matters more than repeatability | Any, removed before production |

Notice that only one row uses `remote-exec`. In real stacks, the provisioners that survive review are almost always `local-exec`, because they run on the CI runner and need no SSH path into the server.

---

## 4. Handing a New Server to Ansible

The travel company's search cluster used Ansible for its tuned search config. Terraform creates the instances; Ansible needs their private IPs. This is a classic hand off, and Aarav kept it, but moved it off the instances and onto a `terraform_data` resource.

```hcl
resource "terraform_data" "ansible_bootstrap" {
  triggers_replace = aws_instance.search[*].id

  provisioner "local-exec" {
    command     = "ansible-playbook -i '${join(",", aws_instance.search[*].private_ip)},' playbooks/search.yml"
    working_dir = "${path.module}/../ansible"
  }
}
```

*Runs once after the search instances exist, and again whenever any instance ID changes.*

- **triggers_replace:** the list of instance IDs. Replace one node and the list changes, so this resource is replaced and the playbook runs again.
- **join plus a trailing comma:** turns the IPs into an inline Ansible inventory like `10.20.1.14,10.20.2.37,`. The trailing comma tells Ansible it is a host list, not a file.
- **working_dir:** where the command runs, so the playbook path stays short.

Why not put it inside each `aws_instance`? Because a failure there taints the instance and the next apply destroys a healthy server. On `terraform_data`, a failed playbook only taints this small resource, and the next apply simply runs the playbook again. This output is from the GitLab runner, trimmed; your IPs and IDs will differ.

```plaintext
terraform_data.ansible_bootstrap: Creating...
terraform_data.ansible_bootstrap: Provisioning with 'local-exec'...
terraform_data.ansible_bootstrap (local-exec): Executing: ["/bin/sh" "-c" "ansible-playbook -i '10.20.1.14,10.20.2.37,10.20.3.52,' playbooks/search.yml"]
terraform_data.ansible_bootstrap (local-exec): PLAY RECAP *********************************************************************
terraform_data.ansible_bootstrap (local-exec): 10.20.1.14                 : ok=11   changed=7    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
terraform_data.ansible_bootstrap (local-exec): 10.20.2.37                 : ok=11   changed=7    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
terraform_data.ansible_bootstrap (local-exec): 10.20.3.52                 : ok=11   changed=7    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
terraform_data.ansible_bootstrap: Creation complete after 1m38s [id=6b1f0a4e-93c2-7d15-a8e0-2f4c91d7b305]
```

---

## 5. Destroy Time Cleanup and One Off Calls

#### Releasing a licence seat

The search engine was licensed per node by a vendor with no Terraform provider. Each node registered its own seat when the software started, but nothing released the seat when a node went away, so the company kept paying for it. Releasing it just before destroy is exactly what destroy time provisioners are for.

```hcl
resource "terraform_data" "license_seat" {
  count = var.search_node_count
  input = aws_instance.search[count.index].id

  provisioner "local-exec" {
    when    = destroy
    command = "./scripts/license-seat.sh release ${self.input}"
  }
}
```

*A destroy time provisioner can only refer to self, count.index and each.key, so the instance ID comes in through input.*

```bash
#!/usr/bin/env bash
set -euo pipefail

action="$1"
instance_id="$2"
: "${LICENSE_API_TOKEN:?set LICENSE_API_TOKEN first}"

case "$action" in
  register) method="POST" ;;
  release) method="DELETE" ;;
  *)
    echo "usage: $0 register|release INSTANCE_ID" >&2
    exit 2
    ;;
esac

curl -fsS -X "$method" \
  -H "Authorization: Bearer ${LICENSE_API_TOKEN}" \
  "https://licenses.vendor.example/v1/seats/${instance_id}"
echo "seat ${action} done for ${instance_id}"
```

*scripts/license-seat.sh. The token comes from a masked CI variable, never from the Terraform code.*

> **Note**
> 
> Destroy time provisioners run only while their block is still in the configuration. If you delete the whole resource block, Terraform destroys it without running them. To retire one safely, set the count to 0 and apply first, then remove the block.

#### Invalidating the CDN after a release

The static booking pages sat behind CloudFront. After each new release version, the cache had to be invalidated. An invalidation is a one off request, not an object you keep, so there is no lasting resource for it.

```hcl
resource "terraform_data" "invalidate_cdn" {
  triggers_replace = [var.release_version]

  provisioner "local-exec" {
    command = "aws cloudfront create-invalidation --distribution-id ${var.distribution_id} --paths '/*'"
  }
}
```

*Runs once per release version. The runner needs the AWS CLI and permission for cloudfront:CreateInvalidation.*

Terraform 1.14 added **actions** for exactly this kind of job, and the AWS provider ships an action for CloudFront invalidations. An action is a typed, provider backed operation instead of a shell string, so arguments are validated and no CLI is needed on the runner.

```hcl
action "aws_cloudfront_create_invalidation" "site" {
  config {
    distribution_id = var.distribution_id
    paths           = ["/*"]
  }
}

resource "terraform_data" "release" {
  input = var.release_version

  lifecycle {
    action_trigger {
      events  = [after_create, after_update]
      actions = [action.aws_cloudfront_create_invalidation.site]
    }
  }
}
```

*Validated with Terraform 1.17 and the AWS provider 6.x. When an action exists for your step, prefer it over local-exec.*

---

## 6. Where a Provisioner Is the Wrong Call

These were the other 11 blocks in Aarav's repo, and where each job went.

| What the provisioner did | Problem | Where it belongs |
|---|---|---|
| Installed nginx, node exporter, CloudWatch agent (6 blocks) | Slow applies, fails on apt locks, never updates old servers | Packer image |
| Copied env files onto servers (2 blocks) | Changes never reached running servers | user_data with cloud-init |
| Created Postgres roles with psql | Not in plan, broke when the password rotated | postgresql provider resources |
| Ran kubectl apply for a namespace | Not tracked in state, no drift detection | kubernetes_namespace resource |
| Ran aws s3 sync to upload the site | Needed on every deploy, not only on create | CI pipeline step |

---

## 7. Aarav's Audit, Step by Step

Aarav did not rewrite everything in one go. Each block got its own small pull request, with the four questions answered in the description.

![Result of the audit from top to bottom. 14 provisioner blocks found in the repo, shown in black, split two ways. On the left, 11 replaced by Packer, cloud-init, providers and CI. On the right, 3 kept, as local-exec on terraform_data, highlighted in yellow. Both lead to the result, shown in black: apply time down from 26 minutes to 7.](../images/terraform-when-to-use/1796031670150-373734686.png)

*Most blocks moved to better homes. A few earned their place and stayed.*

1. Search the repo with `grep -rn 'provisioner "' modules/` and list every block with what it does.
2. Run the four questions on each one and record the answer in a table in the pull request.
3. Move package installs into a Packer image first, because that removes the most apply time.
4. Swap API style scripts for real provider resources, importing existing objects with `import` blocks.
5. Move per deploy work into the GitLab pipeline.
6. Move the surviving provisioners onto `terraform_data` with explicit `triggers_replace`.

```bash
grep -rn 'provisioner "' modules/ | awk -F'provisioner ' '{print $2}' | sort | uniq -c
```

*Counts provisioner types across the repo. Run it in the root of your Terraform repo.*

```plaintext
   2 "file" {
   5 "local-exec" {
   7 "remote-exec" {
```

*What Aarav saw before the audit. After it, only three local-exec blocks remained.*

> 💡 **What changed for Aarav**
> 
> The team did not ban provisioners. They made each one justify itself. Eleven blocks moved to Packer, cloud-init, provider resources and CI. Three local-exec blocks stayed on terraform_data: the Ansible hand off, the licence seat and the CDN invalidation, which later became an action. Apply time fell from 26 minutes to 7, and the next quarter had no provisioner incidents.

---

## 8. Common Myths

**✅ Pros**

- Reality: last resort means check other options first, and a few real cases remain.
- Reality: most good provisioners are local-exec on a CI runner, not remote-exec over SSH.
- Reality: on terraform_data, triggers_replace decides exactly when a step reruns.
- Reality: changing terraform_data input alone updates it in place and does not rerun its provisioners.

**❌ Cons**

- Myth: provisioners are banned, so any use is a mistake.
- Myth: if you must use a provisioner, remote-exec is the normal choice.
- Myth: you cannot control when a provisioner runs again.
- Myth: changing any argument on terraform_data reruns its provisioners.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting a hand off step inside aws_instance | A failed script taints and replaces a healthy server | Use a separate terraform_data resource |
| Shelling out when a resource exists | Not in plan, no drift detection, breaks on rotation | Use the provider resource and import it |
| Deleting a block with a destroy provisioner | The cleanup never runs | Set count to 0 and apply, then remove the block |
| Using provisioners for per deploy work | Runs only on create, so releases are skipped | Put it in the CI pipeline |
| Hardcoding tokens in the command string | Secrets end up in logs and in Git | Read them from CI variables in the script |

---

## 10. Interview Questions on This Topic

This is a judgement question. Interviewers want to hear a decision process, not a rule.

| Question | What a strong answer includes |
|---|---|
| When would you use a provisioner? | Only for create or destroy tied steps with no resource, image, boot config or CI option |
| Give a valid example | Ansible hand off, releasing an external licence on destroy, a CDN invalidation |
| Why local-exec over remote-exec? | Runs on the runner, needs no SSH or open port, failures do not touch the server |
| Why use terraform_data? | A failure taints only it, and triggers_replace controls reruns |
| What is a Terraform action? | A provider backed one off operation from Terraform 1.14, triggered by resource lifecycle events |

#### A weak answer and a strong one

> Provisioners are bad practice, so I never use them. I would use Ansible instead.

> I treat them as a last resort with a checklist: is there a provider resource, does it belong in the image or cloud-init, does it run every deploy and belong in CI. If none fits and the step is tied to create or destroy, I use local-exec on a terraform_data resource with triggers_replace. In my last team we cut 14 provisioner blocks to 3, kept an Ansible hand off and a destroy time licence release, and brought apply time from 26 minutes to 7.

The weak answer sounds confident but cannot handle the follow up, "so how did you release the licence seat?" The strong answer gives a process, real exceptions and a measured result.

---

## 11. Try This Today

See create and destroy time provisioners and `triggers_replace` in action in five minutes. It needs no cloud account, because `terraform_data` is built into Terraform.

```hcl
variable "build_id" {
  type    = string
  default = "b1"
}

resource "terraform_data" "handoff" {
  input            = var.build_id
  triggers_replace = [var.build_id]

  provisioner "local-exec" {
    command = "echo created ${self.input} >> events.log"
  }

  provisioner "local-exec" {
    when    = destroy
    command = "echo destroyed ${self.input} >> events.log"
  }
}
```

*main.tf in an empty folder.*

1. Run `terraform init` and `terraform apply -auto-approve`.
2. Apply again and notice nothing runs, because nothing changed.
3. Run `terraform apply -auto-approve -var build_id=b2` and watch the destroy step run before the create step.
4. Run `terraform destroy -auto-approve`, then `cat events.log`.
5. Bonus: remove the `triggers_replace` line, start fresh, and change only `build_id`. The resource updates in place and nothing new is written to the log.

```plaintext
created b1
destroyed b1
created b2
destroyed b2
```

*events.log after step 4, from a run with Terraform 1.17 on macOS.*

---

## 12. Key Takeaways

- Use a provisioner only for a step tied to create or destroy that nothing else can handle and that is safe to run once.
- Ask four questions in order: provider resource, image or cloud-init, CI pipeline, and only then a provisioner.
- Good provisioners are usually local-exec on terraform_data, with triggers_replace controlling reruns.
- Destroy time cleanup for systems with no provider is a fair use; remember the block must still exist when the destroy runs.
- Terraform actions, from version 1.14, are a cleaner option for one off operations when your provider offers one.
- Next up is **Why Provisioners are Discouraged**, which goes deep on what breaks when provisioners are overused: hidden plans, drift, taint and open SSH ports.
