# What is the difference between a null_resource and a proper provider resource

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-null-resource-and-a-proper-provider-resource

#### **Interviewer:**

What is the actual difference between a null_resource and a proper provider resource?

#### **Himanshu:**

A proper provider resource maps directly to real infrastructure managed through that provider's actual API.

A null_resource has no real infrastructure behind it at all. It exists purely as a placeholder for attaching provisioner behavior or trigger logic.

#### **Interviewer:**

What does that difference mean for how each one behaves during a real plan and apply?

#### **Himanshu:**

- A proper resource's plan reflects real changes that will happen against actual infrastructure
- A null_resource's plan only reflects whether its trigger values changed
- Destroying a proper resource destroys real infrastructure while destroying a null_resource does nothing to any real system on its own

#### **Interviewer:**

Why does this distinction matter for correctly reasoning about a plan that includes a null_resource?

#### **Himanshu:**

Because seeing a null_resource marked for replacement does not mean any real infrastructure is being touched.

Understanding this distinction avoids unnecessary alarm when reviewing a plan that shows a null_resource change alongside real resource changes.

#### **Interviewer:**

Would a well designed configuration rely heavily on null_resource or is it more of an occasional tool?

#### **Himanshu:**

Generally more of an occasional tool for specific narrow needs rather than something a well designed configuration leans on heavily.

A configuration with many null_resource blocks scattered throughout is often a sign that some of that logic would be better served by a purpose built tool outside of Terraform entirely.

#### **Interviewer:**

Have you reviewed a plan and had to explain to someone that a null_resource change was not touching real infrastructure?

#### **Himanshu:**

Yes a teammate was initially alarmed seeing a resource marked for replacement in a plan until we clarified it was a null_resource whose triggers had simply changed.

Explaining that distinction clearly helped them correctly assess the plan's actual real risk rather than treating every marked replacement as equally significant regardless of what kind of resource it was.

It reinforced how important understanding the actual nature of each resource type in a plan is for accurate risk assessment during review.
