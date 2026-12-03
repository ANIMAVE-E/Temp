# What is the rescue section of a block used for

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-rescue-section-of-a-block-used-for

#### **Interviewer:**

What is the rescue section of a block used for?

#### **Himanshu:**

Defining tasks that run specifically when something in the block's main tasks section fails.

It lets you implement recovery or cleanup logic in response to a failure rather than just letting that failure halt the play entirely.

#### **Interviewer:**

What are some concrete real world examples of what you might put in a rescue section?

#### **Himanshu:**

- Rolling back a partially applied change if a later step in the block failed
- Sending a notification about the specific failure that just occurred
- Attempting an alternate fallback approach when the primary one did not work

#### **Interviewer:**

Does the rescue section get skipped entirely if nothing in the main tasks section ever fails?

#### **Himanshu:**

Yes it only runs if something in the main section failed. If everything in the main section succeeds rescue is simply never executed at all.

This is exactly the behavior you would want from something conceptually similar to a catch block in a more traditional programming language.

#### **Interviewer:**

What happens to the play's overall failure status if rescue successfully handles a failure from the main section?

#### **Himanshu:**

The block as a whole is considered to have recovered successfully. The play continues normally past that block rather than being treated as an unrecovered failure.

This is powerful. It lets you build resilience directly into your playbook's own logic rather than relying purely on manual intervention after a failure.

#### **Interviewer:**

Have you used a rescue section to implement real recovery logic for a failure scenario?

#### **Himanshu:**

Yes a block attempting to apply a configuration change had a rescue section that automatically reverted to the last known good configuration if the main apply step failed.

That automatic recovery meant a failed deployment never left the host in a broken intermediate state. It always cleanly fell back to something known to be working.

Building that safety net directly into the playbook itself gave us real confidence to run deployments without someone needing to manually intervene the moment something unexpected went wrong.
