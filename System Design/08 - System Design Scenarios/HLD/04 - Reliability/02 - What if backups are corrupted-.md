# What if backups are corrupted?

*HLD › Reliability*

Difficulty: **Hard** · Read: 9 min · Tags: backup, 3-2-1, validation

> Backup validation on creation, restore drill automation, 3-2-1 backup rule, immutable backup storage.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-backups-corrupted

#### **Interviewer:**

What if backups are corrupted?

#### **Himanshu:**

If backups are corrupted, then the system may fail to recover important data during a disaster or failure situation.

This is very dangerous because many companies assume backups will always work, but if corrupted backups are discovered only during recovery, it may already be too late.

In such cases:

- critical data may become unrecoverable
- systems may face long downtime
- business operations may stop
- customer trust may get affected

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a company database crashes because of hardware failure.

The team tries to restore data using backups.

But during restoration, they discover:

- backup files are corrupted
- some files are incomplete
- important tables are missing

Now even though backups existed, recovery still fails.

This can create a major production incident because the organization may lose critical business data permanently.

#### **Interviewer:**

Why do backups get corrupted?

#### **Himanshu:**

There can be many reasons.

For example:

- disk failures
- incomplete backup processes
- storage corruption
- network interruption during backup transfer
- software bugs
- accidental overwrites

Sometimes backups are created successfully, but nobody actually verifies whether they can be restored properly.

#### **Interviewer:**

So how do companies reduce this risk?

#### **Himanshu:**

The most important thing is regular backup validation.

Companies should not only create backups they should also test restoring them frequently.

Because a backup is useful only if recovery actually works.

Many organizations run periodic disaster recovery drills where they restore backups in test environments and verify data integrity.

#### **Interviewer:**

Can replication replace backups?

#### **Himanshu:**

No.

Replication and backups solve different problems.

Replication helps improve availability by copying live data across systems.

But if bad data, accidental deletion, or corruption spreads to replicas, all replicas may become corrupted too.

Backups are still needed for long-term recovery and historical restoration.

#### **Interviewer:**

How do companies make backups more reliable?

#### **Himanshu:**

Usually by:

- storing backups in multiple locations
- keeping backup version history
- using checksum validation
- automating backup monitoring
- encrypting backups safely

Many companies also follow the 3-2-1 backup strategy:

- 3 copies of data
- 2 different storage types
- 1 copy stored offsite

This improves reliability significantly.

#### **Interviewer:**

Can ransomware attacks also affect backups?

#### **Himanshu:**

Yes.

Modern ransomware attacks often target backups as well.

If attackers encrypt both production data and backups, recovery becomes extremely difficult.

That is why companies also use immutable or offline backups which cannot be modified easily after creation.

#### **Interviewer:**

Have you seen backup-related issues in real projects?

#### **Himanshu:**

Yes.

I once saw a situation where backups existed, but restoration testing revealed missing configurations and incomplete data.

Fortunately, this was discovered during testing instead of a real disaster.

After that, the team improved backup verification and started running regular recovery drills.

That made the disaster recovery process much more reliable.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Creating backups is not enough.

The real question is whether those backups can actually restore the system successfully during a real failure.

So backup systems should always include:

- validation
- recovery testing
- redundancy
- monitoring

Because a backup that cannot be restored is almost the same as having no backup at all.
