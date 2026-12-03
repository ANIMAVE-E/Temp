# How would you enforce tagging standards across all Terraform managed resources

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-enforce-tagging-standards-across-all-terraform-managed-resources

#### **Interviewer:**

How would you enforce tagging standards across all Terraform managed resources?

#### **Himanshu:**

Combining a shared local value defining standard tags with a policy check that blocks any resource missing required tags.

The local value makes correct tagging easy to apply consistently. The policy check catches anything that still slips through without it.

#### **Interviewer:**

Why would you need both the convenience mechanism and the enforcement check rather than just relying on one alone?

#### **Himanshu:**

- A shared local value alone still relies on every engineer remembering to use it
- A policy check alone without a convenient mechanism makes compliance feel like unnecessary friction
- Together they make doing the right thing easy while still catching anyone who forgot

#### **Interviewer:**

What would a concrete tagging local value look like in practice for a real configuration?

#### **Himanshu:**

A local combining a base set of mandatory tags like owner and environment with any resource specific tags merged on top.

Every resource block then references that local for its tags argument rather than each one defining tags independently and inconsistently.

#### **Interviewer:**

Why does consistent tagging matter enough to justify this level of enforcement effort?

#### **Himanshu:**

Because tags are how many organizations track cost ownership and compliance across potentially thousands of resources.

Untagged or inconsistently tagged resources become difficult to attribute to the right team or cost center. Especially once an environment grows large.

#### **Interviewer:**

Have you rolled out this kind of tagging enforcement and what problem did it solve for your organization?

#### **Himanshu:**

Yes before enforcement roughly a third of our resources had inconsistent or missing owner tags. Making cost attribution difficult during budget reviews.

Rolling out both the shared tagging local and a policy check blocking untagged resources brought that compliance rate to essentially one hundred percent within a couple of months.

Our finance team specifically thanked us for that improvement since cost attribution reports finally became reliable rather than requiring manual investigation for every untagged resource.
