# What is a backup strategy and how would you validate backups actually restore correctly

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-backup-strategy-and-how-would-you-validate-backups-actually-restore-correctly

#### **Interviewer:**

What is a backup strategy and how would you validate that backups restore correctly?

#### **Himanshu:**

A backup strategy defines what gets backed up how often and how long each backup is retained.

Validating restoration means periodically running a real restore from backup rather than assuming the backup file is good.

#### **Interviewer:**

Why can a backup that exists on disk still fail to be useful when a real restore is finally needed?

#### **Himanshu:**

- Corrupted or incomplete backup files can sit unnoticed for months without anyone checking them
- A backup process can silently fail while still reporting success in its logs
- Only a real restore attempt proves the backup data is truly usable

#### **Interviewer:**

How often would you recommend running a real restore test for a critical system's backups?

#### **Himanshu:**

At minimum quarterly with more frequent testing for the most business critical systems in the organization.

The cost of running a restore test is small compared to discovering a broken backup during a real emergency.

#### **Interviewer:**

What would a restore test typically validate beyond simply confirming the data comes back?

#### **Himanshu:**

How long the restore takes and whether the restored data is complete and consistent with what was originally backed up.

Timing data from those tests also feeds directly into whether the current RTO target is realistic.

#### **Interviewer:**

Have you discovered a broken backup during a restore test that would have failed during a real disaster?

#### **Himanshu:**

Yes a quarterly restore test revealed a backup job had been silently failing for two months despite reporting success.

Fixing that backup pipeline before a real disaster happened prevented what would have been a catastrophic data loss event.

It remains the single strongest argument I use for why restore testing matters as much as backups themselves.
