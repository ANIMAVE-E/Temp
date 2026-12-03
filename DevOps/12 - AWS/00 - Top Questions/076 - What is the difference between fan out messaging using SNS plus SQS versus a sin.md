# What is the difference between fan out messaging using SNS plus SQS versus a single SQS queue

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-fan-out-messaging-using-sns-plus-sqs-versus-a-single-sqs-queue

#### **Interviewer:**

What is the difference between fan out messaging using SNS plus SQS versus a single SQS queue?

#### **Himanshu:**

A single SQS queue delivers each message to exactly one consumer while SNS plus SQS fan out delivers it to every subscribed queue.

Fan out enables multiple independent systems to each receive and process the same event without competing for the same messages.

#### **Interviewer:**

Why would competing for the same messages on a single queue be a problem for a scenario needing multiple independent consumers?

#### **Himanshu:**

- A single queue delivers each message to only one consumer leaving others without that event entirely
- Multiple systems needing the same event would have to coordinate somehow to avoid missing messages
- Fan out through SNS eliminates that coordination problem by giving each subscriber its own independent copy

#### **Interviewer:**

What would happen to the other subscribed queues if one of them fell behind or failed to process messages temporarily?

#### **Himanshu:**

Other queues continue processing normally since each queue operates independently after receiving its own copy from SNS.

That independence is exactly what protects unrelated downstream systems from one struggling consumer's problems.

#### **Interviewer:**

Would you always choose fan out over a single queue whenever more than one system needs to react to an event?

#### **Himanshu:**

Yes whenever multiple truly independent systems need the same event fan out is almost always the better architectural fit.

A single queue only makes sense when exactly one consumer is meant to process each individual message.

#### **Interviewer:**

Have you migrated a single queue architecture to a fan out pattern once a second system needed the same events?

#### **Himanshu:**

Yes a single queue originally served one consumer until a second system also needed to react to the same underlying events.

Migrating to an SNS plus SQS fan out pattern let both systems process independently without either interfering with the other.

That migration avoided the awkward workarounds that trying to share a single queue between two consumers would have required.
