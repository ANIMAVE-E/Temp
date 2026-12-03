# What is the difference between a health check endpoint and a readiness probe

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-a-health-check-endpoint-and-a-readiness-probe

#### **Interviewer:**

What is the difference between a health check endpoint and a readiness probe?

#### **Himanshu:**

A health check endpoint typically confirms a process is running and responsive at all.

A readiness probe specifically confirms whether the process is ready to accept real traffic right now.

#### **Interviewer:**

Why would a process be running and responsive yet still not be ready for traffic?

#### **Himanshu:**

- It might still be loading a large cache or config before it can safely serve requests
- It might have temporarily lost a required downstream connection
- In both cases the process is alive but should not receive traffic until the condition clears

#### **Interviewer:**

What would happen if a system only checked liveness and ignored readiness entirely?

#### **Himanshu:**

Traffic could get routed to an instance that is technically alive but not able to serve it correctly.

That gap causes real request failures the system's own health signal never flagged as a problem.

#### **Interviewer:**

Would you ever want a readiness probe to fail intentionally even though the process is healthy?

#### **Himanshu:**

Yes during a graceful shutdown marking readiness false first lets load balancers stop sending new traffic.

The process stays alive long enough to finish in flight requests before finally terminating.

#### **Interviewer:**

Have you used readiness probes to avoid routing traffic to an instance that was not truly ready?

#### **Himanshu:**

Yes an instance starting up needed several seconds to warm its cache before serving requests correctly.

The readiness probe kept it out of rotation during that warmup window preventing early request failures.

Without that probe traffic would have hit the instance immediately and returned incorrect results.
