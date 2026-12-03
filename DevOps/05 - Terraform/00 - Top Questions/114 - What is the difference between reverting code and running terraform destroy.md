# What is the difference between reverting code and running terraform destroy

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-reverting-code-and-running-terraform-destroy

#### **Interviewer:**

What is the actual difference between reverting code and running terraform destroy?

#### **Himanshu:**

Reverting code and reapplying moves your infrastructure back toward a previous known good configuration.

Terraform destroy removes resources entirely with nothing left in their place at all.

#### **Interviewer:**

Why would confusing these two lead to a serious mistake in a real recovery situation?

#### **Himanshu:**

- Someone under pressure during an incident might reach for destroy thinking it would undo a bad change
- Destroy removes the resource entirely rather than reverting it to a previous good state
- This could turn a bad configuration into a worse outage with resources missing entirely

#### **Interviewer:**

What would be the correct instinct during a real incident when a recent apply caused a problem?

#### **Himanshu:**

Reverting the configuration change and reapplying to restore the previous known good state. Not reaching for destroy at all.

Destroy is meant for deliberately removing something entirely. Not for undoing a recent unwanted change.

#### **Interviewer:**

Is there ever a legitimate scenario during incident response where destroy would be the correct action to take?

#### **Himanshu:**

Only in the rare case where a resource itself needs to be completely removed rather than reverted to a previous configuration.

For the vast majority of incident recovery scenarios reverting and reapplying is the correct instinct rather than destroy.

#### **Interviewer:**

Have you seen or prevented someone from reaching for destroy during a real incident when a revert would have been the correct action?

#### **Himanshu:**

Yes during a stressful incident a teammate almost reached for destroy on a resource that just needed to be reverted to its previous configuration.

Catching that in the moment and clarifying that a revert and reapply was the correct path avoided what would have turned a recoverable configuration mistake into an actual resource loss.

It became a important lesson we added to our incident response training afterward. Making that distinction crystal clear before anyone else found themselves in that same stressful moment.
