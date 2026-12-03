# What is a Service Account in GCP and how is it different from a user account

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-service-account-in-gcp-and-how-is-it-different-from-a-user-account

#### **Interviewer:**

What is a Service Account in GCP and how is it different from a user account?

#### **Himanshu:**

A Service Account is an identity representing an application or workload rather than a human being.

It differs from a user account by authenticating through keys or workload identity federation rather than a human login flow with multi factor authentication.

#### **Interviewer:**

Why does GCP need this distinct identity type rather than having applications simply use a shared human user account?

#### **Himanshu:**

- Applications need programmatic authentication that does not depend on human interactive login flows
- Service accounts can be scoped with exactly the permissions an application needs independent of any human's own access
- Using a shared human account for application access would create unclear accountability and unnecessary broad exposure

#### **Interviewer:**

What risk comes with a Service Account holding a long lived downloadable key compared to more modern authentication approaches?

#### **Himanshu:**

A downloaded key can leak or be forgotten about creating a standing credential risk that never expires on its own.

Modern approaches like workload identity federation avoid that risk entirely by removing the need for any downloadable key.

#### **Interviewer:**

Would you recommend Service Account keys for every workload needing to authenticate to GCP APIs?

#### **Himanshu:**

No workload identity federation should be preferred wherever possible since it avoids that standing key based credential risk entirely.

Service Account keys should be reserved for the specific cases where federation truly cannot be used instead.

#### **Interviewer:**

Have you migrated a workload from a downloaded Service Account key to a more secure authentication approach and closed a real risk?

#### **Himanshu:**

Yes an application had a Service Account key stored in configuration that nobody had rotated in a long time.

Migrating it to workload identity federation removed that standing credential entirely and eliminated the risk of it ever being forgotten or leaked.

That migration reflected exactly the kind of quiet but meaningful security improvement worth making across many GCP workloads.
