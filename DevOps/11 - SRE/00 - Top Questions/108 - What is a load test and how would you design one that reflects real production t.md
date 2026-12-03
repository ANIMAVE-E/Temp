# What is a load test and how would you design one that reflects real production traffic

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-load-test-and-how-would-you-design-one-that-reflects-real-production-traffic

#### **Interviewer:**

What is a load test and how would you design one that reflects real production traffic?

#### **Himanshu:**

A load test simulates expected traffic against a system to validate it can handle that volume before real users do.

Designing one that reflects reality means modeling actual traffic patterns rather than a simplistic uniform request stream.

#### **Interviewer:**

Why does a simplistic uniform request stream fail to reveal problems a realistic traffic pattern would expose?

#### **Himanshu:**

- Real traffic includes bursts and mixed request types that a uniform stream never replicates
- Certain endpoints under real usage receive far more load than others in ways uniform testing ignores
- A system tuned only against uniform load can still fail badly under realistic uneven traffic

#### **Interviewer:**

What data sources would you use to model realistic traffic patterns for a load test?

#### **Himanshu:**

Historical production traffic logs showing real request mix timing and volume across a representative time period.

Replaying or approximating that real pattern gives far more confidence than a synthetic guess at typical usage.

#### **Interviewer:**

How would you decide what peak multiplier to test against beyond current normal traffic levels?

#### **Himanshu:**

Base it on historical peak events plus a safety margin for unexpected growth or an unplanned traffic spike.

Testing only slightly above current normal levels leaves the system unvalidated against truly unusual conditions.

#### **Interviewer:**

Have you designed a load test that revealed a scaling problem a simpler test would have completely missed?

#### **Himanshu:**

Yes a load test modeled on real traffic revealed a specific endpoint bottleneck that uniform load testing had never surfaced.

Fixing that specific endpoint before launch prevented what would likely have been a painful production incident later.

It reinforced why realistic traffic modeling matters far more than simply hitting a system with generic load.
