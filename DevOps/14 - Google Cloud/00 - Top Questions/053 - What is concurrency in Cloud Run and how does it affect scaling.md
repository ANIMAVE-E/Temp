# What is concurrency in Cloud Run and how does it affect scaling

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-concurrency-in-cloud-run-and-how-does-it-affect-scaling

#### **Interviewer:**

What is concurrency in Cloud Run and how does it affect scaling?

#### **Himanshu:**

Concurrency defines how many simultaneous requests a single container instance can handle before Cloud Run spins up an additional instance.

A higher concurrency setting means fewer instances handle more requests each while a lower setting spreads requests across more instances.

#### **Interviewer:**

Why does the right concurrency setting matter so much for both cost and performance of a Cloud Run service?

#### **Himanshu:**

- A concurrency setting too high for the application can overwhelm a single instance handling too many simultaneous requests
- A setting too low wastes money spinning up more instances than the workload truly needs
- Matching concurrency to the application's real per request resource usage optimizes both cost and performance together

#### **Interviewer:**

What kind of application would need a lower concurrency setting despite the added cost of running more instances?

#### **Himanshu:**

A CPU intensive application where each request consumes significant resources needs lower concurrency to avoid overwhelming any single instance.

Setting concurrency too high for that kind of workload would degrade performance for every request sharing that overloaded instance.

#### **Interviewer:**

How would you determine the right concurrency setting for a specific application rather than guessing at a default value?

#### **Himanshu:**

Load test the application at different concurrency settings and observe where response time or error rate starts degrading.

That empirical approach reveals the real safe concurrency ceiling for that specific application's actual resource usage pattern.

#### **Interviewer:**

Have you tuned a Cloud Run service's concurrency setting after discovering the default was not well matched to the application?

#### **Himanshu:**

Yes a CPU heavy application was configured with a high default concurrency and was experiencing degraded response times under real load.

Lowering the concurrency setting to match the application's actual resource usage resolved that degradation and stabilized response times.

That tuning was driven by real load testing data rather than assuming the default concurrency setting would automatically fit every workload.
