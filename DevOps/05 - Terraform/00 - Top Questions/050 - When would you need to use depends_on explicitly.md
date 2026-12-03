# When would you need to use depends_on explicitly

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-when-would-you-need-to-use-depends-on-explicitly

#### **Interviewer:**

When would you need to use depends_on explicitly rather than relying on implicit dependencies?

#### **Himanshu:**

Whenever a ordering requirement exists that Terraform cannot infer from any attribute reference between the two resources.

Common examples include permission propagation delays or side effects that only manifest outside what Terraform's attribute graph can see.

#### **Interviewer:**

Can you give some concrete real world examples of when this situation comes up?

#### **Himanshu:**

- An IAM policy that must be attached before a resource attempts an action requiring it
- A resource that depends on another purely through naming convention rather than a direct attribute reference
- A provisioner that depends on a separate resource being fully ready before it runs

#### **Interviewer:**

Is there a real risk of overusing depends_on even when it is not strictly necessary?

#### **Himanshu:**

Yes adding it unnecessarily can create artificial ordering constraints that slow down apply by preventing independent resources from being processed in parallel.

It should be reserved for cases where it is needed. Not sprinkled in defensively just in case something might depend on something else.

#### **Interviewer:**

How would you verify whether a depends_on you are considering adding is necessary rather than just defensive?

#### **Himanshu:**

Testing whether removing it and running plan still produces a correct and safe result without the manual dependency in place.

If the order does not matter for correctness there is no real reason to constrain it artificially just for peace of mind.

#### **Interviewer:**

Have you removed an unnecessary depends_on that was slowing down apply without adding any real safety benefit?

#### **Himanshu:**

Yes a configuration had several depends_on declarations between resources that had no ordering requirement at all. Just leftover caution from an earlier engineer.

Removing them let Terraform parallelize those resource operations properly which measurably shortened our apply times for that specific configuration.

It was a good reminder that depends_on is a real tool for cases. Not something to add defensively without understanding the actual dependency it is meant to express.
