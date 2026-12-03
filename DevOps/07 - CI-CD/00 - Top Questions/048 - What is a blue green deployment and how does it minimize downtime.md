# What is a blue green deployment and how does it minimize downtime

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-blue-green-deployment-and-how-does-it-minimize-downtime

#### **Interviewer:**

What is a blue green deployment and how does it minimize downtime?

#### **Himanshu:**

Running two complete separate environments. One actively serving live traffic while the other holds the new version being deployed.

Once the new version is verified traffic switches over entirely. Making the cutover instant with essentially zero downtime.

#### **Interviewer:**

What would be involved in verifying the new environment before switching traffic over to it?

#### **Himanshu:**

- Running smoke tests against the new environment while it is not yet receiving real traffic
- Confirming its own health checks are passing consistently
- Optionally routing a small amount of real traffic to it before the full cutover

#### **Interviewer:**

Why does blue green provide such a fast rollback compared to other deployment strategies?

#### **Himanshu:**

Because the old version stays fully running and available in its own environment even after the cutover. Rolling back is simply switching traffic back to it.

That instant rollback capability is one of blue green's biggest advantages over strategies where the old version has already been partially or fully removed.

#### **Interviewer:**

What is the actual real cost tradeoff that comes with blue green's safety benefits?

#### **Himanshu:**

Running two complete environments simultaneously means real doubled infrastructure cost during that transition period.

For critical services that cost is often worth the safety benefit. For less critical services it might be a real cost not worth paying for every single deployment.

#### **Interviewer:**

Have you used blue green for a real service and did that instant rollback capability get used during an actual incident?

#### **Himanshu:**

Yes a blue green deployment for our critical payment service once revealed an issue shortly after cutover that our smoke tests had not caught.

Switching traffic back to the still fully running old environment took literally seconds and completely avoided what could have been a serious extended outage.

That real incident was exactly the kind of scenario blue green's added infrastructure cost was specifically meant to protect against. And it delivered on that promise.
