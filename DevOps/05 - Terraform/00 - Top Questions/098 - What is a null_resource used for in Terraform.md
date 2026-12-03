# What is a null_resource used for in Terraform

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-null-resource-used-for-in-terraform

#### **Interviewer:**

What is a null_resource used for in Terraform?

#### **Himanshu:**

A resource with no actual real infrastructure behind it. Used purely as a hook for running provisioners or triggering actions based on changes elsewhere.

It exists specifically to give you a place to attach behavior that does not naturally belong to any infrastructure resource.

#### **Interviewer:**

What are some concrete real world use cases where a null_resource makes sense?

#### **Himanshu:**

- Running a local script whenever a specific set of input values changes
- Triggering a notification or webhook as part of an apply
- Grouping together a set of provisioners without needing to attach them to any real resource

#### **Interviewer:**

How does a null_resource know when to trigger its associated behavior again on a later apply?

#### **Himanshu:**

Through a triggers argument specifying which values it should watch for changes.

Whenever any of those tracked values change Terraform treats the null_resource as needing to be recreated. Which is what causes its associated provisioner to run again.

#### **Interviewer:**

Given that provisioners themselves are already discouraged does a null_resource inherit that same caution?

#### **Himanshu:**

Yes even more so since it exists purely to attach provisioner behavior with no real infrastructure backing it at all.

Anywhere a null_resource with a provisioner feels necessary is often a signal to reconsider whether a purpose built tool would handle that need more reliably.

#### **Interviewer:**

Have you used a null_resource for something and later replaced it with a better alternative?

#### **Himanshu:**

Yes we used one to trigger a local script whenever a specific configuration value changed. Which worked but was fragile whenever the triggers list did not perfectly capture every relevant dependency.

We eventually replaced that pattern with a dedicated CI step outside of Terraform entirely that ran on its own clear explicit trigger condition rather than depending on null_resource's somewhat indirect triggers mechanism.

It was a good lesson that null_resource is useful for quick simple cases but is not always the most robust long term solution for something that deserves its own dedicated tooling.
