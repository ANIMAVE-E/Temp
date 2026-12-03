# What is the difference between running Terraform locally versus through a CI pipeline

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-running-terraform-locally-versus-through-a-ci-pipeline

#### **Interviewer:**

What is the actual difference between running Terraform locally versus through a CI pipeline?

#### **Himanshu:**

Running locally depends entirely on whatever environment credentials and Terraform version happen to be on that individual engineer's machine.

Running through CI gives a consistent controlled environment with the same version and credentials every single time regardless of who triggered it.

#### **Interviewer:**

What are the actual real risks of relying heavily on local runs for anything important?

#### **Himanshu:**

- Different engineers might have different local Terraform versions producing subtly different plans
- Local credentials could be broader than necessary for that specific operation
- There is no centralized record of who ran what and when

#### **Interviewer:**

Why does that lack of centralized record matter beyond just convenience?

#### **Himanshu:**

Because during an incident investigation you need to know exactly what changed when and by whom.

A local run leaves that information scattered across individual terminal histories rather than in one auditable centralized log anyone on the team could review.

#### **Interviewer:**

Would you recommend banning local runs entirely or is there still a legitimate place for them?

#### **Himanshu:**

Local runs still have a place for quick exploration and development against a personal sandbox environment.

For anything touching shared or production infrastructure though CI should be the only path. Not a suggestion but an actual enforced boundary.

#### **Interviewer:**

Have you moved a team away from relying on local applies toward CI enforced applies and what changed?

#### **Himanshu:**

Yes early on our team applied directly from local machines against shared staging and production environments which occasionally caused inconsistent results between different engineers' setups.

Moving to CI enforced applies with local runs restricted to personal sandbox environments only eliminated that inconsistency completely and gave us a reliable audit trail for every single production change.

It took some initial friction to change that habit but the resulting consistency and auditability was worth the adjustment.
