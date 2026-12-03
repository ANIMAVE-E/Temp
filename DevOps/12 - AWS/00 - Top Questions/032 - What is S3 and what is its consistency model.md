# What is S3 and what is its consistency model

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-s3-and-what-is-its-consistency-model

#### **Interviewer:**

What is S3 and what is its consistency model?

#### **Himanshu:**

S3 is AWS's object storage service designed for durability and virtually unlimited scale for storing any kind of file.

Its consistency model today provides strong read after write consistency for all operations across the whole service.

#### **Interviewer:**

Why did S3's consistency model matter so much to applications that predate the current strong consistency guarantee?

#### **Himanshu:**

- Older eventual consistency meant a read right after a write could sometimes return stale data
- Applications had to design around that uncertainty with retries or careful sequencing
- The move to strong consistency removed an entire class of subtle application level workarounds

#### **Interviewer:**

What kinds of application bugs would this older eventual consistency model have historically caused?

#### **Himanshu:**

A process writing an object and immediately reading it back could occasionally get an outdated or missing result.

Those intermittent failures were notoriously hard to reproduce and debug given their timing dependent nature.

#### **Interviewer:**

Would an application built years ago assuming eventual consistency still need those defensive workarounds today?

#### **Himanshu:**

Not strictly since strong consistency is now guaranteed though removing old workarounds should still be tested carefully.

Leaving unnecessary retry logic in place is harmless but understanding it is no longer strictly required is still useful.

#### **Interviewer:**

Have you worked with an application that had defensive workarounds built around S3's old consistency behavior?

#### **Himanshu:**

Yes an older codebase had retry loops specifically written to handle stale reads right after a write to S3.

Understanding that the underlying consistency model had since improved helped explain why that defensive code existed in the first place.

It was a good reminder that infrastructure behavior can improve over time even while old application code still assumes the past.
