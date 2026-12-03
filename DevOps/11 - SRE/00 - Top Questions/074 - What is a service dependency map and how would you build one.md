# What is a service dependency map and how would you build one

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-service-dependency-map-and-how-would-you-build-one

#### **Interviewer:**

What is a service dependency map and how would you build one?

#### **Himanshu:**

A service dependency map visually shows which services call which other services throughout the whole system.

Building one means combining distributed tracing data with direct input from teams to fill any gaps automated discovery misses.

#### **Interviewer:**

Why is combining automated discovery with direct team input more reliable than using either approach alone?

#### **Himanshu:**

- Automated tracing sometimes misses low volume or rarely triggered dependency paths
- Team input catches context and nuance that raw traffic data alone cannot fully explain
- Together they produce a far more complete and accurate map than either source individually

#### **Interviewer:**

How would you keep a service dependency map from becoming stale as the system continues to evolve?

#### **Himanshu:**

Automate as much of the discovery process as possible so the map updates continuously rather than manually.

A map that requires manual updates tends to fall behind quickly in any actively developed system.

#### **Interviewer:**

What practical value does a dependency map provide beyond just satisfying curiosity about the architecture?

#### **Himanshu:**

It directly informs incident response capacity planning and prioritization of reliability investment across services.

Teams making architectural decisions also rely on it to understand the real impact of proposed changes.

#### **Interviewer:**

Have you built a service dependency map that changed how a team approached a real reliability decision?

#### **Himanshu:**

Yes a dependency map revealed that a seemingly minor internal service sat directly on the path of several critical flows.

That discovery reprioritized reliability investment toward a service the team had previously treated as low priority.

It was a clear demonstration of how visibility alone can reshape where a team focuses its engineering effort.
