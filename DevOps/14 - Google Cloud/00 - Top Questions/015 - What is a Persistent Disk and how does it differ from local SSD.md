# What is a Persistent Disk and how does it differ from local SSD

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-persistent-disk-and-how-does-it-differ-from-local-ssd

#### **Interviewer:**

What is a Persistent Disk and how does it differ from local SSD?

#### **Himanshu:**

A Persistent Disk is durable network attached storage surviving instance stop or termination independent of the instance itself.

Local SSD is physically attached to the host offering higher raw performance but losing all data whenever the instance stops.

#### **Interviewer:**

Why would anyone choose the ephemeral local SSD over the persistent option given that data loss risk?

#### **Himanshu:**

- Local SSD typically offers significantly higher raw disk throughput than network attached Persistent Disk
- Some workloads are inherently ephemeral and do not need data to survive an instance stopping
- Cache or temporary scratch data is a natural fit for storage that does not need to persist

#### **Interviewer:**

What kind of workload would be a poor fit for local SSD given its data loss risk?

#### **Himanshu:**

Anything holding data that must survive an instance restart like a primary database should use Persistent Disk instead.

Relying on local SSD for critical persistent data risks silent data loss during a routine instance replacement.

#### **Interviewer:**

Would you ever combine both storage types on the same instance for different purposes?

#### **Himanshu:**

Yes a common pattern uses Persistent Disk for the operating system and persistent data while local SSD handles temporary cache.

That combination captures the durability of Persistent Disk alongside the raw performance benefit local SSD offers for temporary data.

#### **Interviewer:**

Have you seen a real incident caused by mistakenly relying on local SSD for data that needed to persist?

#### **Himanshu:**

Yes an application stored session data on local SSD and lost all active sessions during a routine instance replacement.

Moving that session data to a proper persistent store eliminated the recurring disruption from every future instance cycle.

That incident is a clear example of why understanding this distinction matters beyond just theoretical knowledge.
