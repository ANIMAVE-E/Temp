# What is the difference between count and for_each

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-count-and-for-each

#### **Interviewer:**

What is the actual difference between count and for_each in Terraform?

#### **Himanshu:**

Count creates a fixed number of resource copies indexed numerically starting from zero.

For_each creates one resource per item in a map or set indexed by a meaningful key rather than a plain number.

#### **Interviewer:**

Why does that indexing difference matter when you later remove an item from the middle of the list?

#### **Himanshu:**

- With count removing a middle item shifts every subsequent index down by one
- Terraform then sees that shift as destroying and recreating every resource after the removed one
- With for_each removing one key only affects that specific resource since keys are not positional

#### **Interviewer:**

Can you give a concrete example of how that count based shifting problem would show up in a real plan?

#### **Himanshu:**

Say count creates three servers from a list and you remove the second item from that list.

The third server which was index two shifts down to index one. Terraform sees that as destroying the old index one and index two and creating new ones in their place even though logically only one server should have been removed.

#### **Interviewer:**

Given that risk why would anyone still choose count over for_each?

#### **Himanshu:**

For simple cases where you just need N identical copies and the list itself is never expected to change order or have items removed from the middle.

For anything where the underlying list of items could realistically change over time for_each is almost always the safer and more predictable choice.

#### **Interviewer:**

Have you been burned by count's shifting index behavior in a real configuration?

#### **Himanshu:**

Yes removing one server from the middle of a count based list triggered an unexpected destroy and recreate of every server after it in that list.

Nobody had intended for those other servers to be touched at all and it caused a brief unplanned outage before we understood what had happened.

We migrated that configuration to for_each afterward and never had that specific class of surprise again since removing one item only ever affected that exact item going forward.
