# What happens to already created resources if terraform apply fails midway

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-happens-to-already-created-resources-if-terraform-apply-fails-midway

#### **Interviewer:**

What happens to already created resources if terraform apply fails partway through?

#### **Himanshu:**

Those resources remain created in real infrastructure and are correctly recorded in state.

Terraform does not automatically roll them back or destroy them just because a later resource in the same apply failed.

#### **Interviewer:**

Why does Terraform choose not to automatically roll back everything when a failure happens partway through?

#### **Himanshu:**

- Rolling back could itself fail or cause additional unexpected side effects
- Automatically destroying successfully created resources could cause real data loss
- Leaving successful resources in place and letting the operator decide the next step is the safer default

#### **Interviewer:**

What would be the risk of Terraform automatically rolling back successfully created resources on a partial failure?

#### **Himanshu:**

If one of those resources already held real data or was already in use by something else destroying it could cause harm beyond just undoing the current apply.

Leaving it in place and letting a human decide the appropriate next step avoids that risk of compounding one failure into a second more destructive one.

#### **Interviewer:**

How would you decide whether to fix and retry versus manually cleaning up a partial failure?

#### **Himanshu:**

If the root cause is fixable and rerunning apply would safely complete the remaining resources retrying is usually the right approach.

If the partial state is problematic on its own manual investigation and possibly manual cleanup before retrying becomes necessary instead.

#### **Interviewer:**

Have you had to make this judgment call on a real partial apply failure?

#### **Himanshu:**

Yes an apply failed partway through creating several interdependent resources due to a transient network issue reaching the provider's API.

The resources already created were fine on their own so we simply fixed the transient connectivity issue and reran apply. It picked up cleanly from where it had left off.

Understanding that Terraform would not have automatically destroyed anything already successfully created gave us confidence to retry rather than panicking and trying to manually reconstruct everything from scratch.
