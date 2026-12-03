# What is the difference between a target apply and a full apply

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-target-apply-and-a-full-apply

#### **Interviewer:**

What is the actual difference between a targeted apply and a full apply?

#### **Himanshu:**

A full apply considers every resource in your configuration when computing what needs to change.

A targeted apply narrows that scope to just a specific resource or module you explicitly specify. Ignoring everything else even if it also has pending changes.

#### **Interviewer:**

What are the actual real risks of using a targeted apply rather than a normal full apply?

#### **Himanshu:**

- Dependencies of the targeted resource might not be included automatically
- State can end up representing a partial application of your intended changes
- It can mask other pending changes elsewhere in the configuration that still need to be applied

#### **Interviewer:**

Why does that dependency handling limitation matter for correctness?

#### **Himanshu:**

Because a targeted resource might depend on something else that also has pending changes not included in that narrower scope.

Applying just the target without its full dependency chain could leave your infrastructure in a inconsistent intermediate state.

#### **Interviewer:**

Given these risks would you ever recommend using a targeted apply in a real workflow?

#### **Himanshu:**

Only for narrow emergency situations like needing to fix one specific broken resource quickly without waiting for a full plan across everything.

Even then following up with a full plan afterward to confirm nothing else was left in an inconsistent state is important.

#### **Interviewer:**

Have you used a targeted apply in a real emergency and what did you have to verify afterward?

#### **Himanshu:**

Yes during an incident we used a targeted apply to quickly recreate one specific broken resource without waiting for a full plan across our entire larger configuration.

Immediately afterward we ran a full plan to confirm nothing else had been left inconsistent by that narrower targeted operation.

That full plan came back clean which confirmed the targeted fix had not accidentally left anything else out of sync. Something we could not have assumed without checking.
