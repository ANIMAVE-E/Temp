# What is the difference between terraform apply and terraform apply -auto-approve

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-terraform-apply-and-terraform-apply-auto-approve

#### **Interviewer:**

What is the actual difference between terraform apply and terraform apply with the auto approve flag?

#### **Himanshu:**

Plain apply shows the plan and pauses for you to type yes before making any changes.

Auto approve skips that confirmation prompt entirely and applies immediately without asking.

#### **Interviewer:**

Why would that confirmation prompt matter as a safety mechanism?

#### **Himanshu:**

Because it gives a human a final chance to review the plan and catch anything unexpected before changes happen.

Removing that pause removes the very last line of defense against an unreviewed or unexpected change reaching real infrastructure.

#### **Interviewer:**

When would using auto approve be a reasonable and safe thing to do?

#### **Himanshu:**

- Inside a CI pipeline where the plan has already been reviewed and approved through a separate process
- For automated pipelines applying a previously saved and already reviewed plan file
- Generally not for a human running apply interactively on their own machine

#### **Interviewer:**

What is the actual risk of using auto approve carelessly outside of a properly controlled pipeline?

#### **Himanshu:**

An unexpected or unreviewed change could apply immediately with no opportunity to catch it before real infrastructure is affected.

This is exactly the kind of shortcut that feels convenient in the moment but increases the chance of a costly mistake reaching production.

#### **Interviewer:**

Have you seen auto approve misused in a way that caused a real problem?

#### **Himanshu:**

Yes someone once ran apply with auto approve locally out of habit from their CI script without reviewing the plan first.

It applied an unexpected change that had been sitting in their branch from an earlier unrelated experiment they had forgotten to revert.

After that we restricted auto approve usage to strictly our CI pipeline where a separate review gate already existed before that flag was ever invoked.
