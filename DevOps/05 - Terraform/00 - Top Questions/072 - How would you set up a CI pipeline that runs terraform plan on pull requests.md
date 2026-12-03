# How would you set up a CI pipeline that runs terraform plan on pull requests

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-set-up-a-ci-pipeline-that-runs-terraform-plan-on-pull-requests

#### **Interviewer:**

How would you set up a CI pipeline that runs terraform plan automatically on pull requests?

#### **Himanshu:**

A CI job triggers on every pull request. It runs init and plan against the target environment and posts the plan's summary as a visible comment for reviewers.

This gives every reviewer real visibility into exactly what infrastructure changes a pull request would cause before it is ever merged.

#### **Interviewer:**

What are the actual key pieces this kind of pipeline needs to work reliably?

#### **Himanshu:**

- Proper credentials scoped for read only plan operations
- A consistent Terraform version matching what your team uses locally
- A way to post the plan output back to the pull request for reviewers to see

#### **Interviewer:**

Why does it matter that the plan operation only uses read only credentials rather than full apply level access?

#### **Himanshu:**

Because generating a plan should never accidentally be able to change anything even if something in the pipeline configuration went wrong.

Scoping plan credentials to read only access is a real defense in depth measure against a misconfigured pipeline accidentally applying instead of just planning.

#### **Interviewer:**

Would this same pipeline also run apply automatically or would that be a separate deliberate step?

#### **Himanshu:**

Apply is typically a separate deliberate step triggered only after the plan has been reviewed and the pull request merged.

Keeping plan and apply as clearly separate pipeline stages with different trigger conditions and different credential scopes is what keeps the whole workflow safe.

#### **Interviewer:**

Have you built this exact plan on pull request pipeline and what benefit did it deliver for your team?

#### **Himanshu:**

Yes we built exactly this pattern where every pull request automatically got a plan summary comment before anyone even needed to manually run anything locally.

It caught several unintended changes during review that would have otherwise only been discovered after merging and applying. Sometimes not until it was already too late to easily prevent.

That earlier visibility shifted a lot of our infrastructure review conversations left to before merge rather than reactively after something had already gone wrong in production.
