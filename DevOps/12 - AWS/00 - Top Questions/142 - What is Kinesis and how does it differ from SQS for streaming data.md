# What is Kinesis and how does it differ from SQS for streaming data

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-kinesis-and-how-does-it-differ-from-sqs-for-streaming-data

#### **Interviewer:**

What is Kinesis and how does it differ from SQS for streaming data?

#### **Himanshu:**

Kinesis is built for high throughput real time data streaming where many consumers can independently read the same stream of records.

SQS is designed around discrete message queuing where a message is typically consumed once rather than replayed by multiple independent readers.

#### **Interviewer:**

Why does this multi consumer replay capability matter so much for the kind of workloads Kinesis is designed to support?

#### **Himanshu:**

- Multiple independent systems often need to process the same stream of events for entirely different purposes
- Kinesis lets each consumer track its own position and replay the stream independently of other consumers
- SQS's single consumption model has no natural way to support that kind of independent multi consumer replay

#### **Interviewer:**

What kind of workload would specifically benefit from Kinesis's streaming model over SQS's discrete queuing model?

#### **Himanshu:**

Real time analytics processing the same event stream for multiple purposes like fraud detection and dashboard updates fits Kinesis well.

Each of those consumers reads the same underlying stream independently which SQS's single consumption model was never designed to support.

#### **Interviewer:**

Would you choose Kinesis for a simple workload where a message only ever needs to be processed once by a single consumer?

#### **Himanshu:**

No SQS is simpler and better suited for that kind of straightforward single consumer processing pattern.

Kinesis's added complexity only pays off once the multi consumer streaming capability is truly needed for the workload.

#### **Interviewer:**

Have you chosen between Kinesis and SQS for a real workload based on whether multiple consumers needed to process the same data?

#### **Himanshu:**

Yes an event stream needed processing by both a real time alerting system and a separate batch analytics pipeline simultaneously.

Kinesis let both consumers independently process the same stream at their own pace which SQS's single consumption model could not support.

That choice reflected matching the tool to the specific multi consumer requirement rather than defaulting to the simpler queue option.
