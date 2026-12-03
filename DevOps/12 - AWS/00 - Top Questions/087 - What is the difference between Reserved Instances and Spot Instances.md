# What is the difference between Reserved Instances and Spot Instances

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-reserved-instances-and-spot-instances

#### **Interviewer:**

What is the difference between Reserved Instances and Spot Instances?

#### **Himanshu:**

Reserved Instances offer a discount for a committed term with guaranteed availability throughout that commitment.

Spot Instances offer a much steeper discount but can be reclaimed by AWS with short notice whenever capacity is needed elsewhere.

#### **Interviewer:**

Why would a workload accept the reclamation risk of Spot Instances in exchange for that steeper discount?

#### **Himanshu:**

- Fault tolerant workloads that can gracefully handle interruption suffer little real impact from reclamation
- The cost savings on Spot can be dramatic compared to on demand or even Reserved pricing
- That savings makes Spot especially attractive for large scale batch or stateless workloads

#### **Interviewer:**

What kind of workload would be a poor fit for Spot Instances given their reclamation risk?

#### **Himanshu:**

A stateful workload that cannot tolerate sudden interruption without real data loss or service disruption fits poorly.

That kind of workload is far better suited to Reserved or on demand instances with guaranteed availability instead.

#### **Interviewer:**

Would you combine Reserved and Spot Instances within the same architecture rather than choosing one exclusively?

#### **Himanshu:**

Yes a common pattern uses Reserved Instances for a stable baseline while Spot handles bursty fault tolerant additional capacity.

That combination captures Reserved's guaranteed availability alongside Spot's steep discount for the more flexible portion of load.

#### **Interviewer:**

Have you designed a workload specifically to tolerate Spot Instance interruption and captured meaningful savings from it?

#### **Himanshu:**

Yes a batch processing job was redesigned to checkpoint progress regularly so a Spot interruption never lost significant work.

That redesign let the team run the entire job on Spot capacity and captured savings far beyond what on demand pricing would have allowed.

It was a clear example of designing for interruption tolerance specifically to unlock Spot's meaningful cost advantage.
