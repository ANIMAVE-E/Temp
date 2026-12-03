# How would you audit who ran which Terraform apply and when

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-audit-who-ran-which-terraform-apply-and-when

#### **Interviewer:**

How would you audit who ran which Terraform apply and when?

#### **Himanshu:**

Through the run history of a platform like Terraform Cloud or through your CI system's own execution logs if applies run through a pipeline.

Either requires applies to happen through a centralized system. Not local machines with no shared record of what happened.

#### **Interviewer:**

What specific information would you want captured for each apply to make this audit trail useful?

#### **Himanshu:**

- Who or what triggered the apply
- Exactly what changes the plan proposed before it was applied
- The actual outcome including whether it succeeded or failed
- A timestamp for exactly when it happened

#### **Interviewer:**

Why does capturing the actual proposed plan alongside the apply outcome matter beyond just knowing who ran what?

#### **Himanshu:**

Because during an incident investigation you need to know not just that someone applied something but exactly what changed.

A record showing only that an apply happened without the actual plan content would leave you needing to reconstruct what changed some other harder way.

#### **Interviewer:**

Would relying purely on git history of configuration changes be sufficient for this kind of audit without a proper run history?

#### **Himanshu:**

Not fully. Git history shows what code changed but not necessarily what happened when that code was applied against real infrastructure.

A run history complements git history by showing the actual execution record. Not just the intended change that was eventually merged.

#### **Interviewer:**

Have you relied on this kind of audit trail to investigate a real incident?

#### **Himanshu:**

Yes during an incident investigation we used Terraform Cloud's run history to confirm exactly which apply had introduced a problematic change and precisely when it happened.

That precise timestamp let us correlate it directly against our monitoring data to confirm it was the actual root cause rather than an unrelated coincidence.

Without that centralized audit trail we would have been left guessing based on git history alone. Which would not have told us exactly when that change had taken effect against real infrastructure.
