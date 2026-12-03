# What is a golden signal in monitoring

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-a-golden-signal-in-monitoring

#### **Interviewer:**

What is a golden signal in monitoring?

#### **Himanshu:**

A golden signal is one of a small set of core metrics considered essential for understanding a service's health.

The idea is that a handful of well chosen signals cover most situations without needing to watch everything at once.

#### **Interviewer:**

Why would a team want to limit itself to a small set of signals rather than watching every available metric?

#### **Himanshu:**

- Too many dashboards competing for attention leads to important signals getting lost
- A small consistent set is easier for every engineer to remember and check quickly
- It gives a shared baseline across services rather than each team inventing its own approach

#### **Interviewer:**

Would golden signals ever be insufficient on their own for a real investigation?

#### **Himanshu:**

Yes they are a starting point for noticing something is wrong not a complete diagnostic toolkit.

Once a golden signal flags a problem deeper logs and traces are usually still needed to find the cause.

#### **Interviewer:**

Would you apply the same golden signals to every kind of service regardless of what it does?

#### **Himanshu:**

The core idea generalizes well but the specific signals sometimes need adapting to the service's shape.

A queue based worker cares about backlog depth in a way a simple request response API does not.

#### **Interviewer:**

Have you set up golden signal dashboards for a real fleet of services and did they help spot problems fast?

#### **Himanshu:**

Yes we standardized a golden signal dashboard template applied consistently across every service we owned.

That consistency meant any engineer could check the health of an unfamiliar service in seconds.

It became the first place anyone looked whenever something felt off during an incident.
