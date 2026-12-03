# What is a data source used for

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-data-source-used-for

#### **Interviewer:**

What is a data source used for in Terraform?

#### **Himanshu:**

Reading information about existing infrastructure or external systems that Terraform did not create itself.

It lets your configuration reference real current values rather than hardcoding them or requiring Terraform to manage that resource directly.

#### **Interviewer:**

What are some common categories of things a data source might query?

#### **Himanshu:**

- Existing cloud resources created outside this specific Terraform configuration
- Provider specific information like the current account ID or available availability zones
- External data through something like an HTTP data source or a template file

#### **Interviewer:**

Does a data source's query happen every single time you run plan or apply?

#### **Himanshu:**

Yes by default it refreshes on every run to reflect the current real state of whatever it is querying.

This is exactly why a data source is a good fit for something that can change externally. You always get the current value rather than a stale one baked in at write time.

#### **Interviewer:**

What would go wrong if you used a hardcoded value instead of a data source for something that changes externally?

#### **Himanshu:**

Your configuration would silently reference outdated information the moment the real value changed outside of Terraform's awareness.

A data source avoids that entire problem since it always queries fresh information at every run rather than trusting a value someone wrote down once and forgot to update.

#### **Interviewer:**

Have you used a data source to bridge Terraform with infrastructure managed by a completely separate team or tool?

#### **Himanshu:**

Yes we used a data source to look up a shared VPC that a separate platform team managed in their own Terraform configuration.

Rather than duplicating that VPC's details manually we referenced it through a data source which meant any change the platform team made to the VPC automatically reflected in our configuration on the next run.

That approach kept the two teams properly decoupled while still letting our infrastructure stay accurately in sync with theirs.
