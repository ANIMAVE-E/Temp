# What is state file corruption and how would you recover from it

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-state-file-corruption-and-how-would-you-recover-from-it

#### **Interviewer:**

What is state file corruption and how would you recover from it?

#### **Himanshu:**

A state file that has become malformed or internally inconsistent. Often due to an interrupted write or a manual edit gone wrong.

Recovery usually involves restoring from a recent backup or versioned snapshot since directly repairing a corrupted state file by hand is risky.

#### **Interviewer:**

What are the actual common causes of state file corruption in a real environment?

#### **Himanshu:**

- A process being killed abruptly mid write to the state file
- Two concurrent writes happening without proper locking in place
- A manual hand edit to the state file that introduces invalid structure

#### **Interviewer:**

Why does a remote backend with versioning matter so much for recovering from this kind of corruption?

#### **Himanshu:**

Because it lets you roll back to a previous known good version of state rather than needing to manually reconstruct it from scratch.

Without that versioning history a corrupted state file with no backup could mean losing track of your entire infrastructure's management state.

#### **Interviewer:**

What would you do if you discovered corruption but had no recent backup or versioned snapshot available?

#### **Himanshu:**

In the worst case rebuilding state through a series of terraform import commands against every actual real resource.

This is tedious and error prone work. It underscores why having proper backend versioning in place from the start is so important rather than needing to reconstruct everything manually after the fact.

#### **Interviewer:**

Have you recovered from a real state corruption incident and what made that recovery possible?

#### **Himanshu:**

Yes a state file became corrupted after a locking failure let two applies write simultaneously against the same state.

Because our S3 backend had versioning enabled we were able to roll back to the version from immediately before that corrupted write and resume normally from there.

That incident was directly what convinced us to double check our locking configuration was working correctly. Not just assumed to be configured properly without ever being tested.
