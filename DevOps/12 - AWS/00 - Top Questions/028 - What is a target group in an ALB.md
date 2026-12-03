# What is a target group in an ALB

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-target-group-in-an-alb

#### **Interviewer:**

What is a target group in an ALB?

#### **Himanshu:**

A target group is a set of registered destinations like instances or containers that an ALB routes matching traffic toward.

The ALB uses routing rules to decide which target group handles a given request based on its content.

#### **Interviewer:**

Why does separating destinations into distinct target groups matter for how an application is architected?

#### **Himanshu:**

- Different services behind the same load balancer can be updated or scaled independently through separate target groups
- Health checks are configured per target group letting each service define its own readiness criteria
- That separation lets one ALB efficiently serve multiple distinct backend services at once

#### **Interviewer:**

How would health checks configured on a target group affect traffic routing during a deployment?

#### **Himanshu:**

Unhealthy targets get automatically removed from rotation so traffic only reaches instances confirmed to be responding correctly.

That automatic removal protects users from hitting an instance that is mid deployment or otherwise not yet ready.

#### **Interviewer:**

Would you use a single target group for an entire application or split it across multiple target groups?

#### **Himanshu:**

Split it whenever the application has logically distinct services that deserve independent scaling and health management.

A monolithic application with one deployable unit might reasonably use just a single target group.

#### **Interviewer:**

Have you used multiple target groups behind one ALB to route traffic across truly distinct services?

#### **Himanshu:**

Yes a single ALB routed traffic to separate target groups for an API service and a separate admin dashboard service.

Each target group scaled and deployed independently while sharing the same load balancer and public entry point.

That setup simplified the overall infrastructure compared to running a fully separate load balancer for each service.
