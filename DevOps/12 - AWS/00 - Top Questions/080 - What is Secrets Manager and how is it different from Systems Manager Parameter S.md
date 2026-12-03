# What is Secrets Manager and how is it different from Systems Manager Parameter Store

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-secrets-manager-and-how-is-it-different-from-systems-manager-parameter-store

#### **Interviewer:**

What is Secrets Manager and how is it different from Systems Manager Parameter Store?

#### **Himanshu:**

Secrets Manager is purpose built for storing sensitive credentials with automatic rotation support built directly into the service.

Parameter Store is a more general configuration storage service that can also hold secrets but without native automatic rotation.

#### **Interviewer:**

Why would automatic rotation specifically matter enough to justify Secrets Manager's higher cost over Parameter Store?

#### **Himanshu:**

- Manually rotating credentials is easy to forget leaving stale credentials as a standing security risk
- Automatic rotation removes that human dependency entirely for supported credential types
- That removed operational burden is often worth the added cost for truly sensitive credentials

#### **Interviewer:**

What kind of data would be a better fit for Parameter Store rather than Secrets Manager given the cost difference?

#### **Himanshu:**

General application configuration values that are not sensitive credentials fit Parameter Store's simpler cheaper model well.

Reserving Secrets Manager specifically for truly sensitive credentials avoids paying its premium for non sensitive configuration.

#### **Interviewer:**

Would you ever use both services together within the same application rather than choosing one exclusively?

#### **Himanshu:**

Yes many applications use Parameter Store for general configuration while reserving Secrets Manager specifically for sensitive credentials.

That split matches each service's strength to the specific kind of data it is best suited to handle.

#### **Interviewer:**

Have you migrated credentials from Parameter Store to Secrets Manager specifically to gain automatic rotation?

#### **Himanshu:**

Yes a database password stored in Parameter Store had gone unrotated for years since nobody owned that manual process.

Migrating it to Secrets Manager with automatic rotation enabled closed that standing risk without any further manual effort needed.

That migration is a good example of choosing the right tool once its specific capability truly mattered for the use case.
