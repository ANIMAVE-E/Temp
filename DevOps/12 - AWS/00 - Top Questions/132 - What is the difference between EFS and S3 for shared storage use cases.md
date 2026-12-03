# What is the difference between EFS and S3 for shared storage use cases

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-efs-and-s3-for-shared-storage-use-cases

#### **Interviewer:**

What is the difference between EFS and S3 for shared storage use cases?

#### **Himanshu:**

EFS behaves like a traditional file system with directories and POSIX semantics that applications mount directly.

S3 is object storage accessed through an API without a traditional file system interface or the same directory based semantics.

#### **Interviewer:**

Why would an application specifically need EFS's file system semantics rather than adapting to work with S3's object model?

#### **Himanshu:**

- Legacy applications often expect a traditional file system interface they cannot easily be rewritten to avoid
- POSIX file locking and directory structures are assumptions baked deeply into some existing application code
- Rewriting that application to use S3's object API instead can be a significant and sometimes impractical engineering effort

#### **Interviewer:**

What advantage would S3 offer over EFS for a workload that could be adapted to use either storage model?

#### **Himanshu:**

S3 typically offers lower cost at scale along with stronger durability guarantees and simpler integration with many AWS services.

For a workload with flexibility in its storage model S3 is often the more cost effective and operationally simpler choice.

#### **Interviewer:**

Would you migrate an application from EFS to S3 purely for the cost benefit even if it required real engineering work?

#### **Himanshu:**

It depends on whether the cost savings justify the migration effort relative to the application's overall scale and lifespan.

A small short lived application might not justify that investment while a large long running one often would.

#### **Interviewer:**

Have you had to choose between EFS and S3 for a real application and weighed the tradeoff between the two storage models?

#### **Himanshu:**

Yes a legacy application expecting traditional file system semantics stayed on EFS since rewriting it for S3 was not practical short term.

A newer application built with S3 in mind from the start avoided that constraint entirely and captured the cost benefit from day one.

That contrast showed how much the right storage choice depends on whether an application was designed with it in mind upfront.
