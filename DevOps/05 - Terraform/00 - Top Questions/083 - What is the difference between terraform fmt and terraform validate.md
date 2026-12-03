# What is the difference between terraform fmt and terraform validate

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-terraform-fmt-and-terraform-validate

#### **Interviewer:**

What is the actual difference between terraform fmt and terraform validate?

#### **Himanshu:**

Terraform fmt reformats your configuration files to follow standard style conventions. Purely cosmetic.

Terraform validate checks that your configuration is syntactically correct and internally consistent. Nothing about actual real infrastructure or provider state.

#### **Interviewer:**

Does terraform fmt change any real behavior of your configuration or just how it looks?

#### **Himanshu:**

- It only affects formatting like indentation and spacing
- It never changes the actual meaning or logic of your configuration
- Running it is always safe with zero functional risk

#### **Interviewer:**

What kinds of mistakes does terraform validate catch that fmt would never notice?

#### **Himanshu:**

Things like referencing an undeclared variable or using an incorrect argument name for a resource type.

It checks structural and referential correctness. Not just surface level formatting the way fmt does.

#### **Interviewer:**

Why would a team want both of these running automatically in CI rather than just relying on plan alone?

#### **Himanshu:**

Because they catch different classes of problems earlier and faster than a full plan would. Fmt catches style drift and validate catches structural mistakes without needing any real provider credentials at all.

Running them early in a pipeline as a fast cheap first check before ever reaching the more expensive plan step is a efficient practice.

#### **Interviewer:**

Have you set up both of these as automated CI checks and what did they catch in practice?

#### **Himanshu:**

Yes we run both fmt check and validate as the very first steps in our CI pipeline before anything else even runs.

Fmt check has caught inconsistent formatting from contributors not running their editor's formatter. Validate has caught typos in variable references before they ever reached the slower and more expensive plan stage.

Catching these early kept our pipeline fast and kept avoidable mistakes from wasting time in later more expensive stages of the pipeline.
