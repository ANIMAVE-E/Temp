# How would you handle a resource that Terraform wants to replace but cannot due to a dependency

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-handle-a-resource-that-terraform-wants-to-replace-but-cannot-due-to-a-dependency

#### **Interviewer:**

How would you handle a resource that Terraform wants to replace but cannot because of a dependency?

#### **Himanshu:**

Understanding exactly what dependency is blocking the replacement first before attempting to force anything through.

Often the fix involves temporarily adjusting the dependency or using create_before_destroy so the new resource can exist before the old one is removed.

#### **Interviewer:**

What are the actual common reasons a replacement might get blocked by a dependency?

#### **Himanshu:**

- Another resource still referencing the one being replaced by its exact identifier
- A uniqueness constraint like a name conflicting with the still existing old resource
- An external system outside Terraform's own awareness still depending on the old resource

#### **Interviewer:**

Why would create_before_destroy resolve a dependency conflict rather than just being about downtime?

#### **Himanshu:**

Because creating the new resource first means dependent resources can be updated to reference it before the old one is ever removed.

Only after everything has cleanly moved over to referencing the new resource does the old one get safely destroyed. Avoiding the dependency conflict entirely.

#### **Interviewer:**

What would you do if create_before_destroy alone was not enough to resolve a tricky dependency situation?

#### **Himanshu:**

Sometimes a more manual multi step approach is necessary. Temporarily decoupling the dependency manually then reconnecting it after the replacement completes.

This kind of situation is exactly where understanding your resource graph deeply and planning the change carefully in advance matters more than trying to force a single automatic apply through.

#### **Interviewer:**

Have you navigated a real dependency conflict blocking a resource replacement?

#### **Himanshu:**

Yes a security group needed replacement but was still referenced by name from an external system Terraform had no visibility into at all.

We had to manually coordinate updating that external reference alongside the Terraform managed replacement. Something create_before_destroy alone could not fully solve since the conflict existed outside Terraform's own awareness.

That experience reinforced how important understanding your full dependency picture. Not just what Terraform itself can see. Is before attempting a resource replacement with real external dependencies involved.
