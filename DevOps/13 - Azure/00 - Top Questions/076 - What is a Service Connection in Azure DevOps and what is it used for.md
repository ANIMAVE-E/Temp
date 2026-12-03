# What is a Service Connection in Azure DevOps and what is it used for

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-service-connection-in-azure-devops-and-what-is-it-used-for

#### **Interviewer:**

What is a Service Connection in Azure DevOps and what is it used for?

#### **Himanshu:**

A Service Connection stores the authentication configuration a pipeline needs to interact with an external service like Azure or a container registry.

It is used to let pipelines authenticate securely without embedding raw credentials directly in the pipeline definition itself.

#### **Interviewer:**

Why does keeping authentication configuration separate from the pipeline definition matter for overall pipeline security?

#### **Himanshu:**

- Embedding raw credentials directly in a pipeline file risks exposing them to anyone with read access to that file
- A Service Connection centralizes credential management with its own dedicated access control separate from the pipeline itself
- That separation follows the same principle of keeping secrets out of source controlled configuration entirely

#### **Interviewer:**

What kind of authentication would a Service Connection typically manage for deploying to Azure specifically?

#### **Himanshu:**

A Service Principal or Managed Identity that the pipeline assumes to authenticate against Azure without any embedded static credentials.

That approach mirrors the same least privilege and credential hygiene principles that apply to any other automated identity.

#### **Interviewer:**

Would you grant a Service Connection broad permissions across an entire Azure subscription or scope it more narrowly?

#### **Himanshu:**

Scope it narrowly to exactly the resources the pipeline needs to deploy rather than broad subscription wide access.

That narrow scoping follows the same least privilege principle that applies to any other identity used by an automated system.

#### **Interviewer:**

Have you tightened an overly broad Service Connection's permissions and closed a real security gap in a pipeline?

#### **Himanshu:**

Yes a pipeline's Service Connection had subscription owner access when it only ever deployed to a handful of specific resource groups.

Narrowing that connection's permissions down to exactly those resource groups closed a significant unnecessary blast radius risk.

That tightening reflected the same least privilege discipline that matters for any identity regardless of whether it is human or automated.
