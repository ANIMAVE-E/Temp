# How would you rename a resource in Terraform without destroying and recreating it

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-rename-a-resource-in-terraform-without-destroying-and-recreating-it

#### **Interviewer:**

How would you rename a resource in Terraform without destroying and recreating it?

#### **Himanshu:**

Using terraform state mv to update state's record of that resource's address to the new name.

Combined with renaming the resource block in your configuration so both stay consistent with each other.

#### **Interviewer:**

What would happen if you skipped the state mv step and just renamed the resource block in configuration alone?

#### **Himanshu:**

- Terraform would see the old address as no longer present
- It would see the new address as a completely new resource with no history
- The resulting plan would show a destroy followed by a create rather than a clean rename

#### **Interviewer:**

Does newer Terraform offer any alternative to state mv for expressing this same kind of rename?

#### **Himanshu:**

Yes newer versions support a moved block directly in configuration that expresses the same intent declaratively.

It lets Terraform know a resource address changed without needing a separate manual state mv command run outside of your normal configuration workflow.

#### **Interviewer:**

What is the actual practical advantage of using a moved block over running state mv as a separate manual step?

#### **Himanshu:**

A moved block lives directly in your version controlled configuration. Anyone applying that configuration automatically gets the correct rename handling.

A manual state mv command has to be run separately by whoever is applying it and is easy to forget entirely if it is not baked into the configuration itself.

#### **Interviewer:**

Have you used either state mv or a moved block to safely rename a real resource in production?

#### **Himanshu:**

Yes we used a moved block when renaming several resources during a larger refactor of our module structure.

Every team member applying that updated configuration automatically got the correct rename behavior without needing to remember a separate manual state mv step themselves.

It was a much safer and more consistent experience than relying on everyone remembering to run the equivalent manual command correctly on their own.
