# What is the difference between Azure Pipelines classic editor and YAML pipelines

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-azure-pipelines-classic-editor-and-yaml-pipelines

#### **Interviewer:**

What is the difference between Azure Pipelines classic editor and YAML pipelines?

#### **Himanshu:**

The classic editor configures pipelines through a visual interface stored outside of source control.

YAML pipelines define the pipeline as code committed alongside the application making it versioned and reviewable like any other file.

#### **Interviewer:**

Why does defining a pipeline as versioned code matter compared to configuring it through a visual editor outside of source control?

#### **Himanshu:**

- A pipeline defined outside source control has no change history making it hard to know who changed what and when
- YAML pipelines get reviewed through the same pull request process as any other code change
- That review process catches pipeline mistakes before they reach production the same way it catches application code bugs

#### **Interviewer:**

What would debugging a pipeline problem look like differently between these two approaches when something unexpectedly changes?

#### **Himanshu:**

A YAML pipeline's git history shows exactly what changed and when while a classic pipeline offers no equivalent change tracking.

That missing history makes classic pipeline debugging significantly harder when trying to understand why behavior suddenly changed.

#### **Interviewer:**

Would you recommend a new project use YAML pipelines or the classic editor for defining its build and release process?

#### **Himanshu:**

YAML pipelines for any new project given the dramatically better traceability and review process with essentially no real tradeoff.

The classic editor today is mostly relevant for understanding legacy pipelines rather than being the recommended starting point.

#### **Interviewer:**

Have you migrated an existing classic pipeline to YAML and seen a real improvement in traceability or team collaboration?

#### **Himanshu:**

Yes a team maintaining a classic pipeline configured only through the visual editor found even small changes hard to track over time.

Migrating to YAML made every pipeline change reviewable and traceable exactly the same way application code changes already were.

That migration is a good example of a tooling upgrade paying for itself quickly through improved day to day team collaboration.
