# What is Azure Front Door and how does it differ from Application Gateway

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-front-door-and-how-does-it-differ-from-application-gateway

#### **Interviewer:**

What is Azure Front Door and how does it differ from Application Gateway?

#### **Himanshu:**

Front Door operates at the global edge routing traffic to the nearest healthy backend across multiple regions.

Application Gateway operates within a single region providing regional load balancing rather than global edge distribution.

#### **Interviewer:**

Why would a workload need Front Door's global reach rather than simply relying on Application Gateway within one region?

#### **Himanshu:**

- A global user base benefits from routing to the geographically nearest backend for lower latency
- Front Door provides automatic failover across regions which a single region Application Gateway cannot offer
- That global reach matters specifically for applications with users or backends spread across multiple regions

#### **Interviewer:**

Would you use both Front Door and Application Gateway together within the same overall architecture?

#### **Himanshu:**

Yes a common pattern uses Front Door for global routing with Application Gateway handling detailed routing within each individual region.

That combination captures both global distribution and Application Gateway's rich regional level routing capability together.

#### **Interviewer:**

What scenario would make Application Gateway alone sufficient without needing Front Door's added global capability?

#### **Himanshu:**

A single region application with all its users concentrated in that same region has little need for global edge distribution.

Adding Front Door for that kind of single region workload would introduce unnecessary complexity without a corresponding real benefit.

#### **Interviewer:**

Have you deployed Front Door in front of a multi region application and seen it improve latency for a geographically distributed user base?

#### **Himanshu:**

Yes an application with users across three continents saw noticeably improved latency once Front Door routed each user to their nearest region.

Before that change every user was routed to a single central region regardless of how far away they were truly located.

That improvement was a clear demonstration of why global edge routing matters specifically for a geographically spread user base.
