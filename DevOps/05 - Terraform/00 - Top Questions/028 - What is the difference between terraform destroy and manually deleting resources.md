# What is the difference between terraform destroy and manually deleting resources

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-terraform-destroy-and-manually-deleting-resources

#### **Interviewer:**

What is the actual difference between terraform destroy and manually deleting resources through the cloud console?

#### **Himanshu:**

Terraform destroy removes resources in a way that keeps state accurately in sync with what exists afterward.

Manually deleting a resource through the console leaves Terraform's state believing it still exists. Creating drift immediately.

#### **Interviewer:**

What happens the next time you run plan after manually deleting a resource that Terraform still believes exists?

#### **Himanshu:**

- Terraform detects the resource is missing during its refresh step
- It proposes recreating that resource to match the configuration
- This can be surprising if you intended for that resource to stay deleted

#### **Interviewer:**

Why does terraform destroy go through the same planning process as apply rather than just deleting things immediately?

#### **Himanshu:**

Because destroying infrastructure deserves the exact same careful review as creating or updating it.

A destroy plan shows you precisely what will be removed before it happens. Giving you a chance to catch an unintended destroy target before it is too late to stop.

#### **Interviewer:**

Is there ever a legitimate reason to manually delete something that Terraform manages rather than using destroy?

#### **Himanshu:**

Rarely. Maybe during an emergency where Terraform itself is unavailable and something absolutely must be removed immediately.

Even then reconciling state afterward through terraform state rm or a refresh would be a necessary cleanup step to avoid leaving lingering drift behind.

#### **Interviewer:**

Have you dealt with the aftermath of someone manually deleting a Terraform managed resource?

#### **Himanshu:**

Yes someone deleted a security group directly through the console during an emergency without going through Terraform.

The next plan showed Terraform proposing to recreate it which was the correct and expected behavior once we understood what had happened.

We let Terraform recreate it to restore consistency between state and reality rather than leaving that drift unresolved indefinitely.
