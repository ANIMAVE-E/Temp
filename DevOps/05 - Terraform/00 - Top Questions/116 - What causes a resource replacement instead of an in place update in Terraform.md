# What causes a resource replacement instead of an in place update in Terraform

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-causes-a-resource-replacement-instead-of-an-in-place-update-in-terraform

#### **Interviewer:**

What causes a resource replacement instead of a simple in place update in Terraform?

#### **Himanshu:**

Changing an attribute that the underlying provider's own API marks as immutable for that resource type.

Terraform is following the provider's own schema constraints. Not making an arbitrary choice on its own about when replacement is needed.

#### **Interviewer:**

How would you know ahead of time whether a specific attribute change would trigger a replacement rather than an in place update?

#### **Himanshu:**

- Reading the provider's own documentation for that resource type
- Running plan and reviewing whether it shows an in place update or a destroy and create
- Looking for a forces new resource annotation in the provider schema documentation

#### **Interviewer:**

Why does a provider mark certain attributes as immutable rather than always supporting a clean in place update?

#### **Himanshu:**

Because the underlying platform's own API does not support changing that specific attribute after creation. It is a constraint from the real platform. Not something Terraform's provider invented arbitrarily.

Something like an EC2 instance's availability zone cannot be changed on an existing instance. It fundamentally requires creating a new one.

#### **Interviewer:**

What would you do if a plan unexpectedly showed a replacement for a change you assumed would be a simple in place update?

#### **Himanshu:**

Pausing before applying and reviewing that specific attribute against the provider's documentation to confirm the replacement is expected.

If it was unexpected reconsidering the change itself or planning around the downtime that replacement would cause is the right next step rather than blindly applying.

#### **Interviewer:**

Have you been surprised by an unexpected replacement and how did you handle it?

#### **Himanshu:**

Yes changing a database instance's storage type unexpectedly showed a full replacement rather than the in place update we had assumed would happen.

Checking the provider documentation confirmed that specific attribute required replacement on that particular database engine. Something we had not realized before reviewing the plan carefully.

We ended up planning a proper maintenance window for that change rather than applying it during business hours once we understood the real downtime implication a plain in place update would never have caused.
