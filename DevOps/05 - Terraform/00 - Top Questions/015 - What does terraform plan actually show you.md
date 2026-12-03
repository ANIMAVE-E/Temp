# What does terraform plan actually show you

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-does-terraform-plan-actually-show-you

#### **Interviewer:**

What does terraform plan show you in its output?

#### **Himanshu:**

A detailed list of every resource that would be created updated or destroyed if you ran apply right now.

It uses symbols like plus for create tilde for update in place and minus for destroy so you can scan the summary quickly.

#### **Interviewer:**

How does it decide whether a change is an in place update versus a full destroy and recreate?

#### **Himanshu:**

Based on whether the specific attribute you changed is mutable according to that resource type's provider schema.

Some attributes can be updated live through the provider API. Others fundamentally require the resource to be recreated because the underlying platform does not support changing them in place.

#### **Interviewer:**

What are the actual symbols and their meanings that show up in a typical plan output?

#### **Himanshu:**

- A plus sign means the resource will be created
- A tilde means an in place update
- A minus sign means the resource will be destroyed
- A minus and plus together means destroy and recreate

#### **Interviewer:**

Beyond the resource level summary what other useful information does plan output surface?

#### **Himanshu:**

It shows the specific attribute level diff for each changing resource. Not just that something changed but exactly which fields and their old versus new values.

It also shows a summary count at the bottom totaling how many resources will be added changed or destroyed across the entire run.

#### **Interviewer:**

Have you caught something important just from reading that summary count at the bottom of a plan?

#### **Himanshu:**

Yes a plan once showed a destroy count far higher than anything we expected for what we thought was a small targeted change.

Digging into the detailed diff revealed an accidental change to a shared module input that was cascading destruction across dozens of unrelated resources.

That summary count alone was the first signal something was seriously wrong before we ever got deep into reading the full detailed diff.
