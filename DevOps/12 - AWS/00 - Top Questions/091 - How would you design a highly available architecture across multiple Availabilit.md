# How would you design a highly available architecture across multiple Availability Zones

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-how-would-you-design-a-highly-available-architecture-across-multiple-availability-zones

#### **Interviewer:**

How would you design a highly available architecture across multiple Availability Zones?

#### **Himanshu:**

Deploy application and database resources redundantly across at least two zones behind a load balancer that spans all of them.

Configure health checks so traffic automatically routes away from any zone experiencing a problem.

#### **Interviewer:**

Why is redundancy across at least two zones considered the minimum baseline for real high availability?

#### **Himanshu:**

- A single zone deployment has no protection against that specific zone's localized failure
- Two zones provide basic redundancy though three offers a meaningfully stronger safety margin
- That minimum baseline reflects the practical tradeoff between cost and real resilience

#### **Interviewer:**

How would the database layer specifically need to be designed to match this multi zone application redundancy?

#### **Himanshu:**

A Multi AZ database deployment with automatic failover ensures the data layer has the same zone level protection as the application.

Without that database level redundancy the application's multi zone design would still have a single point of failure underneath it.

#### **Interviewer:**

Would you consider a highly available architecture complete once it spans multiple zones or is there more to design?

#### **Himanshu:**

Multi zone alone is not complete without also validating failover works and monitoring confirms real health across zones.

Design without testing that the failover behavior functions correctly leaves the architecture unverified rather than truly resilient.

#### **Interviewer:**

Have you designed and validated a multi zone highly available architecture through a real simulated zone failure test?

#### **Himanshu:**

Yes we simulated a zone outage by removing one zone from rotation and confirmed the application continued serving traffic normally.

That validation gave real confidence the architecture would behave correctly during an actual unplanned zone level failure.

It reinforced why testing failover deliberately matters just as much as the initial multi zone design itself.
