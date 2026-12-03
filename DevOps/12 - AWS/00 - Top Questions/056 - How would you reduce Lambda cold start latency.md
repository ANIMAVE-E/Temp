# How would you reduce Lambda cold start latency

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-how-would-you-reduce-lambda-cold-start-latency

#### **Interviewer:**

How would you reduce Lambda cold start latency?

#### **Himanshu:**

Provisioned concurrency keeps a set number of environments warm and ready rather than relying purely on demand driven initialization.

Reducing package size and choosing a lighter runtime also shrinks the initialization time when a cold start does occur.

#### **Interviewer:**

Why does provisioned concurrency specifically eliminate the cold start problem rather than just reducing its severity?

#### **Himanshu:**

- Provisioned environments are already initialized before a request ever arrives
- That pre warming removes the initialization step from the critical path of the incoming request entirely
- It trades ongoing cost for consistently low latency regardless of traffic pattern

#### **Interviewer:**

What is the cost tradeoff of using provisioned concurrency to solve this cold start problem?

#### **Himanshu:**

You pay for the provisioned capacity continuously rather than only during actual execution time as with standard on demand invocation.

That ongoing cost needs to be weighed against how much the latency improvement truly matters for the specific use case.

#### **Interviewer:**

Would you apply provisioned concurrency broadly across every Lambda function or reserve it for specific cases?

#### **Himanshu:**

Reserve it for latency sensitive functions since applying it everywhere would erase much of serverless's natural cost efficiency.

Most background or batch processing functions can tolerate occasional cold starts without any real user facing impact.

#### **Interviewer:**

Have you applied provisioned concurrency to a specific function and measured the resulting latency improvement?

#### **Himanshu:**

Yes a customer facing API function had noticeable cold start spikes that provisioned concurrency completely eliminated.

Latency became consistently predictable afterward which mattered far more for that specific function than the added cost.

That targeted application of provisioned concurrency balanced cost and performance far better than applying it broadly would have.
