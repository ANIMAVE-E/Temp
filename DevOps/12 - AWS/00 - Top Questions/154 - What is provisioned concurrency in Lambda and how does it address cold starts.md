# What is provisioned concurrency in Lambda and how does it address cold starts

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-provisioned-concurrency-in-lambda-and-how-does-it-address-cold-starts

#### **Interviewer:**

What is provisioned concurrency in Lambda and how does it address cold starts?

#### **Himanshu:**

Provisioned concurrency keeps a specified number of execution environments pre initialized and ready to handle requests immediately.

It addresses cold starts by removing the initialization step from the critical path since those environments are already warm.

#### **Interviewer:**

Why does pre initializing environments specifically eliminate cold starts rather than just making them shorter?

#### **Himanshu:**

- A cold start happens specifically because an environment needs initialization before it can run
- Provisioned concurrency completes that initialization ahead of time before any request ever arrives
- That timing shift means the request never experiences the initialization delay at all

#### **Interviewer:**

What is the cost tradeoff of using provisioned concurrency compared to standard on demand Lambda invocation?

#### **Himanshu:**

You pay for the provisioned capacity continuously regardless of whether it is actively handling requests at any given moment.

That ongoing cost needs to be weighed against how much the eliminated cold start latency truly matters for the use case.

#### **Interviewer:**

Would you apply provisioned concurrency to every function in an application or only specific latency sensitive ones?

#### **Himanshu:**

Reserve it for latency sensitive functions since applying it everywhere erases much of serverless's natural cost efficiency benefit.

Most background or asynchronous functions can tolerate occasional cold starts without any real user facing consequence.

#### **Interviewer:**

Have you applied provisioned concurrency to a specific function and measured the resulting elimination of cold start latency?

#### **Himanshu:**

Yes a customer facing API function had noticeable cold start spikes that provisioned concurrency completely eliminated afterward.

Latency became consistently predictable which mattered far more for that specific function than the added ongoing capacity cost.

That targeted application balanced cost and performance far better than applying provisioned concurrency broadly would have.
