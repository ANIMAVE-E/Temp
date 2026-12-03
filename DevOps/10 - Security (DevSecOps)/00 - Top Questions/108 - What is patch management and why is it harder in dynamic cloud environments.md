# What is patch management and why is it harder in dynamic cloud environments

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-patch-management-and-why-is-it-harder-in-dynamic-cloud-environments

#### **Interviewer:**

What is patch management and why is it harder in dynamic cloud environments?

#### **Himanshu:**

Patch management keeps systems updated against known vulnerabilities through a defined regular process.

It gets harder in dynamic cloud environments since resources are created and destroyed constantly rather than staying static.

#### **Interviewer:**

Why does that constant churn specifically complicate traditional patch management approaches?

#### **Himanshu:**

- Traditional patching often assumes a stable long lived server to patch in place
- A resource that no longer exists tomorrow makes patching it today feel almost pointless
- Tracking patch status across a constantly changing fleet becomes truly difficult to maintain accurately

#### **Interviewer:**

How would patch management work differently in an immutable infrastructure model?

#### **Himanshu:**

Patching the base image definition rather than individual running instances then replacing instances with the patched version.

That shift moves patch management from an ongoing per server task to a build time step applied consistently everywhere.

#### **Interviewer:**

Would you still need traditional patch management for anything in a mostly immutable cloud environment?

#### **Himanshu:**

Yes any remaining long lived stateful systems that cannot easily be replaced still need traditional patching discipline.

A fully immutable approach rarely covers every single system so some traditional patch management usually persists.

#### **Interviewer:**

Have you shifted patch management toward an image based approach for a real cloud environment?

#### **Himanshu:**

Yes moving from patching individual running instances to patching a shared base image simplified our entire process.

New instances launched from that patched image automatically inherited the fix without any per instance manual work needed.

That shift made patch compliance far easier to verify across a constantly changing fleet of resources.
