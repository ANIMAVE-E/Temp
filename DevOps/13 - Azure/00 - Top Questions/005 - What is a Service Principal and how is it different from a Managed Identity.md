# What is a Service Principal and how is it different from a Managed Identity

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-service-principal-and-how-is-it-different-from-a-managed-identity

#### **Interviewer:**

What is a Service Principal and how is it different from a Managed Identity?

#### **Himanshu:**

A Service Principal is an identity for an application or service authenticated using credentials you must create and manage yourself.

A Managed Identity is automatically created and managed by Azure removing the need to handle any credentials directly at all.

#### **Interviewer:**

Why would Managed Identity's automatic credential handling be preferable to a Service Principal's manually managed credentials?

#### **Himanshu:**

- Manually managed credentials can leak expire unexpectedly or require manual rotation that is easy to forget
- Managed Identity removes that entire credential management burden by having Azure handle it automatically
- That automatic handling significantly reduces a common source of security risk and operational overhead

#### **Interviewer:**

What scenario would still require using a Service Principal rather than the simpler Managed Identity option?

#### **Himanshu:**

Cross tenant scenarios or automation running outside Azure entirely often still require a Service Principal with its own managed credentials.

Managed Identity is specifically tied to Azure resources and cannot be used by something running completely outside that environment.

#### **Interviewer:**

Would you default to Managed Identity for any new Azure resource needing to authenticate to other Azure services?

#### **Himanshu:**

Yes Managed Identity should be the default choice whenever the resource and its authentication target both live within Azure.

Service Principals should be reserved specifically for scenarios where Managed Identity truly cannot be used instead.

#### **Interviewer:**

Have you migrated a resource from a Service Principal to a Managed Identity and eliminated a standing credential management risk?

#### **Himanshu:**

Yes an application had a Service Principal with credentials stored in configuration that nobody had rotated in a long time.

Migrating it to a Managed Identity removed that standing credential entirely and eliminated the risk of it ever being forgotten or leaked.

That migration reflected the same kind of quiet but meaningful security improvement worth making across many Azure resources.
