# What is a Terraform plan file and why would you save it before applying

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-terraform-plan-file-and-why-would-you-save-it-before-applying

#### **Interviewer:**

What is a Terraform plan file and why would you save it before applying?

#### **Himanshu:**

A saved binary representation of a computed plan that can later be applied exactly as reviewed.

Saving it guarantees the plan you reviewed is precisely what gets applied. Not a freshly recomputed plan that might differ due to changes happening in between.

#### **Interviewer:**

Why would a freshly recomputed plan at apply time differ from the one you originally reviewed?

#### **Himanshu:**

- Real infrastructure could have changed in the time between plan and apply
- Someone else could have applied a different change against the same state in the meantime
- Without a saved plan file apply always recomputes fresh against whatever the current state happens to be at that moment

#### **Interviewer:**

Why does that gap between reviewed and applied plan matter for a safe workflow?

#### **Himanshu:**

Because the whole point of reviewing a plan is confirming exactly what will happen before it happens.

If apply recomputes a different plan than what was reviewed you have effectively lost that safety guarantee. The review becomes meaningless if it does not match what gets applied.

#### **Interviewer:**

What does a safe CI pipeline workflow look like using this saved plan file approach?

#### **Himanshu:**

Generate and save a plan file during the review stage. Have a human or an automated policy check approve it. Then apply that exact saved plan file rather than recomputing a new one.

This is the standard pattern for any production grade CI pipeline handling Terraform changes safely.

#### **Interviewer:**

Have you set up this exact saved plan file workflow for a real CI pipeline?

#### **Himanshu:**

Yes our pipeline generates a plan file on every pull request and posts its summary as a comment for reviewers to read before approving.

Once approved and merged the exact same saved plan file gets applied rather than the pipeline recomputing a fresh plan at that later point.

That guarantee that what gets applied is precisely what was reviewed and approved is core to how we trust our automated deployment pipeline.
