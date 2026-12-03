# How would you design a backup strategy for a production Linux fleet

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-would-you-design-a-backup-strategy-for-a-production-linux-fleet

#### **Interviewer:**

How would you design a backup strategy for a production Linux fleet?

#### **Himanshu:**

I would start from what needs protecting since backing up everything blindly wastes storage and slows down both backup and restore.

Databases configuration not already in version control and any locally generated data that cannot be recreated from source are the priorities.

#### **Interviewer:**

What backup types would you combine and why not just always do a full backup?

#### **Himanshu:**

- Full backups a complete copy simplest to restore from but slowest and largest
- Incremental backups only what changed since the last backup fastest and smallest but restore requires replaying the whole chain
- Differential backups everything changed since the last full backup a middle ground

A common pattern is a weekly full backup with daily incrementals in between.

#### **Interviewer:**

What would your retention and storage strategy look like?

#### **Himanshu:**

The 3-2-1 rule is a good baseline. Three copies of the data on two different types of storage with one copy offsite.

For retention keeping daily backups for a couple weeks weekly for a couple months and monthly for a year or more is a reasonable default.

#### **Interviewer:**

How would you validate that backups are restorable not just that the backup job completed successfully?

#### **Himanshu:**

This is the part that gets skipped most often and it is the part that matters most.

A backup job reporting success only tells you the process ran without erroring not that the resulting backup can be restored.

Scheduled restore drills on some regular cadence are the only real way to know backups will work when needed.

#### **Interviewer:**

Have you caught a broken backup before it became a real problem through a drill like that?

#### **Himanshu:**

Yes a restore drill revealed that a database backup had been silently truncating for weeks.

The job itself always reported success but the resulting file was missing a large portion of recent data.

A disk space issue on the backup target was causing writes to fail partway through without the script checking for it.
