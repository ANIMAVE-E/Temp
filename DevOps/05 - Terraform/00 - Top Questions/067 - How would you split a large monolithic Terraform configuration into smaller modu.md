# How would you split a large monolithic Terraform configuration into smaller modules

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-split-a-large-monolithic-terraform-configuration-into-smaller-modules

#### **Interviewer:**

How would you split a large monolithic Terraform configuration into smaller modules?

#### **Himanshu:**

Identify logical groupings of resources that belong together. Networking compute storage and so on.

Extract each grouping into its own module with clear inputs and outputs while using moved blocks to avoid unnecessary destroy and recreate during the transition.

#### **Interviewer:**

What is the real risk of doing this kind of large refactor without careful planning?

#### **Himanshu:**

- Terraform might see resources as removed from one place and newly created in another
- This could trigger unintended destroy and recreate across a large portion of your infrastructure
- Using moved blocks during the refactor is what avoids this destructive outcome

#### **Interviewer:**

Would you try to do this entire refactor in one single large change or break it into smaller steps?

#### **Himanshu:**

Breaking it into smaller incremental steps is the safer approach. Extracting and verifying one logical grouping at a time.

Each step running a plan that shows zero unexpected changes confirms that specific extraction was done cleanly before moving on to the next one.

#### **Interviewer:**

How would you verify a large scale module extraction did not affect any real infrastructure?

#### **Himanshu:**

Running plan after each incremental step and confirming it shows no destroy or create operations. Only the internal state address changes from any moved blocks.

Doing this against a staging environment identical in structure to production first before ever attempting the same refactor against production itself adds a important extra layer of confidence.

#### **Interviewer:**

Have you performed a large scale module extraction on a real production configuration?

#### **Himanshu:**

Yes we split a sprawling single configuration file managing an entire application's infrastructure into separate networking compute and data modules.

We tested the extraction thoroughly against staging first using moved blocks and confirmed zero unexpected changes before applying the exact same refactor to production.

The whole migration completed without a single unintended resource being touched. Which validated that our careful incremental approach with moved blocks had been worth the extra planning effort.
