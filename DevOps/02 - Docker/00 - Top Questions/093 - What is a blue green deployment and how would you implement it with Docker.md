# What is a blue green deployment and how would you implement it with Docker

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-blue-green-deployment-and-how-would-you-implement-it-with-docker

#### **Interviewer:**

What is a blue green deployment and how would you implement it with Docker?

#### **Himanshu:**

Two complete fully separate environments blue and green exist side by side.

Only one of them receives live production traffic at any given moment.

#### **Interviewer:**

How would you implement this specifically with Docker containers?

#### **Himanshu:**

- Run the current live version as the blue environment actively receiving all live traffic
- Deploy the new version entirely separately as the green environment
- Test the green environment thoroughly without it receiving any live production traffic yet
- Switch the reverse proxy to point at green instead of blue all at once
- Keep blue around briefly afterward as an immediate rollback target

#### **Interviewer:**

What is the actual benefit of an instantaneous complete cutover like that compared to a gradual rolling deployment?

#### **Himanshu:**

Rollback is dramatically simpler and faster.

The old environment is still sitting there fully intact ready to go not partially torn down.

#### **Interviewer:**

What is the main practical tradeoff of blue green deployment compared to a rolling update approach?

#### **Himanshu:**

Resource cost is the obvious one.

You need double the infrastructure capacity during the actual deployment window itself.

For a large fleet of services that doubled capacity requirement can be a real cost.

#### **Interviewer:**

Have you used blue green deployment for a real specific release?

#### **Himanshu:**

Yes. For a major database migration paired with an application update the risk warranted the ability to instantly roll back.

We ran blue and green fully in parallel and kept blue running for a full day afterward as a safety margin.

For most of our routine deployments we still use rolling updates but for that specific unusually risky release blue green was clearly worth it.
