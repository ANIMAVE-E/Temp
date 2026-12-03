# What is a Dead Letter Topic in Pub/Sub and when would a message end up there

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-dead-letter-topic-in-pubsub-and-when-would-a-message-end-up-there

#### **Interviewer:**

What is a Dead Letter Topic in Pub/Sub and when would a message end up there?

#### **Himanshu:**

A Dead Letter Topic captures messages that repeatedly fail processing after exceeding a defined delivery attempt limit.

A message ends up there when the consumer keeps failing to acknowledge it successfully across multiple retry attempts.

#### **Interviewer:**

Why is having a dedicated dead letter destination important rather than letting a failing message retry indefinitely?

#### **Himanshu:**

- Endless retries on a message that will never succeed waste consumer capacity that could handle other work
- A poisoned message that always fails could otherwise consume disproportionate processing attention
- Isolating it in a dead letter topic lets the team investigate the failure without disrupting normal processing

#### **Interviewer:**

What would you typically do with a message that lands in a dead letter topic?

#### **Himanshu:**

Investigate the root cause of the failure then either fix and reprocess it or discard it if it is truly invalid.

Simply ignoring the dead letter topic defeats its purpose since accumulating failures there still represent real unresolved problems.

#### **Interviewer:**

How would you decide the right retry limit before a message should be moved to the dead letter topic?

#### **Himanshu:**

Base it on whether failures are typically transient needing a few retries or persistent needing immediate investigation instead.

Too low a limit routes recoverable transient failures to the dead letter topic unnecessarily while too high delays needed investigation.

#### **Interviewer:**

Have you used a dead letter topic to catch and diagnose a recurring processing failure in a real system?

#### **Himanshu:**

Yes a subset of messages consistently failed due to an unexpected data format the consumer was not designed to handle.

The dead letter topic isolated those failing messages cleanly while normal processing continued unaffected for everything else.

Investigating that isolated topic quickly revealed the root cause without needing to sift through the healthy message stream.
