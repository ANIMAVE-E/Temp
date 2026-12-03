# What is Azure Policy and how does it differ from RBAC

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-policy-and-how-does-it-differ-from-rbac

#### **Interviewer:**

What is Azure Policy and how does it differ from RBAC?

#### **Himanshu:**

Azure Policy enforces rules about what configuration states resources are allowed to have regardless of who is making the change.

RBAC controls what actions an identity is permitted to perform which is a distinctly different concern from configuration compliance.

#### **Interviewer:**

Why does this distinction between permission and configuration state matter for how a team designs their governance approach?

#### **Himanshu:**

- RBAC alone cannot enforce that a resource meets a specific configuration standard once created
- A user with full permission to create a resource could still create one violating organizational policy without Azure Policy
- Combining both layers ensures both who can act and what results are acceptable are properly governed

#### **Interviewer:**

Could you give an example scenario where RBAC alone would be insufficient without also having Azure Policy in place?

#### **Himanshu:**

A user with permission to create storage accounts could still create one without encryption unless Policy specifically enforces that requirement.

RBAC grants the ability to act while Policy constrains the acceptable outcomes of that action.

#### **Interviewer:**

Would you say Azure Policy replaces the need for careful RBAC design or do both need equal attention?

#### **Himanshu:**

Both need equal attention since they address distinctly different governance concerns rather than one substituting for the other.

Neglecting either layer leaves a real gap in the overall governance posture regardless of how well the other layer is designed.

#### **Interviewer:**

Have you used Azure Policy to catch a configuration violation that RBAC permissions alone would have allowed through?

#### **Himanshu:**

Yes a user with legitimate permission to create resources had created a storage account without required encryption enabled.

An Azure Policy rule caught and blocked that configuration before it could be deployed despite the user having full permission to create it.

That incident made clear why relying on RBAC alone leaves a real governance gap Azure Policy is specifically designed to close.
