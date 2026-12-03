# What is a reusable workflow in GitHub Actions

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-reusable-workflow-in-github-actions

#### **Interviewer:**

What is a reusable workflow in GitHub Actions?

#### **Himanshu:**

A workflow specifically designed to be called from other workflows rather than run directly on its own.

It lets you define common automation logic once and reuse it consistently across multiple repositories or multiple workflows within the same repository.

#### **Interviewer:**

Why would a team want to extract common logic into a reusable workflow rather than duplicating it across many separate workflow files?

#### **Himanshu:**

- A fix or improvement to shared logic only needs to happen in one single place
- Consistency across many repositories becomes far easier to maintain
- New workflows can compose existing tested reusable pieces rather than starting from scratch

#### **Interviewer:**

Can a reusable workflow accept inputs the same way a function would accept parameters?

#### **Himanshu:**

Yes. It can define inputs and secrets that the calling workflow explicitly passes in. Letting the exact same reusable logic adapt to each caller's own specific needs.

This parameterization is what makes it a true reusable building block rather than something that only works identically for one single narrow use case.

#### **Interviewer:**

Would you recommend extracting a piece of workflow logic into a reusable workflow the first time you write it or only once reuse emerges?

#### **Himanshu:**

Generally only once reuse emerges. Extracting prematurely before a real second use case exists risks guessing wrong about what needs to be parameterized.

Waiting for a real second consumer to reveal what needs to be configurable produces a more useful and correctly designed reusable workflow.

#### **Interviewer:**

Have you extracted a real reusable workflow after noticing duplication across several repositories?

#### **Himanshu:**

Yes several repositories had nearly identical workflows for building and publishing container images with only minor differences between them.

Extracting that common logic into one reusable workflow with a few well chosen input parameters let every repository consume the exact same tested logic rather than maintaining separate near duplicate copies.

A later improvement to that shared logic then automatically benefited every consuming repository the next time their own workflow ran. Without needing to manually update each one individually.
