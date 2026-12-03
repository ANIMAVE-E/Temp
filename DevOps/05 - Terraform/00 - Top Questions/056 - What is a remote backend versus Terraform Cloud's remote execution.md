# What is a remote backend versus Terraform Cloud's remote execution

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-remote-backend-versus-terraform-clouds-remote-execution

#### **Interviewer:**

What is the actual difference between a remote backend and Terraform Cloud's remote execution?

#### **Himanshu:**

A remote backend just stores state remotely. The actual plan and apply commands still run on your own local machine or CI runner.

Terraform Cloud's remote execution runs plan and apply itself on Terraform Cloud's own infrastructure. Not just storing the resulting state remotely.

#### **Interviewer:**

Why would running operations remotely rather than just storing state remotely matter for a real team?

#### **Himanshu:**

- Every apply runs in a consistent controlled environment regardless of who triggers it
- Sensitive credentials needed for apply never need to live on individual engineers' local machines
- Centralized logging captures every single run automatically in one place

#### **Interviewer:**

What would be a real risk of only using a remote backend for state without also using remote execution?

#### **Himanshu:**

Each engineer's local machine or CI runner environment could differ slightly. Leading to subtly inconsistent behavior between different people's applies.

Credentials needed to apply changes would also need to exist wherever that apply happens to run from. Which is a larger credential exposure surface than a single centralized execution environment.

#### **Interviewer:**

Does using remote execution change anything about how a developer interacts with Terraform day to day?

#### **Himanshu:**

The core commands stay largely the same though the actual plan and apply execution happens remotely rather than locally when using Terraform Cloud's workflow.

You typically see a link to view that remote run's progress and output through Terraform Cloud's own interface rather than watching it directly in your local terminal.

#### **Interviewer:**

Have you migrated from just remote state to full remote execution and what benefit did it deliver?

#### **Himanshu:**

Yes we moved from an S3 backend with applies running through our own CI runners to Terraform Cloud's full remote execution.

It eliminated a class of subtle inconsistency issues we had occasionally seen between different CI runner environments producing slightly different plan output.

It also meant our cloud credentials only needed to exist within Terraform Cloud's own execution environment rather than being distributed across every CI runner that might need to run an apply.
