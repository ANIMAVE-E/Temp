# How would you design observability for a CI CD pipeline itself

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-design-observability-for-a-ci-cd-pipeline-itself

#### **Interviewer:**

How would you design observability for the CI CD pipeline itself rather than the application it builds?

#### **Himanshu:**

Tracking metrics like job duration queue time and failure rate across every stage of the pipeline.

Logging each stage's actual output centrally so a failure can be traced back without hunting through scattered job consoles.

#### **Interviewer:**

Why would queue time matter as a metric alongside actual job duration?

#### **Himanshu:**

- A job could run fast once started but still wait a long time to begin
- Queue time signals a real capacity problem in available runners or agents
- Tracking both separately shows whether slowness is execution or queuing

#### **Interviewer:**

What would you do once you noticed queue time creeping up across your pipeline?

#### **Himanshu:**

Investigating whether runner capacity needed scaling up or whether jobs were competing for a limited shared pool.

Adding alerting on queue time helps catch that capacity problem before developers start noticing slow pipelines themselves.

#### **Interviewer:**

Would you treat pipeline observability as equally important as application observability?

#### **Himanshu:**

Yes equally important since a slow or unreliable pipeline directly blocks every developer's actual productivity across the entire team.

Pipeline observability is often overlooked until it becomes a real bottleneck nobody had been measuring.

#### **Interviewer:**

Have you built observability for a pipeline and did it surface a problem you would have otherwise missed?

#### **Himanshu:**

Yes we added dashboards tracking job duration queue time and failure rate across our entire pipeline.

That surfaced a capacity issue where one specific runner pool was consistently overloaded and causing real delays nobody had noticed.

Scaling that pool up based on the data we collected fixed the delay without anyone having to guess at the actual root cause.
