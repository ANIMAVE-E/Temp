# What is a Spot VM in Azure and what happens when Azure needs the capacity back

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-spot-vm-in-azure-and-what-happens-when-azure-needs-the-capacity-back

#### **Interviewer:**

What is a Spot VM in Azure and what happens when Azure needs the capacity back?

#### **Himanshu:**

A Spot VM offers unused Azure capacity at a steep discount in exchange for that capacity being reclaimable with short notice.

When Azure needs the capacity back it sends an eviction notice giving a short warning window before reclaiming the instance.

#### **Interviewer:**

Why would a workload accept the reclamation risk of a Spot VM in exchange for that steeper discount?

#### **Himanshu:**

- Fault tolerant workloads that can gracefully handle interruption suffer little real impact from reclamation
- The cost savings on Spot VMs can be dramatic compared to on demand or even Reserved pricing
- That savings makes Spot VMs especially attractive for large scale batch or stateless workloads

#### **Interviewer:**

What kind of workload would be a poor fit for Spot VMs given their reclamation risk?

#### **Himanshu:**

A stateful workload that cannot tolerate sudden interruption without real data loss or service disruption fits poorly.

That kind of workload is far better suited to standard on demand or Reserved VMs with guaranteed availability instead.

#### **Interviewer:**

How would an application detect and react to this eviction notice in practice?

#### **Himanshu:**

Polling the instance metadata service reveals an eviction notice appearing shortly before the actual reclamation happens.

An application checking that endpoint regularly can trigger its own graceful shutdown logic in response.

#### **Interviewer:**

Have you designed a workload specifically to tolerate Spot VM interruption and captured meaningful savings from it?

#### **Himanshu:**

Yes a batch processing job was redesigned to checkpoint progress regularly so an eviction never lost significant work.

That redesign let the team run the entire job on Spot capacity and captured savings far beyond what on demand pricing would have allowed.

It was a clear example of designing for interruption tolerance specifically to unlock Spot's meaningful cost advantage.
