# What is an EBS snapshot and how does incremental backup work

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-an-ebs-snapshot-and-how-does-incremental-backup-work

#### **Interviewer:**

What is an EBS snapshot and how does incremental backup work?

#### **Himanshu:**

An EBS snapshot is a point in time backup of a volume stored durably in S3 behind the scenes.

Incremental backup means only the blocks changed since the last snapshot get stored rather than a full copy every time.

#### **Interviewer:**

Why does this incremental approach matter so much for both cost and backup speed compared to full copies every time?

#### **Himanshu:**

- Storing only changed blocks dramatically reduces the storage cost for frequent regular backups
- Smaller incremental snapshots complete faster than repeatedly copying the entire volume
- Frequent backups become practical rather than prohibitively expensive at scale

#### **Interviewer:**

How would restoring from a snapshot work given that only incremental changes were stored?

#### **Himanshu:**

AWS transparently reconstructs the full volume from the chain of snapshots so restoring feels like a single simple operation.

That reconstruction complexity stays completely hidden from the user during a normal restore process.

#### **Interviewer:**

Would you recommend a specific snapshot schedule for a critical production volume?

#### **Himanshu:**

Yes automated daily snapshots with a defined retention policy balance recovery flexibility against storage cost.

The exact frequency should match the volume's RPO requirements rather than defaulting to an arbitrary schedule.

#### **Interviewer:**

Have you relied on an EBS snapshot to recover from a real data loss or corruption incident?

#### **Himanshu:**

Yes a bad deployment corrupted data on a production volume and a recent snapshot allowed a clean restore within minutes.

Without that automated snapshot schedule already in place the recovery would have taken far longer and lost far more data.

That incident is exactly why automated snapshot schedules deserve a place on every production critical volume.
