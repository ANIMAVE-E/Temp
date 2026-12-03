# What is the difference between Committed Use Discounts applied to a project versus an organization

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-committed-use-discounts-applied-to-a-project-versus-an-organization

#### **Interviewer:**

What is the difference between Committed Use Discounts applied to a project versus an organization?

#### **Himanshu:**

A project level commitment applies its discount only to usage within that specific project.

An organization level commitment shares its discount across usage in any project under the billing account giving more flexibility as usage shifts between projects.

#### **Interviewer:**

Why would an organization with usage shifting between projects over time prefer an organization level commitment over several separate project level ones?

#### **Himanshu:**

- A project level commitment can go underutilized if that specific project's usage drops even while another project's usage grows
- An organization level commitment automatically applies its discount wherever usage happens across the organization
- That flexibility avoids the risk of a commitment sitting partially wasted due to usage shifting to a different project

#### **Interviewer:**

What risk does a project level commitment carry that an organization level commitment specifically avoids for a growing multi project organization?

#### **Himanshu:**

Usage might shift to a different project over time leaving the original project's committed capacity underutilized and partially wasted.

An organization level commitment avoids that risk by applying its discount flexibly wherever usage lands across the whole organization.

#### **Interviewer:**

Would you recommend a project level commitment for an organization with only a single stable project and no plans to add more?

#### **Himanshu:**

A project level commitment works fine there since there is no multi project flexibility benefit an organization level commitment would add.

Matching the commitment scope to the organization's real project structure avoids unnecessary complexity for a truly single project setup.

#### **Interviewer:**

Have you moved an organization from project level to organization level commitments to capture flexibility as usage shifted between projects?

#### **Himanshu:**

Yes an organization's usage had begun shifting between projects leaving an existing project level commitment partially underutilized.

Switching to an organization level commitment let that same discount flexibly follow usage wherever it occurred across projects.

That switch captured value the earlier project level commitment had been leaving on the table as usage patterns evolved.
