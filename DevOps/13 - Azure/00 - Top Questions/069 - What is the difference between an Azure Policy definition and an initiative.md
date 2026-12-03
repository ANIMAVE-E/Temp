# What is the difference between an Azure Policy definition and an initiative

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-an-azure-policy-definition-and-an-initiative

#### **Interviewer:**

What is the difference between an Azure Policy definition and an initiative?

#### **Himanshu:**

A Policy definition is one specific rule checking a single configuration condition against resources.

An initiative groups multiple related policy definitions together assigned and managed as one cohesive set rather than individually.

#### **Interviewer:**

Why does grouping policies into an initiative matter for how a team manages a broader compliance requirement?

#### **Himanshu:**

- A compliance standard usually involves many individual rules that make more sense managed as one cohesive group
- Assigning an initiative applies every included policy at once rather than assigning each one separately
- That grouping simplifies both assignment and reporting compared to managing dozens of individual policies

#### **Interviewer:**

What would a typical initiative look like when built to enforce a specific compliance framework across an environment?

#### **Himanshu:**

A collection of individual policies each checking one specific requirement of that framework bundled together into one assignable initiative.

Assigning that initiative once applies every underlying requirement consistently rather than tracking dozens of separate policy assignments.

#### **Interviewer:**

Would you build a custom initiative for a compliance need or use one of Azure's built in initiatives when available?

#### **Himanshu:**

Use a built in initiative when it closely matches the need since building custom ones from scratch takes real effort to maintain.

A custom initiative makes sense specifically when no built in option adequately covers the organization's particular requirements.

#### **Interviewer:**

Have you used an initiative to manage a broader compliance requirement rather than assigning many individual policies separately?

#### **Himanshu:**

Yes an organization needed to enforce a dozen related security requirements consistently across every subscription in their environment.

Bundling those requirements into one initiative made assignment and ongoing compliance reporting far simpler than managing each policy separately.

That approach turned what would have been unwieldy individual policy management into one clean cohesive compliance framework.
