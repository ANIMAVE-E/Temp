# How would you handle a Terraform apply that partially failed halfway through

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-handle-a-terraform-apply-that-partially-failed-halfway-through

#### **Interviewer:**

How would you handle a Terraform apply that partially failed halfway through?

#### **Himanshu:**

First checking exactly which resources were created successfully before the failure by comparing state against your configuration.

State already reflects whatever was successfully created. Rerunning apply after fixing the underlying cause is usually the correct next step.

#### **Interviewer:**

Does Terraform leave state accurately reflecting a partial failure or does it need manual correction first?

#### **Himanshu:**

- Terraform updates state incrementally as each resource operation completes
- Resources successfully created before the failure are recorded in state
- Resources that never got created are simply absent from state as expected

#### **Interviewer:**

Why does that incremental state update behavior matter for safely recovering from a partial failure?

#### **Himanshu:**

Because it means you generally do not need to manually reconstruct what succeeded. State already accurately reflects it.

Simply fixing whatever caused the original failure and rerunning apply typically resumes correctly from where it left off rather than needing to start completely over.

#### **Interviewer:**

What would cause a real apply to fail partway through in practice?

#### **Himanshu:**

Common causes include hitting a cloud provider rate limit a transient network issue or a misconfiguration on one specific resource among many being created.

Understanding the actual root cause before simply rerunning apply matters. Rerunning blindly against an unresolved underlying issue would likely just fail again in the same place.

#### **Interviewer:**

Have you recovered from a real partial apply failure and what was the root cause?

#### **Himanshu:**

Yes an apply creating a batch of resources failed partway through due to hitting a cloud provider API rate limit.

Checking state confirmed exactly which resources had already been created successfully. After waiting for the rate limit to reset we reran apply and it completed the remaining resources cleanly without any need for manual intervention.

That experience reinforced how much easier Terraform's incremental state tracking makes recovering from this kind of interruption compared to a tool without that same safety net.
