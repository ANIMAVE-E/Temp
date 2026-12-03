# What is Azure's resource hierarchy from management group down to resource

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azures-resource-hierarchy-from-management-group-down-to-resource

#### **Interviewer:**

What is Azure's resource hierarchy from management group down to resource?

#### **Himanshu:**

Management groups sit at the top organizing multiple subscriptions which each contain resource groups holding the actual resources.

Each level lets you apply policy and access control at the right scope rather than managing every resource individually.

#### **Interviewer:**

Why does having this multi level hierarchy matter compared to managing every resource with flat individual controls?

#### **Himanshu:**

- A policy applied at the management group level automatically cascades down to every subscription and resource beneath it
- That inheritance means broad organizational rules do not need to be manually replicated across every individual resource
- The hierarchy also mirrors how large organizations naturally structure their teams and business units

#### **Interviewer:**

How would you decide what belongs in a resource group versus what should live at the subscription level?

#### **Himanshu:**

Resource groups typically hold resources sharing a common lifecycle like all the pieces of one application being deployed together.

Subscriptions tend to align with billing boundaries or larger organizational divisions rather than a single application's specific resources.

#### **Interviewer:**

Would you say every organization needs the full depth of this hierarchy or is it sometimes overkill?

#### **Himanshu:**

A very small organization might reasonably use fewer levels while a large enterprise benefits from the full hierarchy's structure.

Applying the full depth prematurely for a small team adds unnecessary complexity without a clear corresponding benefit.

#### **Interviewer:**

Have you designed a resource hierarchy for a growing organization and seen it scale well as more teams joined?

#### **Himanshu:**

Yes an organization growing from a handful to dozens of teams adopted a hierarchy separating by management group and subscription early.

That structure scaled cleanly as new teams joined since onboarding simply meant provisioning a new subscription following the same established pattern.

It avoided the painful restructuring some other organizations face after growing past an initial flat resource organization.
