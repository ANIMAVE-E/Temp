# What is the difference between active active and active passive redundancy

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-active-active-and-active-passive-redundancy

#### **Interviewer:**

What is the difference between active active and active passive redundancy?

#### **Himanshu:**

Active active redundancy runs multiple instances serving traffic simultaneously while active passive keeps a backup idle until needed.

Active active offers better resource use while active passive is often simpler to reason about and operate.

#### **Interviewer:**

Why would a team choose the simpler active passive setup despite wasting resources on an idle backup?

#### **Himanshu:**

- Active passive avoids the complexity of keeping multiple active instances perfectly in sync
- Simpler failover logic is easier to test and trust during a real emergency
- Some systems simply do not need the extra throughput active active would provide

#### **Interviewer:**

What extra engineering challenges come with running an active active setup compared to active passive?

#### **Himanshu:**

Keeping data consistent across all active instances and routing traffic correctly between them at all times.

Those challenges grow significantly with the number of active instances and the complexity of the underlying data model.

#### **Interviewer:**

Would you say active active is always the better choice if a team has the engineering capacity to build it?

#### **Himanshu:**

Not necessarily since the added complexity introduces its own new failure modes that active passive never has.

The right choice depends on the system's specific needs rather than defaulting to whichever sounds more advanced.

#### **Interviewer:**

Have you migrated a system from active passive to active active and dealt with the added complexity?

#### **Himanshu:**

Yes migrating a caching layer to active active improved throughput but introduced subtle cache consistency bugs at first.

Fixing those consistency issues took longer than expected but the eventual performance gain justified the investment.

That project taught me to weigh added complexity honestly rather than assuming active active is always the upgrade.
