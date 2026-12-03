# How would you design Terraform code to avoid accidentally destroying production resources

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-design-terraform-code-to-avoid-accidentally-destroying-production-resources

#### **Interviewer:**

How would you design Terraform code to avoid accidentally destroying production resources?

#### **Himanshu:**

Layering multiple protections. Prevent_destroy on critical resources careful plan review and separate state per environment so production is never accidentally targeted.

No single protection is enough on its own. It needs to be defense in depth.

#### **Interviewer:**

What would the actual layered protections look like from least to most severe safeguard?

#### **Himanshu:**

- Separate directories or backends so production cannot be accidentally targeted from the wrong context
- Mandatory plan review before any apply against production is allowed to proceed
- Prevent_destroy on the specific resources that absolutely cannot tolerate accidental destruction
- Restricted apply credentials so only CI can execute against production at all

#### **Interviewer:**

Why would you need all four of these layers rather than just picking the strongest one?

#### **Himanshu:**

Because each layer catches a different category of mistake. No single layer covers every possible way an accidental destroy could happen.

Separate directories prevent context confusion. Plan review catches human oversight. Prevent_destroy catches automated tooling mistakes. Restricted credentials catch unauthorized attempts entirely.

#### **Interviewer:**

Would you recommend applying prevent_destroy broadly across every production resource or just selectively?

#### **Himanshu:**

Selectively for critical resources like databases. Applying it universally can get in the way of legitimate intentional replacements for less critical resources.

Being deliberate about exactly where that protection matters most keeps it meaningful rather than becoming an annoying obstacle everyone routinely has to work around.

#### **Interviewer:**

Have you seen these layered protections prevent a real accidental production destroy?

#### **Himanshu:**

Yes an unrelated configuration change once triggered an unexpected forced replacement on a production database due to an immutable attribute nobody had noticed changing.

Because prevent_destroy was set on that specific resource the apply failed with a clear error rather than silently destroying and recreating production data.

That single layer prevented what would have been a serious incident. It reinforced why we kept it on every irreplaceable production resource despite the occasional friction it added elsewhere.
