# What is terraform import used for

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-terraform-import-used-for

#### **Interviewer:**

What is terraform import used for?

#### **Himanshu:**

Bringing an existing resource that was created outside of Terraform under Terraform's management.

It links a real existing resource to a resource block in your configuration and records it in state without recreating anything.

#### **Interviewer:**

What does the actual import process look like step by step?

#### **Himanshu:**

- Write a resource block in your configuration matching the resource type you want to import
- Run terraform import specifying that resource's address and its real world identifier
- Terraform then adds that resource to state without ever touching the real infrastructure itself

#### **Interviewer:**

Does importing a resource automatically generate the matching configuration for you as well?

#### **Himanshu:**

Not automatically in older Terraform versions. You typically had to write the resource block yourself and match it to the imported state manually.

Newer Terraform versions have improved this somewhat with generated configuration support but it still generally needs careful review rather than blind trust.

#### **Interviewer:**

What would go wrong if your written resource block did not match the real resource's actual configuration closely enough after importing?

#### **Himanshu:**

The next plan after import would show a diff trying to change the real resource to match your configuration.

This is exactly why running plan immediately after an import is such an important verification step. It reveals any mismatch between your written configuration and reality before you accidentally apply an unintended change.

#### **Interviewer:**

Have you used terraform import for a real migration of previously unmanaged infrastructure?

#### **Himanshu:**

Yes we imported a set of manually created S3 buckets that had existed for years before our team adopted Terraform at all.

Writing the resource blocks to match their actual existing configuration took some careful attention since a few had subtly inconsistent settings we had not initially expected.

Once every bucket was successfully imported and plan showed zero diff we finally had those long standing manually managed resources under proper version controlled management.
