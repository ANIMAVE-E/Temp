# What is the maximum execution time for a Lambda function and how does that shape its use cases

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-maximum-execution-time-for-a-lambda-function-and-how-does-that-shape-its-use-cases

#### **Interviewer:**

What is the maximum execution time for a Lambda function and how does that shape its use cases?

#### **Himanshu:**

Lambda functions have a hard maximum execution timeout of fifteen minutes per invocation.

That limit shapes Lambda toward short lived event driven tasks rather than long running processes or batch jobs.

#### **Interviewer:**

Why does this hard timeout push certain workload types away from Lambda entirely toward other AWS services?

#### **Himanshu:**

- A workload that truly needs hours to complete simply cannot run within Lambda's execution model
- Forcing a long process to artificially break into smaller Lambda invocations adds unnecessary complexity
- Services designed for longer running work like ECS or Batch are a better fit for that kind of workload

#### **Interviewer:**

How would you redesign a long running process to fit within Lambda's execution time constraint if you still wanted to use it?

#### **Himanshu:**

Break the work into smaller chunks processed across multiple invocations often coordinated through a queue or state machine.

That redesign adds real complexity so it should only be pursued when Lambda's other benefits truly justify the tradeoff.

#### **Interviewer:**

Would you say this execution time limit is a meaningful constraint for most typical Lambda use cases?

#### **Himanshu:**

For most event driven and API style workloads fifteen minutes is more than sufficient and rarely becomes a real constraint.

It only becomes limiting for a specific narrower category of truly long running batch or processing workloads.

#### **Interviewer:**

Have you had to move a workload off Lambda specifically because it hit this execution time constraint?

#### **Himanshu:**

Yes a data processing job originally built on Lambda started exceeding the fifteen minute limit as data volume grew over time.

Migrating that job to a container based service designed for longer execution resolved the constraint cleanly.

That migration reinforced why matching the compute service to the workload's actual execution profile matters from the start.
