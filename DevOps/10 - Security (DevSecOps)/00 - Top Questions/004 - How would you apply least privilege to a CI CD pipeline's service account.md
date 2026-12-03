# How would you apply least privilege to a CI CD pipeline's service account

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-apply-least-privilege-to-a-ci-cd-pipelines-service-account

#### **Interviewer:**

How would you apply least privilege to a CI CD pipeline's service account?

#### **Himanshu:**

Granting only the specific permissions each pipeline stage needs rather than one broad account for the entire pipeline.

A build stage needs different access than a deployment stage and each should be scoped to only what it does.

#### **Interviewer:**

Why would splitting permissions by pipeline stage matter more than using one account for simplicity?

#### **Himanshu:**

- A compromised build stage with deployment permissions could push a malicious change straight to production
- Splitting access limits what a single compromised stage can do
- That containment matters far more than the convenience of one shared account

#### **Interviewer:**

How would you figure out the exact minimum permissions a specific pipeline stage needs?

#### **Himanshu:**

Starting from a deny by default policy and adding permissions only once a stage fails without them.

That incremental approach avoids guessing broad permissions upfront that turn out to be unnecessary.

#### **Interviewer:**

Would you review these pipeline permissions periodically or set them once and leave them alone?

#### **Himanshu:**

Periodically reviewing them catches permissions granted for a task the pipeline no longer performs.

Pipelines evolve over time and their access should evolve alongside them rather than staying frozen.

#### **Interviewer:**

Have you scoped down an overly broad CI CD service account on a real pipeline?

#### **Himanshu:**

Yes a single shared account had accumulated permissions for every stage across an entire pipeline.

Splitting it into stage specific accounts with narrow scopes significantly reduced what any one compromise could reach.

That change alone would have prevented a real incident where a build stage vulnerability nearly escalated further.
