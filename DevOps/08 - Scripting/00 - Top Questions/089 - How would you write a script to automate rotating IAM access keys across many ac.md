# How would you write a script to automate rotating IAM access keys across many accounts

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-automate-rotating-iam-access-keys-across-many-accounts

#### **Interviewer:**

How would you write a script to automate rotating IAM access keys across many accounts?

#### **Himanshu:**

Iterating each account creating a new access key first then updating any actual consumer before deactivating the old one.

That create update deactivate ordering avoids a gap where a consumer has no valid key to use temporarily.

#### **Interviewer:**

Why would you deactivate the old key rather than deleting it immediately after creating the new one?

#### **Himanshu:**

- Deactivating gives a safety window to confirm nothing is still using the old key
- A immediate deletion removes any chance to roll back if something was missed
- That safety window catches a consumer nobody remembered was still using the old key

#### **Interviewer:**

How would you confirm nothing is still using the deactivated key before deleting it for good?

#### **Himanshu:**

Checking access logs or usage metrics for that key over the deactivation window before proceeding to delete it.

If no usage shows up during that window it becomes safe to delete the old key permanently.

#### **Interviewer:**

Would you rotate every account's keys simultaneously or stagger the rotation across accounts?

#### **Himanshu:**

Staggering makes more sense so a mistake in the rotation logic does not affect every account at the same time.

A small batch first followed by the rest once confidence is established limits actual blast radius from any unexpected issue.

#### **Interviewer:**

Have you built and run this kind of key rotation script across many real accounts?

#### **Himanshu:**

Yes I built a script rotating IAM keys across dozens of accounts using the create update deactivate pattern.

Staggering the rollout let us catch a missed consumer in the first small batch before it affected every account.

That staged approach turned what could have been a risky mass rotation into a safe controlled rollout.
