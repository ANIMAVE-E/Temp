# What is the difference between SQS standard and FIFO queues

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-sqs-standard-and-fifo-queues

#### **Interviewer:**

What is the difference between SQS standard and FIFO queues?

#### **Himanshu:**

Standard queues offer high throughput with at least once delivery but do not guarantee strict message ordering.

FIFO queues guarantee strict ordering and exactly once processing at the cost of lower overall throughput.

#### **Interviewer:**

Why would a workload accept the lower throughput of FIFO queues in exchange for strict ordering guarantees?

#### **Himanshu:**

- Some workloads like sequential financial transactions break entirely if processed out of order
- Duplicate processing from at least once delivery can cause real correctness problems for certain operations
- That correctness requirement outweighs the throughput cost for the specific use cases that truly need it

#### **Interviewer:**

What kind of workload would be a poor fit for FIFO given its throughput limitations?

#### **Himanshu:**

A high volume workload where message order truly does not matter benefits far more from standard queue throughput.

Forcing that kind of workload onto FIFO adds unnecessary throughput constraint without any real correctness benefit.

#### **Interviewer:**

How would an application need to be designed differently to safely use a standard queue given its at least once delivery?

#### **Himanshu:**

Processing logic needs to be idempotent so handling the same message twice does not cause an incorrect outcome.

That idempotency requirement is a core design consideration whenever using standard queues in a real system.

#### **Interviewer:**

Have you had to choose between standard and FIFO queues for a real workload and explain that tradeoff to a team?

#### **Himanshu:**

Yes an order processing system needed strict sequential handling which made FIFO the clear right choice despite the throughput cost.

A separate high volume logging pipeline on the same team correctly used standard queues since order truly did not matter there.

Explaining that distinction helped the team apply the right queue type to each workload rather than defaulting to one everywhere.
