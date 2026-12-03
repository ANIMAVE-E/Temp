# What is the difference between an in place and a blue green deployment in CodeDeploy

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-an-in-place-and-a-blue-green-deployment-in-codedeploy

#### **Interviewer:**

What is the difference between an in place and a blue green deployment in CodeDeploy?

#### **Himanshu:**

An in place deployment updates existing instances directly while a blue green deployment provisions an entirely new environment.

Blue green shifts traffic to that new environment once validated while the old one stays available as an instant rollback option.

#### **Interviewer:**

Why would blue green's extra infrastructure cost be worth it compared to the simpler in place approach?

#### **Himanshu:**

- Blue green provides an instant rollback by simply shifting traffic back to the still running old environment
- In place deployment rollback requires redeploying the previous version which takes meaningfully longer
- That faster more reliable rollback path matters most for services where deployment risk needs tight containment

#### **Interviewer:**

What would happen during an in place deployment if a problem was discovered partway through the rollout?

#### **Himanshu:**

CodeDeploy can halt and attempt to roll back but that rollback still requires redeploying the previous version onto the same instances.

That process takes real time compared to blue green's near instant traffic shift back to an already running old environment.

#### **Interviewer:**

Would you recommend blue green deployment for every service or is in place sometimes the more practical choice?

#### **Himanshu:**

In place remains reasonable for lower risk services where the extra infrastructure cost of blue green is not clearly justified.

Reserve blue green specifically for services where deployment risk and rollback speed truly matter enough to justify the cost.

#### **Interviewer:**

Have you chosen between in place and blue green deployment for a real service based on its specific risk profile?

#### **Himanshu:**

Yes a critical payments service adopted blue green given how important instant rollback capability was for that specific workload.

A lower stakes internal tool on the same team stayed with simpler in place deployment given its more forgiving risk tolerance.

That split reflected matching deployment strategy to actual risk rather than applying one approach uniformly across every service.
