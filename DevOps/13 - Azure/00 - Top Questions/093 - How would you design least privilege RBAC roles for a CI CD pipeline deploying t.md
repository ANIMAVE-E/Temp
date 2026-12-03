# How would you design least privilege RBAC roles for a CI CD pipeline deploying to Azure

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-how-would-you-design-least-privilege-rbac-roles-for-a-ci-cd-pipeline-deploying-to-azure

#### **Interviewer:**

How would you design least privilege RBAC roles for a CI CD pipeline deploying to Azure?

#### **Himanshu:**

Scope the pipeline's role to only the specific resource groups and actions its deployments require rather than broad wildcard access.

Use a Service Principal or Managed Identity rather than embedding long term credentials directly in the pipeline configuration.

#### **Interviewer:**

Why is a CI CD pipeline's identity a particularly important place to enforce least privilege carefully?

#### **Himanshu:**

- A pipeline typically has broad automated access across many resources making it a high value target if compromised
- A compromised pipeline with overly broad permissions could cause damage far beyond its intended deployment scope
- Tight scoping limits the blast radius specifically for this especially privileged and automated identity

#### **Interviewer:**

How would you determine the exact minimum permissions a pipeline truly needs for its deployments?

#### **Himanshu:**

Start narrow and use activity logs to identify exactly which actions the pipeline calls during real deployment runs.

That evidence based approach avoids guessing at permissions and grants exactly what deployments demonstrably require.

#### **Interviewer:**

Would you use the same identity for every environment a pipeline deploys to or separate identities per environment?

#### **Himanshu:**

Separate identities per environment since production deployment permissions should be more tightly controlled than staging or development.

That separation also limits blast radius so a compromised staging pipeline cannot reach production resources at all.

#### **Interviewer:**

Have you tightened an overly broad CI CD pipeline RBAC role down to least privilege and closed a real security gap?

#### **Himanshu:**

Yes a pipeline had subscription owner access when it only ever deployed to three specific resource groups in practice.

Narrowing that role down to the exact required permissions closed a significant blast radius risk with zero impact on deployments.

That tightening reflected the same least privilege discipline that matters for any identity but especially one this broadly automated.
