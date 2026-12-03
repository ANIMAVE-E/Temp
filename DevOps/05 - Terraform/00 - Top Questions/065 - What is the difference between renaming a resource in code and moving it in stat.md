# What is the difference between renaming a resource in code and moving it in state

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-renaming-a-resource-in-code-and-moving-it-in-state

#### **Interviewer:**

What is the actual difference between renaming a resource in code and moving it in state?

#### **Himanshu:**

Renaming in code alone just changes the resource block's local name without telling Terraform anything about state.

Moving in state explicitly tells Terraform that an existing state entry now corresponds to a different address.

#### **Interviewer:**

Why do you need both of these done together rather than just one or the other?

#### **Himanshu:**

- Code alone changes what Terraform expects going forward
- State alone changes what Terraform currently believes exists
- Doing only one without the other leaves the two out of sync with each other

#### **Interviewer:**

Can you walk through what happens if only the code is renamed but the state move is forgotten?

#### **Himanshu:**

Terraform's configuration now expects a resource at the new address that state has no record of.

At the same time state still has an entry at the old address that configuration no longer references at all. The plan would show a destroy of the old and a create of the new.

#### **Interviewer:**

Is there a way to verify both are correctly synchronized after a rename?

#### **Himanshu:**

Running plan immediately after both changes is the clearest verification. A clean plan with no proposed changes confirms the rename was handled correctly on both sides.

If plan shows an unexpected destroy or create that is the clear signal something about the rename was not fully completed.

#### **Interviewer:**

Have you forgotten one half of this rename process and seen the resulting confusing plan output firsthand?

#### **Himanshu:**

Yes early on I renamed a resource block in code but forgot the corresponding state mv step entirely.

The resulting plan showed an alarming destroy and recreate that looked like a serious problem until I traced it back to that simple forgotten state synchronization step.

After that experience running plan immediately after any rename became an automatic habit rather than something I only did occasionally.
