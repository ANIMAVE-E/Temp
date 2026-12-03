# What is CodeDeploy and how does it manage rolling or blue green deployments

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-codedeploy-and-how-does-it-manage-rolling-or-blue-green-deployments

#### **Interviewer:**

What is CodeDeploy and how does it manage rolling or blue green deployments?

#### **Himanshu:**

CodeDeploy automates application deployment to EC2 Lambda or ECS handling the mechanics of rolling out a new version safely.

It manages rolling deployments by gradually replacing instances and blue green by shifting traffic to an entirely separate new environment.

#### **Interviewer:**

Why does automating this deployment mechanics matter compared to manually orchestrating instance replacement or traffic shifting?

#### **Himanshu:**

- Manual orchestration of a rolling deployment across many instances is tedious and error prone
- CodeDeploy handles health checks and automatic rollback if a deployment starts failing partway through
- That automation removes a significant source of human error during a truly risky deployment moment

#### **Interviewer:**

What would CodeDeploy do automatically if health checks failed partway through a rolling deployment?

#### **Himanshu:**

It can automatically halt the deployment and roll back to the previous known good version without manual intervention.

That automatic safety net protects against a bad deployment silently continuing to roll out despite clear signs of failure.

#### **Interviewer:**

Would you choose rolling or blue green deployment for a service where any brief downtime is truly unacceptable?

#### **Himanshu:**

Blue green since it maintains a fully separate running environment allowing instant traffic shift with essentially zero downtime.

A rolling deployment still briefly reduces available capacity during the transition which blue green avoids entirely.

#### **Interviewer:**

Have you used CodeDeploy's automatic rollback capability to recover from a real bad deployment quickly?

#### **Himanshu:**

Yes a deployment introduced a bug that failed health checks and CodeDeploy automatically rolled back before most users were affected.

Without that automation the team would have needed to manually detect and revert the bad deployment much more slowly.

That automatic safety net turned what could have been a significant incident into a barely noticeable blip for users.
