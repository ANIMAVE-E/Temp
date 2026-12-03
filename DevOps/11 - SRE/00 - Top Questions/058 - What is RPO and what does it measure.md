# What is RPO and what does it measure

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-rpo-and-what-does-it-measure

#### **Interviewer:**

What is RPO and what does it measure?

#### **Himanshu:**

RPO stands for recovery point objective and it measures the maximum acceptable amount of data loss measured in time.

An RPO of one hour means the business accepts losing at most one hour of data during a disaster.

#### **Interviewer:**

Why express data loss tolerance as a time window rather than a specific amount of data?

#### **Himanshu:**

- A time window maps directly to backup frequency which is the practical lever teams control
- It is easier to reason about how much happened in an hour than to estimate raw data volume
- Backup and replication systems are naturally designed around time based intervals

#### **Interviewer:**

How would RPO directly influence how a team designs their backup or replication strategy?

#### **Himanshu:**

A tight RPO requires frequent backups or continuous replication while a looser RPO allows daily or weekly backups.

The stricter the RPO the more expensive and complex the underlying backup infrastructure tends to become.

#### **Interviewer:**

Would every system in a company need the same RPO or should it vary by system?

#### **Himanshu:**

It should vary since a financial transaction system needs a far tighter RPO than an internal analytics dashboard.

Setting RPO based on the actual cost of data loss for each specific system avoids overspending on low value ones.

#### **Interviewer:**

Have you had to justify tightening a system's RPO after realizing the existing backup frequency was too loose?

#### **Himanshu:**

Yes a system backed up nightly turned out to need near continuous replication once we calculated the true cost of losing a day of data.

Presenting that cost analysis to leadership made the case for the more expensive replication setup an easy decision.

It taught me RPO conversations land far better when tied to a concrete cost rather than an abstract time number.
