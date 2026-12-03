# What is policy as code and how does it apply to Terraform

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-policy-as-code-and-how-does-it-apply-to-terraform

#### **Interviewer:**

What is policy as code and how does it apply to Terraform?

#### **Himanshu:**

Writing organizational rules as machine enforceable code rather than relying purely on documentation and manual review.

Applied to Terraform this means a plan gets automatically checked against those rules before it is ever allowed to apply.

#### **Interviewer:**

What kinds of rules do teams enforce this way rather than relying on manual review alone?

#### **Himanshu:**

- Requiring specific tags on every resource for cost tracking
- Blocking public access on storage buckets by default
- Restricting which instance types or regions are allowed
- Enforcing encryption settings on anything holding sensitive data

#### **Interviewer:**

Why would automated policy enforcement be more reliable than relying purely on human reviewers catching these same issues?

#### **Himanshu:**

Because a human reviewer can miss something buried in a large plan. Especially under time pressure or reviewer fatigue.

An automated policy check runs the exact same rule consistently every single time regardless of how large or how late in the day that particular plan happens to be.

#### **Interviewer:**

Does policy as code replace the need for human review entirely or does it work alongside it?

#### **Himanshu:**

It works alongside human review rather than replacing it. Policy checks catch objective rule violations while humans still catch things requiring judgment.

A well designed pipeline uses both together. Automated policy for the objective rules and human review for anything requiring real contextual judgment.

#### **Interviewer:**

Have you adopted policy as code for a real Terraform pipeline and what did it catch that manual review had been missing?

#### **Himanshu:**

Yes we added a policy blocking any storage bucket from being created without encryption explicitly enabled.

It immediately caught several pull requests that manual review had missed since encryption settings were easy to overlook in a larger otherwise unremarkable plan.

That single automated check closed a real security gap that had been slipping through manual review for longer than we would have liked to admit.
