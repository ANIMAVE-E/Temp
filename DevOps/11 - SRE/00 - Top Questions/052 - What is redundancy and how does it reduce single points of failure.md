# What is redundancy and how does it reduce single points of failure

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-redundancy-and-how-does-it-reduce-single-points-of-failure

#### **Interviewer:**

What is redundancy and how does it reduce single points of failure?

#### **Himanshu:**

Redundancy means running multiple copies of a component so the failure of one does not take down the whole system.

It directly removes single points of failure by ensuring no individual component's failure is fatal on its own.

#### **Interviewer:**

Why is simply adding more copies of a component not always enough to eliminate the risk?

#### **Himanshu:**

- Redundant copies sharing the same underlying infrastructure can still fail together
- Poor routing between redundant copies can leave traffic stuck pointing at a failed one
- True redundancy requires isolation not just duplication of the component itself

#### **Interviewer:**

What does proper isolation look like when designing redundancy for a critical component?

#### **Himanshu:**

Placing redundant copies across separate physical infrastructure like different racks zones or regions entirely.

Without that separation a single infrastructure failure could still take out every redundant copy at once.

#### **Interviewer:**

Is there a downside to adding redundancy beyond the obvious extra infrastructure cost?

#### **Himanshu:**

Yes redundancy adds complexity in coordination and consistency that a single instance never had to deal with.

That tradeoff is usually worth it for critical components but not necessarily for every minor piece of a system.

#### **Interviewer:**

Have you added redundancy to a component and later validated it removed the single point of failure?

#### **Himanshu:**

Yes after adding a second database replica in a different zone we tested a full zone outage in a chaos experiment.

The system stayed up throughout that test confirming the redundancy truly closed the previous risk.

Validating it under a real simulated failure gave far more confidence than the architecture diagram alone ever could.
