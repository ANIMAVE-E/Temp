# How would you design least privilege IAM roles for a CI CD pipeline deploying to GCP

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-how-would-you-design-least-privilege-iam-roles-for-a-ci-cd-pipeline-deploying-to-gcp

#### **Interviewer:**

How would you design least privilege IAM roles for a CI CD pipeline deploying to GCP?

#### **Himanshu:**

Create a dedicated service account for the pipeline and grant it only the specific predefined or custom roles its deployment steps truly need.

Avoid broad roles like Editor or Owner which grant far more access than a deployment pipeline should ever require.

#### **Interviewer:**

Why does using a dedicated service account matter compared to reusing a broad personal or shared account for the pipeline?

#### **Himanshu:**

- A dedicated service account's permissions can be scoped precisely to what the pipeline does
- A shared or personal account often carries far broader permissions unrelated to the pipeline's specific job
- That dedicated scoping limits the damage a compromised pipeline credential could cause

#### **Interviewer:**

What risk does granting a CI CD pipeline the Editor role create compared to granting only the specific roles it needs?

#### **Himanshu:**

A compromised pipeline credential with Editor access could modify or delete nearly any resource across the entire project.

Scoping to only the specific roles needed for deployment limits that same compromise to a much narrower blast radius.

#### **Interviewer:**

Would you grant a pipeline's service account project level roles or scope permissions more narrowly to specific resources?

#### **Himanshu:**

Scope as narrowly as practical to the specific resources the pipeline deploys rather than defaulting to broad project level roles.

That narrower scoping keeps the least privilege principle meaningful rather than granting broad access out of convenience.

#### **Interviewer:**

Have you tightened an overly broad CI CD service account down to a truly least privilege configuration on a real project?

#### **Himanshu:**

Yes a pipeline's service account had Editor access left over from an early setup that was never revisited afterward.

Auditing its real deployment steps and replacing that broad role with narrowly scoped custom roles significantly reduced its blast radius.

That tightening addressed a real accumulated risk that had gone unnoticed since the pipeline's initial setup.
