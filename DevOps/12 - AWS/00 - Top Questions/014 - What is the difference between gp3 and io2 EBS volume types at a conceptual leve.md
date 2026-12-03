# What is the difference between gp3 and io2 EBS volume types at a conceptual level

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-gp3-and-io2-ebs-volume-types-at-a-conceptual-level

#### **Interviewer:**

What is the difference between gp3 and io2 EBS volume types at a conceptual level?

#### **Himanshu:**

gp3 is general purpose storage offering balanced performance for most everyday workloads at a lower cost.

io2 is provisioned IOPS storage built for demanding workloads needing consistently high and reliable performance.

#### **Interviewer:**

Why would a workload need the higher cost io2 tier rather than simply using the cheaper general purpose option?

#### **Himanshu:**

- Some workloads like large databases need consistently predictable low latency performance
- gp3 performance can be sufficient for most cases but has lower guaranteed IOPS ceilings
- io2 provides durability and performance guarantees that critical high demand workloads specifically require

#### **Interviewer:**

How would you decide which of these two volume types a specific workload truly needs?

#### **Himanshu:**

Look at the workload's actual IOPS and latency requirements rather than defaulting to the more expensive option out of caution.

Most workloads perform perfectly well on gp3 and only truly demanding ones justify the higher io2 cost.

#### **Interviewer:**

Would you ever start a new workload on gp3 and later migrate to io2 if performance needs increase?

#### **Himanshu:**

Yes starting with the more cost effective option and upgrading only if real data justifies it is a sound approach.

That approach avoids overpaying upfront for performance the workload may never truly need.

#### **Interviewer:**

Have you migrated a workload between these two volume types based on real observed performance needs?

#### **Himanshu:**

Yes a database on gp3 started showing latency spikes during peak load that pointed to insufficient guaranteed IOPS.

Migrating to io2 with a defined IOPS provision eliminated those spikes and gave the database consistent predictable performance.

That migration was driven entirely by real metrics rather than a guess about what tier the database might need.
