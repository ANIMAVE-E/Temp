# What is the difference between Kinesis Data Streams and Kinesis Data Firehose

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-kinesis-data-streams-and-kinesis-data-firehose

#### **Interviewer:**

What is the difference between Kinesis Data Streams and Kinesis Data Firehose?

#### **Himanshu:**

Data Streams gives you direct low level control over the stream requiring you to build consumers processing records yourself.

Firehose is a fully managed delivery service that automatically loads streaming data into a destination like S3 or Redshift without custom consumer code.

#### **Interviewer:**

Why would a team choose Data Streams's added complexity over Firehose's simpler fully managed delivery model?

#### **Himanshu:**

- Data Streams enables custom real time processing logic that Firehose's simpler delivery model does not support
- Multiple independent consumers with different processing needs require Data Streams's lower level flexibility
- Firehose is optimized purely for delivery rather than for custom in stream processing

#### **Interviewer:**

What scenario would clearly favor Firehose's simplicity over building custom consumers on Data Streams?

#### **Himanshu:**

Simply loading streaming data into S3 or Redshift for later analysis without any real time processing need fits Firehose perfectly.

Building custom Data Streams consumers for that straightforward delivery only use case would be unnecessary added complexity.

#### **Interviewer:**

Would you ever use both Data Streams and Firehose together within the same overall data pipeline?

#### **Himanshu:**

Yes a common pattern has Firehose consume from a Data Streams source delivering data to storage while other custom consumers process it in real time.

That combination captures both real time processing flexibility and simple reliable delivery to a durable storage destination.

#### **Interviewer:**

Have you chosen between Data Streams and Firehose for a real pipeline based on whether custom real time processing was needed?

#### **Himanshu:**

Yes a pipeline simply needed to land streaming data in S3 for later batch analysis with no real time processing requirement at all.

Firehose handled that delivery need directly without requiring the team to build and maintain any custom Data Streams consumer code.

That choice avoided unnecessary complexity since the simpler managed delivery option fully matched what the pipeline needed.
