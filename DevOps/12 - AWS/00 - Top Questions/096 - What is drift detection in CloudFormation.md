# What is drift detection in CloudFormation

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-drift-detection-in-cloudformation

#### **Interviewer:**

What is drift detection in CloudFormation?

#### **Himanshu:**

Drift detection compares a stack's actual deployed resources against what the template originally defined.

It flags any resource that has been manually modified outside of CloudFormation since it was last deployed through the template.

#### **Interviewer:**

Why does this kind of manual drift matter enough to justify a dedicated detection feature?

#### **Himanshu:**

- Manual changes made directly in the console silently diverge from what the template describes
- That divergence means the template no longer accurately represents the real deployed infrastructure
- A future template update could unexpectedly revert or conflict with those undocumented manual changes

#### **Interviewer:**

What would you do once drift detection flags a resource that has diverged from its original template definition?

#### **Himanshu:**

Investigate why the manual change happened and either update the template to reflect it or revert the resource back to match.

Leaving detected drift unresolved defeats the purpose of running detection in the first place.

#### **Interviewer:**

Would you run drift detection on a regular schedule or only when investigating a specific suspected problem?

#### **Himanshu:**

A regular schedule catches drift proactively rather than only discovering it after it has already caused a real confusing problem.

Waiting until a problem surfaces means drift may have existed unnoticed for a long time before anyone investigated it.

#### **Interviewer:**

Have you used drift detection to catch a manual change that had silently diverged infrastructure from its template?

#### **Himanshu:**

Yes drift detection revealed a security group had been manually modified in the console weeks after its original template deployment.

That manual change had gone completely unnoticed until the scheduled drift check finally flagged the discrepancy clearly.

It reinforced why regular drift detection matters even when a team believes their infrastructure is fully managed through templates.
