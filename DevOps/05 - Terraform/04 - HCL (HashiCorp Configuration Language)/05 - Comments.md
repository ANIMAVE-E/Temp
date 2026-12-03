# Comments

*Terraform › HCL (HashiCorp Configuration Language)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-comments

Saanvi joined a quick commerce startup in Pune as its second DevOps engineer. The Terraform repo had 64 `.tf` files, 3 environments and not a single comment. In the second week a teammate opened a cleanup pull request. One security group rule allowed port 8443 from a strange looking IP range, nobody on the team recognised it, and it looked like a leftover from some old experiment. The rule was deleted, the plan looked clean, and the change went out at 7:40 PM.

At 7:52 PM the order dashboard started turning red. The payment partner sent UPI confirmations from exactly that IP range, and now they were being dropped at the firewall. For 50 minutes customers paid, money left their accounts, and orders stayed stuck on "payment pending". Around 2,300 orders needed manual reconciliation the next morning. The rule had been added eight months earlier by an engineer who had since left, and the only record of why lived in that engineer's memory.

Two lines of text above the rule would have stopped the whole thing. This lesson is about those two lines: how comments work in HCL, what Terraform does with them, and what a comment can and cannot do for you.

![Map of this topic. A black header node labelled Comments points to six parts. Three comment styles: hash, double slash and slash star. The commented out trap, where plan says destroy. What the parser does, it drops every comment. Saanvi's repo, a 50 minute outage. Explain the why, with tickets, owners and reasons. And interview questions, what they really ask.](../images/terraform-comments/1796029889784-797324517.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Comment Is in HCL

> 💡 **In one line**
> 
> A comment in HCL is text that the Terraform parser skips completely, so it exists only for the humans who read the code and has zero effect on plan, apply or state.

HCL, the HashiCorp Configuration Language, is what you write in every `.tf` file. Like most languages, it lets you leave notes for other people. Terraform reads your files, throws the comments away before it builds its picture of your infrastructure, and then works only with the blocks, arguments and expressions that remain.

That sounds trivial, but it has two big consequences. A comment can never change what Terraform creates. And anything you *turn into* a comment disappears from Terraform's view, which can be far more dangerous than it looks. Both ideas get their own section below.

---

## 2. The Three Comment Styles

HCL supports three ways to write a comment. All three are valid in any `.tf` file.

```hcl
# Mumbai region keeps customer data inside India
provider "aws" {
  region = "ap-south-1"
}

// Same meaning as the hash style, but not idiomatic
locals {
  team = "payments"
}

/*
  A block comment can span many lines.
  Use it for a longer note, such as a file header.
*/
locals {
  environment = "prod" # inline comment after a value
  owner       = "platform"
}
```

*Hash and double slash run to the end of the line. Slash star opens a block comment that ends at the next star slash.*

| Style | Scope | When to use it |
|---|---|---|
| `# text` | From the hash to the end of the line | The default. Use it for almost every comment |
| `// text` | From the slashes to the end of the line | Valid, but not idiomatic. Formatting tools may convert it to # |
| `/* text */` | Everything between the markers, across lines | Long explanations or a header at the top of a file |
| Inline `# text` | After a value on the same line | Short notes like units or a ticket number |

The HashiCorp style guide calls `#` the default comment style. Pick it and stay with it, so a reviewer scanning a pull request sees one pattern everywhere.

Block comments do not nest. If you write `/* outer /* inner */ still */`, the first `*/` closes the comment and the leftover text becomes a syntax error. A block comment that is never closed is also an error, and Terraform points at the line where it starts.

---

## 3. What Terraform Does With Comments

When you run `terraform validate`, `plan` or `apply`, every file in the working directory goes through the HCL parser first. The parser splits the text into tokens, drops every comment token, and passes the rest on.

![Flow from top to bottom. main.tf on disk holds code plus comments. The HCL parser reads tokens line by line. Comments are dropped, the hash, double slash and slash star kinds are all skipped, shown in yellow. What is left becomes the configuration model of blocks, arguments and expressions. At the bottom, in black, terraform plan gives the same result with or without comments.](../images/terraform-comments/1796029891035-208895782.png)

*Comments are gone before Terraform builds its model, so plan and state never see them.*

- **Plan output:** never shows comments. Adding or editing a comment gives `No changes`.
- **State file:** has no trace of comments. Only real attribute values are stored.
- **Strings:** are not comments. A `#` inside quotes, like `"https://example.com/#pricing"`, is ordinary text.
- **Heredocs:** keep their content as text. The `#!/bin/bash` line inside a `user_data` heredoc is part of the script, not an HCL comment.

#### How terraform fmt treats comments

`terraform fmt` keeps every comment and only fixes spacing around it. Inline comments get lined up with each other. On Terraform 1.x the check looks like this; the file name will be yours.

```bash
terraform fmt -check -diff
```

*`-check` exits with a non zero code if any file needs formatting, and `-diff` prints what would change.*

```plaintext
main.tf
--- old/main.tf
+++ new/main.tf
@@ -1,4 +1,4 @@
 locals {
   region = "ap-south-1" # Mumbai
-  port = 443 # HTTPS only
+  port   = 443          # HTTPS only
 }
```

---

## 4. Comments in JSON Configuration

Terraform also accepts files ending in `.tf.json`, usually written by scripts or other tools. JSON has no comment syntax, so Terraform treats an object property named `"//"` as a comment and ignores it.

```json
{
  "//": "Generated by the onboarding script, do not edit by hand",
  "locals": {
    "//": "Region is fixed by the data residency rule",
    "region": "ap-south-1"
  },
  "output": {
    "region": {
      "value": "${local.region}"
    }
  }
}
```

*The `"//"` key works at the top level and inside blocks.*

If you generate Terraform from Python or Go code, writing a `"//"` property is the only way to leave a note that travels with the generated file.

---

## 5. Writing Comments That Explain Why

The code already says *what* it does. A good comment says *why*, especially when the reason is invisible from the code. This is the rule Saanvi's team later wrote into their pull request template.

```hcl
resource "aws_vpc_security_group_ingress_rule" "upi_callbacks" {
  security_group_id = aws_security_group.api.id
  description       = "UPI callbacks from payment partner"

  # The payment partner sends UPI callbacks only from this range.
  # Removing it stops all payment confirmations. See PAY-1182.
  # Owner: payments team, ask in #payments-oncall before changing.
  cidr_ipv4   = "203.0.113.0/24"
  from_port   = 8443
  to_port     = 8443
  ip_protocol = "tcp"
}
```

*The comment gives the reason, the impact, a ticket and an owner. The `description` argument also shows up in the AWS console.*

Notice the `description` argument. A comment lives only in Git, while `description` is stored on the real AWS rule, so someone clicking around the console sees it too. Use both when the reason matters. In the same way, the `description` argument on a `variable` or `output` block is what documentation tools read, so prefer it over a comment for anything a module user needs to know.

```hcl
resource "aws_instance" "api" {
  # Pinned on purpose. Newer images ship a different Java version
  # that failed our /health check on 12 Aug. Revisit after INFRA-390.
  ami           = "ami-0abc1234def567890"
  instance_type = "t3.medium"
}
```

*Without this comment, the next person will "upgrade" the AMI and repeat the outage.*

| Weak comment | Useful comment |
|---|---|
| `# create instance` | `# t3.medium, t3.small ran out of memory during GC in load test` |
| `# security group rule` | `# Partner callback range, see PAY-1182, owner payments` |
| `# set to 3` | `# 3 replicas, one per AZ in ap-south-1` |
| `# TODO fix later` | `# TODO(INFRA-412): move to a module after the Q3 freeze` |

---

## 6. The Commented Out Resource Trap

Because comments vanish before Terraform builds its model, commenting out a resource block is exactly the same as deleting it. Terraform does not see a "paused" resource. It sees a resource in state that is no longer in configuration, and its job is to make reality match the configuration.

![Two rows. Top row from left to right: a block is commented out, aws_instance.reports. The configuration no longer has it because the parser sees nothing. The state still has it, a real server in AWS, shown in yellow. Bottom row: plan says 1 to destroy because it is not in configuration, shown in yellow, leading to the fix in black: restore the block, or add a removed block.](../images/terraform-comments/1796029892327-163879372.png)

*Commenting out a block reads as delete. State still remembers the real resource, so plan proposes to destroy it.*

```hcl
# resource "aws_instance" "reports" {
#   ami           = "ami-0abc1234def567890"
#   instance_type = "t3.large"
# }
```

Run a plan after this change against an AWS account where the server exists. The output looks like this, trimmed; your ids will differ.

```plaintext
Terraform will perform the following actions:

  # aws_instance.reports will be destroyed
  # (because aws_instance.reports is not in configuration)
  - resource "aws_instance" "reports" {
      - ami           = "ami-0abc1234def567890" -> null
      - id            = "i-0a1b2c3d4e5f67890" -> null
      - instance_type = "t3.large" -> null
    }

Plan: 0 to add, 0 to change, 1 to destroy.
```

If you really want Terraform to stop managing a resource without deleting it, Terraform 1.7 and later give you a `removed` block. Delete the resource block and add this instead.

```hcl
removed {
  from = aws_instance.reports

  lifecycle {
    destroy = false
  }
}
```

```plaintext
 # aws_instance.reports will no longer be managed by Terraform, but will not be destroyed
 # (destroy = false is set in the configuration)

Plan: 0 to add, 0 to change, 0 to destroy.

Warning: Some objects will no longer be managed by Terraform
```

> **Note**
> 
> To stop paying for a server for a while, change its real settings instead, for example stop it through a schedule or scale an Auto Scaling group to zero. Commenting out the block deletes the server and everything on its root disk.

---

## 7. Saanvi's Repo, Fixed Properly

After the UPI outage, Saanvi did not try to comment all 64 files in one go. Instead the team agreed on a small routine that took about two hours of work in the first week.

1. **Restore the rule:** revert the cleanup commit and apply. Payments recover within a minute of the apply finishing.
2. **Write the why:** add a `#` comment and a `description` to every firewall rule that allows a public IP range, each with a ticket and an owner.
3. **Mark pinned values:** every hard coded AMI, engine version or instance size gets a one line reason.
4. **Ban the pause trick:** the pull request template now says that commented out resources are deletes, and reviewers reject them.
5. **Track TODOs:** every TODO must carry a ticket id, and a weekly check lists them.
6. **Keep formatting automatic:** CI runs `terraform fmt -check` so comment alignment never becomes a review argument.

```bash
grep -rn --include='*.tf' -E '(#|//) *TODO' . | grep -v 'TODO(' || echo "every TODO has a ticket"
```

*Lists TODO comments that have no ticket id in brackets. Run it from the repo root.*

```plaintext
./envs/prod/network.tf:41:  # TODO remove after migration
./modules/rds/main.tf:12:# TODO tune this
```

> 💡 **What changed**
> 
> The Terraform code did not change at all. Every plan after the comment work said No changes. What changed was that the next engineer to touch the payment rule would read the reason, the ticket and the owner before deleting anything.

---

## 8. Common Myths

**✅ Pros**

- Reality: comments are removed by the parser and never affect plan, apply or state.
- Reality: commenting out a resource block is the same as deleting it, and plan will propose a destroy.
- Reality: a secret in a comment is still a secret in Git history, forever.
- Reality: good comments explain why; the code itself already explains what.

**❌ Cons**

- Myth: a long comment slows Terraform down or changes the plan.
- Myth: commenting out a block pauses the resource safely.
- Myth: a password in a comment is fine because Terraform ignores it.
- Myth: every line of Terraform needs a comment above it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Commenting out a resource to pause it | Next apply destroys the real resource | Change its settings, or use a removed block with destroy = false |
| Leaving a stale comment after a change | Readers trust the comment and make wrong decisions | Update or delete the comment in the same commit |
| Putting keys or passwords in comments | Anyone with repo access, now or later, can read them | Use a secrets manager and sensitive variables |
| Mixing #, // and /* */ everywhere | Code looks inconsistent and harder to scan | Use # by default, /* */ only for long notes |
| Nesting block comments | The first */ ends the comment and the rest breaks parsing | Use # on each line when commenting out code with /* */ inside |

---

## 10. Interview Questions on This Topic

Comments sound too basic for an interview, but the follow ups test whether you understand how Terraform thinks about configuration and state.

| Question | What a strong answer includes |
|---|---|
| Which comment styles does HCL support? | #, // and /* */, with # as the idiomatic default |
| Do comments appear in plan or state? | No, the parser drops them before Terraform builds the configuration |
| What happens if you comment out a resource? | Plan shows a destroy because the resource is in state but not in configuration |
| How do you stop managing a resource without deleting it? | A removed block with lifecycle destroy = false, or terraform state rm on older versions |
| How do you comment in a .tf.json file? | Use a property named "//", which Terraform ignores |

#### A weak answer and a strong one

> Terraform supports hash and double slash comments. Comments are ignored so they do not matter much.

> HCL supports #, // and /* */ comments, and # is the idiomatic style. The parser drops them, so they never reach plan or state. That is why commenting out a resource is really a delete: state still has it, config does not, and plan shows a destroy. If I want Terraform to forget a resource without deleting it, I use a removed block with destroy = false. In my last team we also required a ticket and owner in comments on firewall rules after an unexplained rule was removed by mistake.

The strong answer connects a simple syntax question to state, plan and a real habit from work, which is exactly where the interviewer wanted to go.

---

## 11. Try This Today

This exercise needs only the Terraform CLI. It uses the built in `terraform_data` resource, so there is no cloud account and no cost.

- **Set up:** create a folder with a `main.tf` holding `resource "terraform_data" "demo" { input = "hello" }`, then run `terraform init` and `terraform apply`.
- **Add comments:** write one comment in each of the three styles and run `terraform plan`. Confirm it says `No changes`.
- **Break it:** write a nested block comment and run `terraform validate`. Read the error and the line it points at.
- **See the trap:** put `#` in front of every line of the resource and run `terraform plan`. Read the destroy line and the reason in brackets.
- **Fix it:** replace the commented block with a `removed` block using `destroy = false` and plan again.

---

## 12. Key Takeaways

- HCL has three comment styles: `#`, `//` and `/* */`. Use `#` by default.
- The parser drops comments, so they never change plan, apply or state.
- Commenting out a resource is a delete. Use a `removed` block if you only want Terraform to forget it.
- Good comments explain why, with a ticket and an owner, and the `description` argument carries the reason into the cloud console.
- Never put secrets in comments, and update comments in the same commit as the code.
- Next up is **Types**, which explains the string, number, bool and collection types every Terraform value carries and how type checks catch mistakes before plan.
