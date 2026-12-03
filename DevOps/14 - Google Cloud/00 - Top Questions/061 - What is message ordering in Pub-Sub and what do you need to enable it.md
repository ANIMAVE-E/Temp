# What is message ordering in Pub/Sub and what do you need to enable it

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-message-ordering-in-pubsub-and-what-do-you-need-to-enable-it

#### **Interviewer:**

What is message ordering in Pub/Sub and what do you need to enable it?

#### **Himanshu:**

Message ordering guarantees messages within the same ordering key get delivered in the order they were published.

Enabling it requires turning on ordering at the subscription level and assigning an ordering key to each published message.

#### **Interviewer:**

Why does Pub/Sub require this specific ordering key mechanism rather than guaranteeing strict order across every message by default?

#### **Himanshu:**

- Strict global ordering across every message would significantly limit the service's overall throughput and scalability
- Ordering keys let related messages stay ordered relative to each other while unrelated messages can still process in parallel
- That design balances real ordering needs against the scale Pub/Sub is fundamentally built to support

#### **Interviewer:**

What kind of application would specifically need message ordering rather than accepting Pub/Sub's default unordered delivery?

#### **Himanshu:**

A system processing sequential state changes for the same entity like an order status update needs those events to arrive in the right order.

Processing that kind of state change out of order could produce an incorrect final state for the affected entity.

#### **Interviewer:**

Would you enable ordering broadly across every topic or reserve it for specific use cases truly needing it?

#### **Himanshu:**

Reserve it for use cases truly needing ordering since enabling it can reduce throughput compared to Pub/Sub's default unordered mode.

Applying it universally without a real ordering requirement adds unnecessary throughput cost without a corresponding benefit.

#### **Interviewer:**

Have you enabled message ordering to solve a real correctness problem caused by out of order message processing?

#### **Himanshu:**

Yes an order status pipeline occasionally processed a completion event before its corresponding creation event due to unordered delivery.

Enabling ordering with an entity specific ordering key resolved that sequencing problem and guaranteed events processed in the correct order.

That fix directly addressed a correctness bug that unordered delivery had been quietly causing before the root cause was identified.
