# What is a deployment pipeline

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-deployment-pipeline

#### **Interviewer:**

What is a deployment pipeline?

#### **Himanshu:**

An automated sequence of steps that takes a built artifact and delivers it to a target environment.

It typically picks up right where a build pipeline leaves off. Taking that packaged artifact and getting it running somewhere.

#### **Interviewer:**

What are the actual typical stages within a well structured deployment pipeline?

#### **Himanshu:**

- Pulling the specific artifact that needs to be deployed
- Applying it to the target environment through whatever mechanism that environment uses
- Running post deployment verification confirming the deployment succeeded
- Notifying the team of the outcome either way

#### **Interviewer:**

Why would a team keep the build pipeline and deployment pipeline as separate stages rather than combining them into one single step?

#### **Himanshu:**

Because a build only needs to happen once per artifact while that same artifact might be deployed to several different environments over time.

Keeping them separate lets you build once and deploy the exact same tested artifact repeatedly. Rather than rebuilding it fresh for every single environment.

#### **Interviewer:**

What would go wrong if a team rebuilt the artifact separately for each environment rather than reusing the exact same one?

#### **Himanshu:**

You would lose the guarantee that what you tested in staging is exactly what reaches production. A rebuild could introduce subtle differences between environments.

This is exactly the artifact promotion pattern discussed elsewhere. Reusing one single tested artifact avoids this entire class of risk.

#### **Interviewer:**

Have you built a real deployment pipeline that reused one single build artifact across multiple environments?

#### **Himanshu:**

Yes our pipeline built one artifact and promoted that exact same artifact through dev staging and production without ever rebuilding it along the way.

That approach gave us confidence that what we tested in staging was truly identical to what eventually reached production. Not just theoretically similar.

It also meant our deployment pipeline for each environment stayed simple. Just applying an already tested artifact rather than needing to rebuild and retest it fresh every single time.
