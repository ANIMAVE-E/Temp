# What is the difference between a module composed of many resources and a single large resource block

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-module-composed-of-many-resources-and-a-single-large-resource-block

#### **Interviewer:**

What is the actual difference between a module composed of many resources and one single large resource block?

#### **Himanshu:**

A module bundles multiple related resources together behind a clean reusable interface with defined inputs and outputs.

A single resource block only ever represents one specific resource. It cannot bundle several related resources into one reusable unit.

#### **Interviewer:**

Why would a team reach for a module rather than just calling several individual resource blocks directly wherever needed?

#### **Himanshu:**

- A module lets you package a proven pattern once and reuse it consistently everywhere
- It hides internal implementation details behind a clean interface consumers do not need to understand
- Updating the module's internals automatically benefits every place that consumes it

#### **Interviewer:**

Does using a module add any real overhead compared to just writing individual resource blocks directly?

#### **Himanshu:**

A small amount of indirection since consumers need to understand the module's interface rather than seeing every resource directly.

For a pattern used more than once that tradeoff is almost always worth it. For something truly one off direct resource blocks can be simpler and clearer.

#### **Interviewer:**

How would you decide whether something deserves to become its own module versus staying as plain resource blocks?

#### **Himanshu:**

Reuse across more than one place is usually the clearest signal a module is worth the investment.

Extracting a module purely for organizational tidiness without reuse can add indirection without delivering much real benefit in return.

#### **Interviewer:**

Have you made this call between extracting a module versus keeping plain resource blocks for a real piece of infrastructure?

#### **Himanshu:**

Yes for our standard application deployment pattern used across a dozen different services we extracted it into a well defined module since the reuse was significant.

For a one off piece of infrastructure specific to a single unique service we kept it as plain resource blocks directly since extracting a module for something used exactly once would not have delivered real benefit.

That distinction between reuse and one off need was the actual deciding factor each time rather than a blanket policy applied the same way everywhere.
