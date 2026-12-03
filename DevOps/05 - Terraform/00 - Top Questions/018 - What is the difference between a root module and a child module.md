# What is the difference between a root module and a child module

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-root-module-and-a-child-module

#### **Interviewer:**

What is the actual difference between a root module and a child module?

#### **Himanshu:**

The root module is the top level configuration directory you run Terraform commands against directly.

A child module is anything called from that root or from another module through a module block.

#### **Interviewer:**

Can a child module itself call further child modules of its own?

#### **Himanshu:**

Yes modules can nest arbitrarily deep. A child module calling another module makes that one a grandchild relative to the root.

Terraform handles this nesting transparently. Each module still only sees its own inputs and outputs regardless of how deep it sits in that hierarchy.

#### **Interviewer:**

What stays scoped to just one module versus what is visible across the whole configuration?

#### **Himanshu:**

- Resource names are scoped to the module they are defined in
- Variables and locals are also scoped to their own module
- Only explicitly declared outputs are visible to whatever module called it

#### **Interviewer:**

Why does that scoping matter for keeping a large configuration maintainable?

#### **Himanshu:**

Because it prevents naming collisions between resources defined in completely different modules.

Two modules can both have a resource named main without any conflict since each one lives in its own isolated namespace within the overall configuration.

#### **Interviewer:**

Have you worked with a deep module hierarchy and found it either helpful or confusing?

#### **Himanshu:**

Yes on one project a network module called a subnet module which itself called a route table module. Three levels deep.

It was clean to reason about since each module had a clear single responsibility. Though tracing a specific value's origin sometimes required following through all three layers to find where it originated.

That tradeoff between clean separation and traceability is honestly something worth weighing deliberately rather than nesting modules just because you can.
