# What is Azure Site Recovery and what does it protect against

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-site-recovery-and-what-does-it-protect-against

#### **Interviewer:**

What is Azure Site Recovery and what does it protect against?

#### **Himanshu:**

Azure Site Recovery replicates workloads to a secondary region and orchestrates failover during a disaster recovery event.

It protects against a full region level outage by keeping a continuously updated replica ready to take over in another region.

#### **Interviewer:**

Why does continuous replication matter so much compared to relying purely on periodic backups for disaster recovery?

#### **Himanshu:**

- Periodic backups only capture a point in time snapshot leaving a gap between the last backup and the disaster
- Continuous replication keeps the secondary region far more current minimizing potential data loss during failover
- That tighter recovery point matters significantly for workloads with a strict RPO requirement

#### **Interviewer:**

What would the failover process look like when Site Recovery is triggered during a real regional disaster?

#### **Himanshu:**

Site Recovery orchestrates bringing up the replicated workload in the secondary region following a predefined recovery plan.

That orchestration handles the sequencing of multiple dependent resources rather than requiring manual coordination during the disaster.

#### **Interviewer:**

Would you recommend Site Recovery for every workload regardless of its criticality?

#### **Himanshu:**

No the added cost and complexity should be reserved for truly critical workloads where region level protection is well warranted.

Lower stakes workloads can reasonably rely on simpler backup based recovery without the added cost of continuous replication.

#### **Interviewer:**

Have you configured Site Recovery and tested it against a real simulated regional disaster scenario?

#### **Himanshu:**

Yes a critical workload had Site Recovery configured and we ran a full simulated regional failover drill to validate it worked as designed.

That drill confirmed the workload came back online in the secondary region within the target recovery time defined by the plan.

It gave the team real confidence the protection would hold up during an actual unplanned regional disaster rather than just a theoretical design.
