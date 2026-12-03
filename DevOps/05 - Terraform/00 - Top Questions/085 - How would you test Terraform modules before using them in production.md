# How would you test Terraform modules before using them in production

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-test-terraform-modules-before-using-them-in-production

#### **Interviewer:**

How would you test Terraform modules before trusting them in production?

#### **Himanshu:**

Applying the module against a disposable test environment and verifying the actual resulting infrastructure behaves as expected.

Combining that with automated checks like plan validation and tools like Terratest for deeper verification beyond just visual inspection.

#### **Interviewer:**

What are the actual different layers of testing you might realistically apply to a Terraform module?

#### **Himanshu:**

- Static checks like validate and fmt catching structural mistakes early
- Plan review confirming the expected resources would be created
- A real apply against a disposable environment confirming actual working infrastructure
- Automated integration tests verifying the deployed infrastructure behaves correctly

#### **Interviewer:**

Why would you need that final layer of automated integration testing beyond just reviewing plan output?

#### **Himanshu:**

Because plan only confirms what Terraform intends to create. It says nothing about whether the resulting real infrastructure works correctly once it exists.

Something like confirming a load balancer routes traffic correctly requires testing the real deployed resource. Not just reviewing the plan that created it.

#### **Interviewer:**

What would happen to a disposable test environment used for this kind of module testing once the test finishes?

#### **Himanshu:**

It should be destroyed automatically as part of the same test process rather than lingering around accumulating real cost.

A test that creates infrastructure but forgets to clean it up afterward is a common and costly mistake teams eventually learn to guard against.

#### **Interviewer:**

Have you built out this kind of layered testing approach for a real reusable module?

#### **Himanshu:**

Yes for a widely used networking module we combined validate and plan checks in CI with a apply against a disposable test environment on every pull request.

Automated tests then verified actual connectivity between resources created by that module before the test environment was automatically torn down.

That layered approach caught a real bug in a proposed change before it ever reached production. Something that plan review alone would have missed since the plan itself looked completely correct.
