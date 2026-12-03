# What is Elastic File System and when would you choose it over EBS

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-elastic-file-system-and-when-would-you-choose-it-over-ebs

#### **Interviewer:**

What is Elastic File System and when would you choose it over EBS?

#### **Himanshu:**

EFS is a managed shared file system that multiple instances can mount and access simultaneously over the network.

You would choose it over EBS when multiple instances truly need concurrent access to the same shared file data.

#### **Interviewer:**

Why can EBS not solve this same multi instance shared access need that EFS is specifically designed for?

#### **Himanshu:**

- A standard EBS volume attaches to only one instance at a time rather than being truly shared
- Applications needing concurrent multi instance file access have no way to achieve that with EBS alone
- EFS was purpose built specifically to fill that shared concurrent access gap EBS leaves open

#### **Interviewer:**

What kind of application workload would specifically need this shared concurrent file access EFS provides?

#### **Himanshu:**

A content management system where multiple web servers need to read and write the same uploaded media files fits this pattern well.

Without shared storage each instance would have its own isolated copy leading to inconsistency across the fleet.

#### **Interviewer:**

Would you use EFS for a workload that only ever needs single instance file access without any sharing requirement?

#### **Himanshu:**

No EBS is a better fit there since it offers lower latency and simpler management for single instance exclusive access.

EFS's added complexity and cost only makes sense once real shared access across multiple instances is truly needed.

#### **Interviewer:**

Have you adopted EFS to solve a real shared file access need that EBS could not accommodate?

#### **Himanshu:**

Yes a fleet of web servers needed consistent access to the same uploaded user files which EBS's single instance limitation could not support.

Migrating that shared storage to EFS gave every instance in the fleet consistent access to the same underlying file data.

It resolved a data consistency problem that had been quietly causing issues under the previous per instance storage approach.
