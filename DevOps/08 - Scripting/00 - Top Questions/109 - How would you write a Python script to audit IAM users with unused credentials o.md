# How would you write a Python script to audit IAM users with unused credentials older than 90 days

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-to-audit-iam-users-with-unused-credentials-older-than-90-days

#### **Interviewer:**

How would you write a Python script to audit IAM users with unused credentials older than ninety days?

#### **Himanshu:**

Pulling credential last used data for every IAM user then filtering for anything inactive beyond that ninety day threshold.

Producing a clear report listing each flagged user and exactly how long their credential has been unused.

#### **Interviewer:**

Why would you check last used data rather than just credential creation date to determine if something is unused?

#### **Himanshu:**

- A old credential could still be actively used regularly despite its age
- Last used data reflects actual recent activity rather than just how long ago it was created
- Filtering by actual usage avoids falsely flagging a credential that is old but still legitimately active

#### **Interviewer:**

What would you do once the script flags a user with unused credentials past the threshold?

#### **Himanshu:**

Notifying that user or their team first rather than immediately deactivating the credential automatically.

A grace period gives someone a chance to confirm the credential is no longer needed before it gets removed.

#### **Interviewer:**

Would you run this audit script on a schedule or only occasionally as a manual security review?

#### **Himanshu:**

Running it on a schedule catches stale credentials proactively rather than only discovering them during an occasional manual review.

A scheduled monthly run turns this into an ongoing security hygiene practice rather than a rare one time check.

#### **Interviewer:**

Have you built and run this kind of stale credential audit and did it surface a real security risk?

#### **Himanshu:**

Yes a scheduled audit flagged several IAM users with credentials unused for well over ninety days.

A few turned out to belong to people who had left the company without their access being properly deactivated.

That audit closed a real security gap that had gone unnoticed until the script surfaced it clearly.
