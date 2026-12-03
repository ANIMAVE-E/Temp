# What is the difference between provisioned concurrency and reserved concurrency

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-provisioned-concurrency-and-reserved-concurrency

#### **Interviewer:**

What is the difference between provisioned concurrency and reserved concurrency?

#### **Himanshu:**

Provisioned concurrency keeps environments pre warmed to eliminate cold starts while reserved concurrency simply caps and guarantees a concurrency limit.

Reserved concurrency is about capacity allocation and protection while provisioned concurrency is specifically about eliminating cold start latency.

#### **Interviewer:**

Why is it easy to confuse these two settings given how similar their names sound despite serving distinctly different purposes?

#### **Himanshu:**

- Both settings involve the word concurrency and both relate to Lambda's execution environment management
- Reserved concurrency addresses capacity allocation while provisioned concurrency addresses cold start latency specifically
- That naming similarity despite different purposes is a common source of confusion for engineers new to Lambda

#### **Interviewer:**

Could a function use both reserved and provisioned concurrency together and would that make sense?

#### **Himanshu:**

Yes reserved concurrency guarantees capacity while provisioned concurrency within that capacity ensures it stays warm and ready.

Combining both addresses capacity guarantee and cold start elimination simultaneously for a truly critical function.

#### **Interviewer:**

What would happen if a team set provisioned concurrency without also setting reserved concurrency for the same function?

#### **Himanshu:**

The function still benefits from warm environments but without the same guaranteed capacity protection reserved concurrency would provide.

Each setting can be used independently depending on whether the concern is latency or guaranteed availability of capacity.

#### **Interviewer:**

Have you had to explain the difference between these two settings to a team that had confused their intended purposes?

#### **Himanshu:**

Yes a team set reserved concurrency expecting it to fix cold starts and was confused when latency spikes continued regardless.

Clarifying that provisioned concurrency was the actual setting needed for cold start elimination resolved their confusion and fixed the real problem.

That conversation is a good example of why understanding each setting's specific purpose matters beyond just their similar sounding names.
