# How would you design a rollback strategy for a bad Terraform apply

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-design-a-rollback-strategy-for-a-bad-terraform-apply

#### **Interviewer:**

How would you design a rollback strategy for a bad Terraform apply?

#### **Himanshu:**

Reverting the configuration change in git and applying that reverted version rather than trying to manually undo real infrastructure changes by hand.

Since Terraform is declarative reapplying an older known good configuration is the cleanest way to get back to that previous state.

#### **Interviewer:**

Why does reverting configuration and reapplying work more reliably than trying to manually undo individual resource changes?

#### **Himanshu:**

- Terraform computes exactly what needs to change to match the reverted configuration
- This avoids needing to manually track and reverse every individual resource modification by hand
- It leverages the same declarative reconciliation Terraform already does for every normal apply

#### **Interviewer:**

Are there any changes that a simple revert and reapply cannot cleanly undo?

#### **Himanshu:**

Yes anything that already caused real data loss or an irreversible side effect outside of Terraform's own tracked state cannot simply be undone by reapplying an old configuration.

A revert fixes the configuration going forward. It does not retroactively undo real world consequences that already happened as a result of the bad apply.

#### **Interviewer:**

What would you do differently for a change that cannot be cleanly reverted this way?

#### **Himanshu:**

That requires a more manual and careful recovery process specific to whatever happened. Possibly restoring data from a backup or manually reconstructing lost state.

This is exactly why prevent_destroy and careful plan review exist. Preventing this category of unrecoverable mistake in the first place is far better than trying to recover from one after the fact.

#### **Interviewer:**

Have you performed a real rollback using this revert and reapply approach and how did it go?

#### **Himanshu:**

Yes a bad apply had introduced an unintended change to a load balancer's routing configuration causing a real traffic issue.

Reverting that specific configuration change in git and reapplying restored the correct routing within minutes since Terraform simply computed the diff needed to get back to the previous known good state.

It reinforced why we always kept every configuration change in small reviewable commits. A large tangled change would have been much harder to cleanly revert if something in it turned out to be wrong.
