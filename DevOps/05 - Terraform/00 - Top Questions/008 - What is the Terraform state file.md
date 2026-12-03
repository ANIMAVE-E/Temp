# What is the Terraform state file

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-terraform-state-file

#### **Interviewer:**

What is the Terraform state file?

#### **Himanshu:**

A file recording exactly what infrastructure Terraform believes it is currently managing and what its actual attributes are.

It is the bridge between your configuration and the real world resources that configuration describes.

#### **Interviewer:**

Why does Terraform need this separate state file rather than just querying the real infrastructure directly every time?

#### **Himanshu:**

Because querying every single resource's full details from scratch on every run would be extremely slow at any real scale.

State also lets Terraform track metadata that is not queryable from the provider at all. Like which resources are related to each other in your configuration.

#### **Interviewer:**

What happens if the state file gets out of sync with the real infrastructure?

#### **Himanshu:**

- Terraform plan may show incorrect or misleading proposed changes
- It might try to recreate a resource that already exists or miss one that was deleted outside of Terraform
- This mismatch is generally referred to as drift and needs to be actively reconciled

#### **Interviewer:**

Why is the state file considered something sensitive that needs careful handling?

#### **Himanshu:**

Because it often contains full resource attributes including things like database passwords or other secrets in plain text.

Treating state with the same care as any other sensitive credential store is a real security practice. Not just a nice to have.

#### **Interviewer:**

Have you had a real incident caused by state getting out of sync with actual infrastructure?

#### **Himanshu:**

Yes someone manually deleted a resource directly through the cloud console without going through Terraform at all.

The next terraform plan showed a confusing diff trying to recreate something that state believed still existed. Only after checking manually did we realize it had been deleted outside of Terraform entirely.

After that incident we locked down console level delete permissions for anything managed by Terraform specifically to prevent that kind of drift from happening again.
