# What is a health check's role in automated failover

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-health-checks-role-in-automated-failover

#### **Interviewer:**

What is a health check's role in automated failover?

#### **Himanshu:**

A health check continuously verifies whether a component is functioning and reports that status to the failover system.

Automated failover relies entirely on that signal to decide when to switch away from a failing component.

#### **Interviewer:**

Why does the quality of a health check matter so much for how well automated failover performs?

#### **Himanshu:**

- A weak health check that only pings a port misses deeper functional failures entirely
- Failover decisions are only as good as the signal driving them
- A poor health check can trigger unnecessary failovers or miss real ones that should have triggered one

#### **Interviewer:**

What would a strong health check look like for a database backed API service?

#### **Himanshu:**

A check that verifies the service can truly query the database not just that the process is running.

That deeper check catches failure modes a simple network level ping would completely miss.

#### **Interviewer:**

How would you avoid a health check being too sensitive and triggering unnecessary failovers?

#### **Himanshu:**

Require multiple consecutive failures before triggering rather than reacting to a single transient blip.

Tuning that sensitivity carefully balances fast real failover against avoiding noisy false positives.

#### **Interviewer:**

Have you fixed a health check that was either too weak or too sensitive for a real production system?

#### **Himanshu:**

Yes a health check only verified the process was running and completely missed a service stuck in a deadlock.

Upgrading it to a real functional check that exercised core logic caught that exact failure mode the next time it happened.

That fix directly improved how reliably automated failover triggered when it truly mattered.
