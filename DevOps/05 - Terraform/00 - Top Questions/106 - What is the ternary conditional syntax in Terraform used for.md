# What is the ternary conditional syntax in Terraform used for

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-ternary-conditional-syntax-in-terraform-used-for

#### **Interviewer:**

What is the ternary conditional syntax in Terraform used for?

#### **Himanshu:**

Computing a value based on a condition. Selecting between two alternatives depending on whether that condition is true or false.

It follows the classic condition then true value else false value pattern found in many programming languages.

#### **Interviewer:**

What are some concrete real world examples where you might reach for this ternary syntax?

#### **Himanshu:**

- Choosing a different instance size based on whether the environment is production or not
- Toggling a count value between zero and one for conditional resource creation
- Selecting between two different tag sets depending on a boolean input

#### **Interviewer:**

Does Terraform's ternary syntax support nesting one ternary inside another for more complex conditions?

#### **Himanshu:**

Technically yes but it hurts readability quickly as nesting grows.

For anything beyond a simple two way choice a lookup against a map or a more structured conditional expression is usually clearer than a deeply nested ternary chain.

#### **Interviewer:**

Why would readability matter enough here to avoid deeply nesting ternary expressions even though the syntax technically supports it?

#### **Himanshu:**

Because a deeply nested ternary is hard for anyone other than the original author to parse correctly at a glance.

Configuration code gets read far more often than it gets written. Prioritizing clarity for future readers over cleverness in the original expression is worth it.

#### **Interviewer:**

Have you refactored a confusing nested ternary into something clearer in a real configuration?

#### **Himanshu:**

Yes a configuration had a nested ternary choosing between three different instance sizes based on two separate conditions which was hard to read correctly at a glance.

Refactoring it into a simple lookup map keyed by environment name made the same logic dramatically clearer. Anyone could immediately see exactly which environment mapped to which instance size.

It reinforced that just because the ternary syntax could technically express something complex did not mean it was the clearest way to express it.
