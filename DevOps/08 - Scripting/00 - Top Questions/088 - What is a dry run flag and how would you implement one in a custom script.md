# What is a dry run flag and how would you implement one in a custom script

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-a-dry-run-flag-and-how-would-you-implement-one-in-a-custom-script

#### **Interviewer:**

What is a dry run flag and how would you implement one in a custom script?

#### **Himanshu:**

A dry run flag tells the script to show what it would do without performing any real destructive action.

Implementing it means wrapping every actual mutating call in a check that either logs the intended action or executes it.

#### **Interviewer:**

Why would you want dry run output to look as close as possible to what a real run would show?

#### **Himanshu:**

- That similarity lets someone trust the dry run output as an accurate actual preview
- A misleading dry run gives false confidence about what the script would do
- Close alignment makes dry run output a reliable way to catch mistakes ahead of time

#### **Interviewer:**

Would you make dry run the default behavior or require explicitly opting into a real run instead?

#### **Himanshu:**

For destructive scripts defaulting to dry run and requiring an explicit flag for a real run is much safer.

That default protects against someone accidentally running the script for real without intending to.

#### **Interviewer:**

What would you do to keep the dry run and real run code paths from silently drifting apart over time?

#### **Himanshu:**

Sharing as much of the actual logic as possible with the dry run path only skipping the final actual mutating call.

That shared logic keeps both paths in sync automatically rather than maintaining two separate implementations that could drift.

#### **Interviewer:**

Have you built a script with this kind of dry run flag and did it prevent a mistake?

#### **Himanshu:**

Yes our cleanup script defaulted to dry run and required an explicit flag to delete anything for real.

Someone once ran it without realizing dry run was the default and the preview output caught their filter mistake immediately.

That default safety net prevented what could have been an accidental deletion against the wrong actual set of resources.
