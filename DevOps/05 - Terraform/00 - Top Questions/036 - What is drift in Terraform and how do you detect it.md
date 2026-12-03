# What is drift in Terraform and how do you detect it

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-drift-in-terraform-and-how-do-you-detect-it

#### **Interviewer:**

What is drift in Terraform and how would you detect it?

#### **Himanshu:**

Drift is when real infrastructure no longer matches what Terraform's state believes exists.

You detect it by running terraform plan which refreshes state against the real world and shows any differences it finds.

#### **Interviewer:**

What are the actual common causes of drift in a real environment?

#### **Himanshu:**

- Someone manually changing a resource through the cloud console
- An external automated system modifying something Terraform also manages
- A resource attribute changing on its own due to platform behavior outside anyone's direct control

#### **Interviewer:**

Why does drift matter beyond just being technically inaccurate state?

#### **Himanshu:**

Because it means Terraform's next plan could propose an unexpected change trying to correct that drift back to the configured state.

If that drift was intentional and desired an uninformed apply could accidentally revert a legitimate change nobody meant to undo.

#### **Interviewer:**

Is there a way to detect drift proactively rather than only discovering it the next time someone happens to run plan?

#### **Himanshu:**

Yes many teams run a scheduled plan on a regular cadence specifically to surface drift even when nobody is actively making changes.

Some also integrate that scheduled plan with alerting so any detected drift gets flagged to the team automatically rather than silently sitting unnoticed until the next manual run.

#### **Interviewer:**

Have you caught meaningful drift through this kind of proactive scheduled checking?

#### **Himanshu:**

Yes a scheduled nightly plan caught a security group rule that had been manually added directly through the console during an emergency and never reconciled back into Terraform afterward.

Without that scheduled check it could have sat unnoticed indefinitely. Something that mattered given it was a security relevant change nobody had documented anywhere else.

That catch reinforced why we kept the scheduled drift detection running even during periods when nobody was actively making deliberate infrastructure changes.
