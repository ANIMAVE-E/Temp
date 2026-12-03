# What is an Organization Policy in GCP and how does it differ from IAM

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-an-organization-policy-in-gcp-and-how-does-it-differ-from-iam

#### **Interviewer:**

What is an Organization Policy in GCP and how does it differ from IAM?

#### **Himanshu:**

An Organization Policy enforces constraints on what configuration states resources are allowed to have regardless of who is making the change.

IAM controls what actions an identity is permitted to perform which is a distinctly different concern from resource configuration compliance.

#### **Interviewer:**

Why does this distinction between permission and configuration state matter for how a team designs their governance approach?

#### **Himanshu:**

- IAM alone cannot enforce that a resource meets a specific configuration standard once created
- A user with full permission to create a resource could still create one violating organizational policy without Organization Policy
- Combining both layers ensures both who can act and what results are acceptable are properly governed

#### **Interviewer:**

Could you give an example scenario where IAM alone would be insufficient without also having Organization Policy in place?

#### **Himanshu:**

A user with permission to create storage buckets could still create one with public access unless Organization Policy specifically restricts that.

IAM grants the ability to act while Organization Policy constrains the acceptable outcomes of that action.

#### **Interviewer:**

Would you say Organization Policy replaces the need for careful IAM design or do both need equal attention?

#### **Himanshu:**

Both need equal attention since they address distinctly different governance concerns rather than one substituting for the other.

Neglecting either layer leaves a real gap in the overall governance posture regardless of how well the other layer is designed.

#### **Interviewer:**

Have you used an Organization Policy to catch a configuration violation that IAM permissions alone would have allowed through?

#### **Himanshu:**

Yes a user with legitimate permission to create resources had created a storage bucket without required uniform access control enabled.

An Organization Policy constraint caught and blocked that configuration before it could be deployed despite the user having full permission to create it.

That incident made clear why relying on IAM alone leaves a real governance gap Organization Policy is specifically designed to close.
