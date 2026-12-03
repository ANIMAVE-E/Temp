# What is the difference between EBS and instance store volumes

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-ebs-and-instance-store-volumes

#### **Interviewer:**

What is the difference between EBS and instance store volumes?

#### **Himanshu:**

EBS volumes are persistent network attached storage that survives instance stop or termination.

Instance store volumes are physically attached to the host and are lost whenever the instance stops or terminates.

#### **Interviewer:**

Why would anyone choose the ephemeral instance store over the persistent EBS given that data loss risk?

#### **Himanshu:**

- Instance store typically offers significantly higher raw disk throughput than network attached EBS
- Some workloads are inherently ephemeral and do not need data to survive an instance stopping
- Cache or temporary scratch data is a natural fit for storage that does not need to persist

#### **Interviewer:**

What kind of workload would be a poor fit for instance store storage given its data loss risk?

#### **Himanshu:**

Anything holding data that must survive an instance restart like a primary database should use EBS instead.

Relying on instance store for critical persistent data risks silent data loss during a routine instance replacement.

#### **Interviewer:**

Would you ever combine both storage types on the same instance for different purposes?

#### **Himanshu:**

Yes a common pattern uses EBS for the operating system and persistent data while instance store handles temporary cache.

That combination captures the durability of EBS alongside the raw performance benefit instance store offers for temporary data.

#### **Interviewer:**

Have you seen a real incident caused by mistakenly relying on instance store for data that needed to persist?

#### **Himanshu:**

Yes an application stored session data on instance store and lost all active sessions during a routine instance replacement.

Moving that session data to a proper persistent store eliminated the recurring disruption from every future instance cycle.

That incident is a clear example of why understanding this distinction matters beyond just theoretical knowledge.
