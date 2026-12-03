# What is an implicit dependency versus an explicit depends_on

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-an-implicit-dependency-versus-an-explicit-depends-on

#### **Interviewer:**

What is the actual difference between an implicit dependency and an explicit depends_on?

#### **Himanshu:**

An implicit dependency is inferred automatically whenever one resource references another resource's attribute.

An explicit depends_on manually declares a dependency that Terraform could not otherwise infer from any attribute reference.

#### **Interviewer:**

Why does Terraform prefer implicit dependencies as the default mechanism rather than always requiring explicit declarations?

#### **Himanshu:**

- Implicit dependencies stay accurate automatically as configuration changes
- They require no manual maintenance since the reference itself is the source of truth
- Explicit depends_on can silently become stale if the underlying reason for it is forgotten or changes

#### **Interviewer:**

Given that risk of becoming stale why would explicit depends_on ever be necessary?

#### **Himanshu:**

Because some dependencies exist at a level Terraform cannot see through attribute references alone.

Something like an IAM permission needing to exist before an action that relies on it succeeds. Even though no attribute of one resource directly references the other.

#### **Interviewer:**

What would you document or communicate when adding an explicit depends_on to help avoid it becoming a forgotten stale dependency later?

#### **Himanshu:**

A clear comment explaining exactly why that dependency exists since it is not otherwise obvious from the code alone.

Without that context a future engineer might remove it during a cleanup pass without understanding it was protecting against a ordering problem.

#### **Interviewer:**

Have you had to add an explicit depends_on and document why to prevent it from being accidentally removed later?

#### **Himanshu:**

Yes we added one between an IAM role and a Lambda function that used it since the actual function code referenced the role only by name string rather than through Terraform's own attribute reference.

Without a comment explaining that hidden reliance someone later might have removed it thinking it was redundant since no attribute reference seemed to justify it.

Adding that clear comment right next to the depends_on made the reasoning obvious to anyone reading the code afterward without needing to dig through git history to understand it.
