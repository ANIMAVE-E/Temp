# What is the difference between Lambda concurrency and reserved concurrency

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-lambda-concurrency-and-reserved-concurrency

#### **Interviewer:**

What is the difference between Lambda concurrency and reserved concurrency?

#### **Himanshu:**

Concurrency is the number of simultaneous executions a function is currently running at any given moment.

Reserved concurrency sets a guaranteed and capped limit for a specific function ensuring it always has capacity while also bounding it.

#### **Interviewer:**

Why would you want to cap a function's concurrency rather than letting it scale as high as needed?

#### **Himanshu:**

- An uncapped function could consume the account's entire shared concurrency pool during a spike
- That consumption would starve other functions sharing the same account wide concurrency limit
- Reserved concurrency protects both the function itself and every other function sharing the account

#### **Interviewer:**

What would happen to requests exceeding a function's reserved concurrency limit?

#### **Himanshu:**

Additional invocations get throttled rather than running which the calling system needs to handle gracefully.

That throttling behavior needs to be designed for explicitly rather than assumed away during normal operation.

#### **Interviewer:**

Would you set reserved concurrency on every Lambda function in an account by default?

#### **Himanshu:**

Not necessarily reserve it specifically for critical functions where protecting guaranteed capacity matters most.

Applying it everywhere without consideration can reduce the shared pool available for less critical functions.

#### **Interviewer:**

Have you used reserved concurrency to protect a critical function from being starved by a noisy neighbor function?

#### **Himanshu:**

Yes a batch processing function occasionally consumed most of the account's concurrency during large backlogs.

Setting reserved concurrency on a critical customer facing function guaranteed it capacity even during those batch processing spikes.

That change prevented a recurring pattern where unrelated background work had been quietly degrading customer facing performance.
