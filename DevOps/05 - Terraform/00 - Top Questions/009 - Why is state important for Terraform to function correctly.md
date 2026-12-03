# Why is state important for Terraform to function correctly

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-why-is-state-important-for-terraform-to-function-correctly

#### **Interviewer:**

Why is state so important for Terraform to function correctly?

#### **Himanshu:**

Because it is what lets Terraform know what it already manages without querying every resource fresh on every single run.

Without state Terraform would have no reliable way to compute an accurate diff between what exists and what your configuration wants.

#### **Interviewer:**

What would happen in practice if Terraform tried to operate with no state at all?

#### **Himanshu:**

- It would have no memory of what it previously created
- Every apply could risk creating duplicate resources instead of updating existing ones
- Any resource metadata not derivable from the provider API would simply be lost

#### **Interviewer:**

Does state also matter for anything beyond just tracking what resources exist?

#### **Himanshu:**

Yes it also stores resource dependency information and output values that other parts of your configuration or other configurations might reference.

That dependency graph information matters for Terraform to correctly order operations during both apply and destroy.

#### **Interviewer:**

Why does that dependency ordering matter so much for a real apply to succeed correctly?

#### **Himanshu:**

Because creating a resource before something it depends on exists would simply fail at the provider API level.

State combined with your configuration's implicit references is what lets Terraform compute a correct creation order automatically rather than requiring you to manually sequence every operation yourself.

#### **Interviewer:**

Have you seen firsthand what breaks when state becomes unavailable or corrupted?

#### **Himanshu:**

Yes when our remote state backend had a brief outage every terraform plan in that pipeline failed outright since it could not even read the current state to compare against.

Nothing about our actual infrastructure was broken during that outage. Terraform itself simply could not function without being able to read its own state.

It was a clear demonstration of just how central state really is to the entire tool working at all. Not just a nice to have detail in the background.
