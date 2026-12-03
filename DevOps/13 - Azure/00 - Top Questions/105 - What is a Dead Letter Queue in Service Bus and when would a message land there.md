# What is a Dead Letter Queue in Service Bus and when would a message land there

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-dead-letter-queue-in-service-bus-and-when-would-a-message-land-there

#### **Interviewer:**

What is a Dead Letter Queue in Service Bus and when would a message land there?

#### **Himanshu:**

A Dead Letter Queue captures messages that repeatedly fail processing after exceeding a defined retry limit or expiration.

A message lands there when the consumer keeps failing to process it successfully or when it exceeds its configured time to live.

#### **Interviewer:**

Why is having a dedicated dead letter queue important rather than letting a failing message retry indefinitely?

#### **Himanshu:**

- Endless retries on a message that will never succeed waste consumer capacity that could handle other work
- A poisoned message that always fails could otherwise block the queue for everything behind it
- Isolating it in a dead letter queue lets the team investigate the failure without disrupting normal processing

#### **Interviewer:**

What would you typically do with a message that lands in a dead letter queue?

#### **Himanshu:**

Investigate the root cause of the failure then either fix and reprocess it or discard it if it is truly invalid.

Simply ignoring the dead letter queue defeats its purpose since accumulating failures there still represent real unresolved problems.

#### **Interviewer:**

How would you decide the right retry limit before a message should be moved to the dead letter queue?

#### **Himanshu:**

Base it on whether failures are typically transient needing a few retries or persistent needing immediate investigation instead.

Too low a limit routes recoverable transient failures to the dead letter queue unnecessarily while too high delays needed investigation.

#### **Interviewer:**

Have you used a dead letter queue to catch and diagnose a recurring processing failure in a real system?

#### **Himanshu:**

Yes a subset of messages consistently failed due to an unexpected data format the consumer was not designed to handle.

The dead letter queue isolated those failing messages cleanly while normal processing continued unaffected for everything else.

Investigating that isolated queue quickly revealed the root cause without needing to sift through the healthy message stream.
