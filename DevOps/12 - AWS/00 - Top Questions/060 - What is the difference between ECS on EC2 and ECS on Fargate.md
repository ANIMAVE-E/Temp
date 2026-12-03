# What is the difference between ECS on EC2 and ECS on Fargate

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-ecs-on-ec2-and-ecs-on-fargate

#### **Interviewer:**

What is the difference between ECS on EC2 and ECS on Fargate?

#### **Himanshu:**

ECS on EC2 runs containers on instances you manage yourself while Fargate abstracts the underlying servers away entirely.

Fargate removes the need to size patch or scale the host infrastructure at the cost of somewhat less low level control.

#### **Interviewer:**

Why would a team accept less low level control by choosing Fargate over the more traditional EC2 based approach?

#### **Himanshu:**

- Removing host management responsibility significantly reduces ongoing operational burden
- Fargate scales containers without needing to separately manage the underlying instance fleet capacity
- That tradeoff frees engineering time to focus on application concerns rather than infrastructure management

#### **Interviewer:**

What scenario would still justify choosing ECS on EC2 over the more hands off Fargate option?

#### **Himanshu:**

A need for specific instance types custom host configuration or maximizing cost efficiency at very large predictable scale.

Those cases benefit from the finer control EC2 provides even at the cost of the added management responsibility.

#### **Interviewer:**

How would the cost comparison between these two options typically play out for a real workload?

#### **Himanshu:**

Fargate generally costs more per unit of compute but that premium often offsets against reduced operational overhead.

At very large predictable scale EC2's lower raw cost can outweigh Fargate's operational simplicity benefit.

#### **Interviewer:**

Have you migrated a workload between ECS on EC2 and Fargate and found the tradeoff worth making?

#### **Himanshu:**

Yes a small team running ECS on EC2 was spending significant time managing instance capacity for a relatively modest workload.

Migrating to Fargate removed that management burden entirely and the added cost was easily justified by the freed up engineering time.

That migration made sense specifically because the team's scale did not yet justify EC2's cost efficiency advantage.
