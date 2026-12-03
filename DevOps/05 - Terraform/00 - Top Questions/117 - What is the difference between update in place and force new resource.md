# What is the difference between update in place and force new resource

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-update-in-place-and-force-new-resource

#### **Interviewer:**

What is the actual difference between an update in place and a forced new resource in a Terraform plan?

#### **Himanshu:**

An update in place modifies the existing resource directly without ever destroying it.

A forced new resource means the existing one gets destroyed and a brand new one gets created to take its place.

#### **Interviewer:**

How does a plan indicate to you which of these two outcomes a given change will cause?

#### **Himanshu:**

- A tilde symbol next to a resource typically indicates an in place update
- A combination of minus and plus symbols together indicates a forced replacement
- The plan's detailed output also explicitly calls out which specific attribute triggered that replacement

#### **Interviewer:**

Why does that explicit callout of which attribute triggered the replacement matter for reviewing a plan carefully?

#### **Himanshu:**

Because it tells you exactly why the replacement is happening. Not just that it is happening at all.

Understanding the actual root cause lets you decide whether that replacement is expected and acceptable or whether it points at a mistake worth reconsidering before applying.

#### **Interviewer:**

Would you treat every forced replacement in a plan the same way regardless of what resource it affects?

#### **Himanshu:**

No not. A forced replacement on a stateless disposable resource is far less concerning than one on something holding important data.

Reviewing the actual resource type and its real world implications matters more than treating every replacement symbol in a plan as equally alarming.

#### **Interviewer:**

Have you had to explain this distinction between in place update and forced replacement to someone reviewing a plan for the first time?

#### **Himanshu:**

Yes a newer team member was initially alarmed seeing the destroy and create symbols together in a plan for what they assumed was a minor tag change.

Walking through the plan's detailed output together showed exactly which specific attribute had triggered that forced replacement and why it was expected for that particular resource type.

It became a useful teaching moment for understanding that not every symbol in a plan carries the same real world risk or urgency.
