# How would you handle a partial deployment failure across multiple regions

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-handle-a-partial-deployment-failure-across-multiple-regions

#### **Interviewer:**

How would you handle a partial deployment failure across multiple regions?

#### **Himanshu:**

Rolling back only the affected regions rather than assuming every region needs the same recovery action.

Automated health checks per region help detect exactly which ones failed rather than guessing across the whole fleet.

#### **Interviewer:**

Why would rolling back only the affected regions matter rather than rolling back everywhere for safety?

#### **Himanshu:**

- Regions that deployed successfully would lose a working release for no real reason
- A blanket rollback wastes time compared to a targeted one
- Targeted rollback keeps healthy regions serving the new release uninterrupted

#### **Interviewer:**

How would your pipeline know which specific regions failed versus succeeded?

#### **Himanshu:**

Per region health checks reporting status back to the pipeline immediately after each completes its own deployment step.

That per region status is what lets the pipeline decide precisely where to roll back rather than acting on the whole deployment blindly.

#### **Interviewer:**

What would you do if the cause of failure in one region turned out to be something environment specific rather than the deployment itself?

#### **Himanshu:**

Investigating that region's specific infrastructure or configuration rather than assuming the deployment artifact itself was broken.

Rolling back would still be the safe first step. But the actual root cause investigation happens separately once service is restored.

#### **Interviewer:**

Have you dealt with a real partial multi region deployment failure before?

#### **Himanshu:**

Yes one region failed its health checks after a deployment while every other region came up cleanly without issue.

Our pipeline automatically rolled back just that failing region while leaving the rest serving the new release without any real disruption.

Investigating afterward we found a region specific configuration mismatch rather than a problem with the actual deployment artifact itself.
