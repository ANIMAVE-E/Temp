# What is Infrastructure as Code

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-infrastructure-as-code

#### **Interviewer:**

What is Infrastructure as Code?

#### **Himanshu:**

The practice of defining and managing infrastructure through machine readable configuration files rather than manual processes.

It treats infrastructure the same way software treats code. Versioned reviewed and repeatable.

#### **Interviewer:**

What actual benefits does treating infrastructure like code bring that manual management does not?

#### **Himanshu:**

- Every change is versioned and reviewable through normal code review
- Environments become reproducible rather than unique snapshots nobody fully understands
- Changes can be tested in a lower environment before being applied to production
- Rollback becomes possible by reverting code rather than trying to remember what was manually undone

#### **Interviewer:**

Are there different actual approaches to writing Infrastructure as Code beyond just Terraform specifically?

#### **Himanshu:**

Yes broadly split into declarative tools like Terraform and CloudFormation and imperative tools like scripted automation.

Declarative tools describe the desired end state and let the tool figure out how to get there. Imperative tools describe the exact steps to take instead.

#### **Interviewer:**

Why do most modern infrastructure teams favor the declarative approach over writing imperative provisioning scripts?

#### **Himanshu:**

Because a declarative tool can compute the actual diff between current and desired state automatically rather than requiring you to reason through every step yourself.

That built in diffing is what makes safely applying incremental changes to existing infrastructure practical at scale.

#### **Interviewer:**

Have you seen a real team benefit from adopting Infrastructure as Code after previously managing things manually?

#### **Himanshu:**

Yes a team that previously tracked their infrastructure in a shared document that was constantly out of date moved everything into Terraform.

Within weeks that outdated document was retired entirely since the actual Terraform code itself became the single source of truth anyone could trust.

It also meant onboarding a new engineer to understand the infrastructure became a matter of reading code rather than asking around and hoping someone remembered correctly.
