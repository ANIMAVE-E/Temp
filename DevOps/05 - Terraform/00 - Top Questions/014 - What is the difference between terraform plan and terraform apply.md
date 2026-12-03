# What is the difference between terraform plan and terraform apply

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-terraform-plan-and-terraform-apply

#### **Interviewer:**

What is the actual difference between terraform plan and terraform apply?

#### **Himanshu:**

Terraform plan computes and shows what changes would happen without making them.

Terraform apply performs those changes against real infrastructure.

#### **Interviewer:**

Why does having that separate plan step matter for safely managing infrastructure?

#### **Himanshu:**

Because it lets you review exactly what is about to change before committing to it.

Catching an unexpected destroy or an unintended change during plan review is dramatically safer than discovering it only after apply has already run.

#### **Interviewer:**

What information does a plan output show you about each proposed change?

#### **Himanshu:**

- Whether a resource will be created updated or destroyed
- The specific attributes that will change on an update
- Whether an update requires an in place change or a full replacement

#### **Interviewer:**

Does terraform apply always require running plan first as a separate step?

#### **Himanshu:**

Not strictly. Apply computes its own plan internally if you do not provide one explicitly.

Best practice for anything production facing though is still generating and reviewing a plan first. Ideally as a saved plan file applied exactly as reviewed rather than trusting apply to recompute an identical plan itself.

#### **Interviewer:**

Have you caught a dangerous change during plan review before it ever reached apply?

#### **Himanshu:**

Yes a plan once showed an unexpected destroy and recreate on a production database resource that we had never intended to touch at all.

Tracing it back we found an unrelated configuration change had accidentally triggered a forced replacement on that resource due to an immutable attribute.

Catching that in plan review before ever running apply avoided what would have been a serious production incident involving real customer data.
