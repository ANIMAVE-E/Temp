# What is the difference between full incremental and differential backups

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-full-incremental-and-differential-backups

#### **Interviewer:**

What is the difference between full incremental and differential backups?

#### **Himanshu:**

A full backup captures everything every single time it runs.

Incremental and differential both try to reduce that cost by only capturing what changed but they do it differently.

#### **Interviewer:**

Can you walk through exactly how incremental differs from differential?

#### **Himanshu:**

- Incremental captures only what changed since the most recent backup of any kind full or incremental
- Differential captures everything that changed since the last full backup regardless of how many differentials have run since

#### **Interviewer:**

How does that difference play out during a restore?

#### **Himanshu:**

Restoring from incrementals means replaying the last full backup then every single incremental since in exact order.

Restoring from differentials means replaying the last full backup then just the single most recent differential.

Incrementals are faster to create but more fragile to restore since a single corrupted incremental breaks the whole chain.

#### **Interviewer:**

Given that tradeoff which would you choose for a production system?

#### **Himanshu:**

It depends on how quickly you need to recover and how much storage cost you are willing to accept.

For fast recovery differential backups or even full backups more frequently are usually worth the extra storage.

For large data volumes where storage cost is the bigger concern incremental makes more sense if the chain is tested regularly.

#### **Interviewer:**

Have you had to restore from an incremental chain in a real situation and how did it go?

#### **Himanshu:**

Yes. It reinforced exactly why the restore chain needs regular testing.

One incremental in the middle of the chain had a checksum mismatch from a transient disk issue and it nearly broke the entire restore.

We caught it because we kept checksums alongside each incremental and verified the full chain before starting the restore.
