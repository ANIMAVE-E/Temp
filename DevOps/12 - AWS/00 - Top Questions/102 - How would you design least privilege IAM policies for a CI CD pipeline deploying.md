# How would you design least privilege IAM policies for a CI CD pipeline deploying to AWS

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-how-would-you-design-least-privilege-iam-policies-for-a-ci-cd-pipeline-deploying-to-aws

#### **Interviewer:**

How would you design least privilege IAM policies for a CI CD pipeline deploying to AWS?

#### **Himanshu:**

Scope the pipeline's role to only the specific services and actions its deployments require rather than broad wildcard access.

Use short lived credentials through role assumption rather than embedding long term access keys directly in the pipeline configuration.

#### **Interviewer:**

Why is a CI CD pipeline's IAM role a particularly important place to enforce least privilege carefully?

#### **Himanshu:**

- A pipeline typically has broad automated access across many resources making it a high value target if compromised
- A compromised pipeline with overly broad permissions could cause damage far beyond its intended deployment scope
- Tight scoping limits the blast radius specifically for this especially privileged and automated identity

#### **Interviewer:**

How would you determine the exact minimum permissions a pipeline truly needs for its deployments?

#### **Himanshu:**

Start narrow and use CloudTrail to identify exactly which actions the pipeline calls during real deployment runs.

That evidence based approach avoids guessing at permissions and grants exactly what deployments demonstrably require.

#### **Interviewer:**

Would you use the same IAM role for every environment a pipeline deploys to or separate roles per environment?

#### **Himanshu:**

Separate roles per environment since production deployment permissions should be more tightly controlled than staging or development.

That separation also limits blast radius so a compromised staging pipeline cannot reach production resources at all.

#### **Interviewer:**

Have you tightened an overly broad CI CD pipeline IAM role down to least privilege and closed a real security gap?

#### **Himanshu:**

Yes a pipeline had administrator level access when it only ever deployed to three specific services in practice.

Narrowing that role down to the exact required permissions closed a significant blast radius risk with zero impact on deployments.

That tightening reflected the same least privilege discipline that matters for any identity but especially one this broadly automated.
