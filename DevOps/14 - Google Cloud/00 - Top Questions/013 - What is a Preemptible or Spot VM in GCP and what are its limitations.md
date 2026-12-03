# What is a Preemptible or Spot VM in GCP and what are its limitations

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-preemptible-or-spot-vm-in-gcp-and-what-are-its-limitations

#### **Interviewer:**

What is a Preemptible or Spot VM in GCP and what are its limitations?

#### **Himanshu:**

A Spot VM offers unused GCP capacity at a steep discount in exchange for that capacity being reclaimable with short notice.

Its main limitation is that GCP can terminate it at any time typically giving only a brief warning before reclamation.

#### **Interviewer:**

Why would a workload accept the reclamation risk of a Spot VM in exchange for that steeper discount?

#### **Himanshu:**

- Fault tolerant workloads that can gracefully handle interruption suffer little real impact from reclamation
- The cost savings on Spot VMs can be dramatic compared to standard on demand pricing
- That savings makes Spot VMs especially attractive for large scale batch or stateless workloads

#### **Interviewer:**

What kind of workload would be a poor fit for Spot VMs given their reclamation risk?

#### **Himanshu:**

A stateful workload that cannot tolerate sudden interruption without real data loss or service disruption fits poorly.

That kind of workload is far better suited to standard on demand instances with guaranteed availability instead.

#### **Interviewer:**

How would an application detect and react to a reclamation notice before the termination happens?

#### **Himanshu:**

Polling the instance metadata service reveals a preemption notice appearing shortly before the actual termination happens.

An application checking that endpoint regularly can trigger its own graceful shutdown logic in response.

#### **Interviewer:**

Have you designed a workload specifically to tolerate Spot VM interruption and captured meaningful savings from it?

#### **Himanshu:**

Yes a batch processing job was redesigned to checkpoint progress regularly so an interruption never lost significant work.

That redesign let the team run the entire job on Spot capacity and captured savings far beyond what on demand pricing would have allowed.

It was a clear example of designing for interruption tolerance specifically to unlock Spot's meaningful cost advantage.
