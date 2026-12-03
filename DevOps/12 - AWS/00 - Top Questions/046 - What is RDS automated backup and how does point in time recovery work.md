# What is RDS automated backup and how does point in time recovery work

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-rds-automated-backup-and-how-does-point-in-time-recovery-work

#### **Interviewer:**

What is RDS automated backup and how does point in time recovery work?

#### **Himanshu:**

RDS automated backup takes daily snapshots and continuously captures transaction logs during a defined retention window.

Point in time recovery uses those transaction logs to restore the database to any specific moment within that retention period.

#### **Interviewer:**

Why is point in time recovery so much more valuable than relying purely on daily snapshots alone?

#### **Himanshu:**

- A daily snapshot only lets you recover to the exact moment it was taken
- Point in time recovery can restore to any second within the retention window down to a precise moment before a mistake happened
- That precision matters enormously when trying to recover from an accidental deletion or bad write

#### **Interviewer:**

How would you use point in time recovery to recover from a specific accidental data corrupting event?

#### **Himanshu:**

Restore to a timestamp just before the bad event happened rather than losing all progress since the last full snapshot.

That precision recovers as much valid data as possible while still removing the specific damaging change.

#### **Interviewer:**

What retention period would you set for automated backups on a truly critical production database?

#### **Himanshu:**

Typically the maximum available retention window since the storage cost is small relative to the recovery flexibility it provides.

A longer retention window gives more room to catch a problem that was not immediately noticed when it happened.

#### **Interviewer:**

Have you used point in time recovery to restore a production database from a real accidental corruption incident?

#### **Himanshu:**

Yes a bad migration script corrupted several tables and point in time recovery restored the database to the exact moment before it ran.

That precision meant almost no legitimate data was lost despite the corruption having gone unnoticed for a short while.

It was a clear demonstration of why point in time recovery deserves a place in every critical database's recovery plan.
