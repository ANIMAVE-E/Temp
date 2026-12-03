# How would you write a script to automate database backup verification

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-automate-database-backup-verification

#### **Interviewer:**

How would you write a script to automate database backup verification?

#### **Himanshu:**

Restoring the backup into an isolated environment and running actual sanity checks against the restored data.

Verifying row counts or key tables exist correctly rather than just trusting the backup job itself reported success.

#### **Interviewer:**

Why would you need a real restore test rather than trusting the backup job's own reported success status?

#### **Himanshu:**

- A successful backup job does not guarantee the actual backup file is restorable
- Corruption or an incomplete write could produce a backup that looks fine but fails to restore
- Only an actual restore test proves the backup is truly usable when it matters most

#### **Interviewer:**

What sanity checks would you run against the restored data to confirm it is correct?

#### **Himanshu:**

Comparing row counts against expected values and spot checking a few known records for actual correctness.

Those checks catch a backup that restored successfully but is missing or corrupting data in a way that is not obvious.

#### **Interviewer:**

Would you run this verification against every single backup or only periodically as a spot check?

#### **Himanshu:**

Running it against every backup gives the strongest guarantee though periodic spot checks work if full verification is too costly.

The right balance depends on how critical the data is and how much verification cost the team can reasonably afford.

#### **Interviewer:**

Have you built and run this kind of backup verification script and did it catch a bad backup?

#### **Himanshu:**

Yes a scheduled verification script restored our nightly database backup into an isolated environment for checking.

It once caught a backup that had silently failed midway leaving a restore with far fewer rows than expected.

Without that verification we would not have discovered the broken backup until an actual disaster recovery scenario needed it.
