# What is Terraform's role when managing GCP resources compared to using gcloud directly

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-terraforms-role-when-managing-gcp-resources-compared-to-using-gcloud-directly

#### **Interviewer:**

What is Terraform's role when managing GCP resources compared to using gcloud directly?

#### **Himanshu:**

Terraform declares the desired state of infrastructure as code letting you version review and repeatably apply changes consistently.

gcloud directly executes imperative commands against GCP without maintaining a declared state that tracks what should exist over time.

#### **Interviewer:**

Why does declaring desired state matter more for a growing infrastructure than issuing individual imperative gcloud commands?

#### **Himanshu:**

- Imperative commands describe an action but leave no persistent record of the infrastructure's complete intended state
- Terraform's state file tracks exactly what should exist letting drift be detected and corrected systematically
- That systematic tracking becomes essential as infrastructure grows too large to reason about through individual commands alone

#### **Interviewer:**

What would happen to infrastructure consistency if a team relied only on gcloud commands run manually by different engineers?

#### **Himanshu:**

Configuration drift would accumulate over time as different engineers made changes without a shared record of intended state.

Terraform's declared state and version controlled configuration prevent that drift by making the intended state explicit and shared.

#### **Interviewer:**

Would you ever use gcloud directly even on a project fully managed by Terraform?

#### **Himanshu:**

Yes for quick read only inspection or urgent debugging gcloud remains useful without needing to touch the Terraform managed state.

Avoiding direct gcloud writes against Terraform managed resources keeps the declared state and real infrastructure from diverging.

#### **Interviewer:**

Have you seen infrastructure drift caused by gcloud commands run outside of a team's established Terraform workflow?

#### **Himanshu:**

Yes an engineer made an urgent manual gcloud change during an incident that Terraform's state file had no record of afterward.

The next Terraform apply nearly reverted that manual fix since the declared state did not reflect the change that had been made.

That incident reinforced the discipline of reconciling any manual emergency change back into Terraform as soon as possible afterward.
