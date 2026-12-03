# What is a shard in Kinesis and how does it affect throughput

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-shard-in-kinesis-and-how-does-it-affect-throughput

#### **Interviewer:**

What is a shard in Kinesis and how does it affect throughput?

#### **Himanshu:**

A shard is the base throughput unit of a Kinesis stream each supporting a fixed amount of read and write capacity.

More shards mean more overall stream throughput since each one contributes its own independent slice of capacity.

#### **Interviewer:**

Why does adding shards specifically increase throughput rather than simply adding more processing power to existing ones?

#### **Himanshu:**

- Kinesis throughput scales by adding parallel units of capacity rather than making individual units faster
- Each shard operates independently allowing the stream's total capacity to grow linearly as shards are added
- That horizontal scaling model mirrors how many other distributed systems achieve scale

#### **Interviewer:**

How would data get distributed across multiple shards within the same stream?

#### **Himanshu:**

A partition key on each record determines which shard it lands on similar to how partition keys work in DynamoDB.

Poor partition key distribution can create a hot shard just like a poorly designed DynamoDB partition key can create a hot partition.

#### **Interviewer:**

Would you always provision more shards than currently needed to leave room for future growth?

#### **Himanshu:**

Some headroom is reasonable but significant overprovisioning wastes money on capacity the stream may never use at all.

Kinesis also supports resharding later making it unnecessary to overprovision heavily from the very start.

#### **Interviewer:**

Have you diagnosed a Kinesis throughput problem that traced back to insufficient shard count or poor shard distribution?

#### **Himanshu:**

Yes a stream was throttling despite the account having plenty of overall Kinesis capacity available elsewhere.

Investigating revealed the stream simply did not have enough shards provisioned for its actual real time throughput needs.

Increasing shard count resolved the throttling immediately and confirmed the root cause was capacity rather than anything else.
