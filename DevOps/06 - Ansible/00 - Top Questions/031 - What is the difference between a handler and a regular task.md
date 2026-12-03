# What is the difference between a handler and a regular task

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-a-handler-and-a-regular-task

#### **Interviewer:**

What is the actual difference between a handler and a regular task?

#### **Himanshu:**

A regular task always runs whenever the play reaches it in sequence.

A handler only runs if explicitly notified by another task and typically runs once at the end of the play. Not inline where it is defined.

#### **Interviewer:**

Why does that deferred end of play execution matter for how handlers are typically used?

#### **Himanshu:**

- It naturally deduplicates multiple notifications into one single execution
- It groups anything requiring a restart or reload until after all related changes have already happened
- This avoids restarting a service multiple times for multiple related configuration changes

#### **Interviewer:**

Can a handler be forced to run immediately rather than waiting until the natural end of the play?

#### **Himanshu:**

Yes through an explicit meta task that flushes handlers at that specific point rather than waiting for the play to naturally finish.

This is useful when a later task in the same play depends on that handler's effect having already happened before it can proceed correctly.

#### **Interviewer:**

What would go wrong if you needed a handler's effect to happen before a later task but never explicitly flushed it?

#### **Himanshu:**

The later task could run against a still stale state since the handler that would have updated it had not fired yet.

Understanding when you need an early flush versus letting handlers run at their natural default end of play point is an important part of correctly sequencing a real playbook.

#### **Interviewer:**

Have you had to explicitly flush handlers early to solve a sequencing problem in a real playbook?

#### **Himanshu:**

Yes a later task needed to verify a service was running with its newly restarted state but the restart handler had not fired yet since it was still waiting for the natural end of play.

Adding an explicit flush handlers step right before that verification task ensured the restart had already happened by the time the check ran.

It was a good reminder that handlers' default deferred timing is usually exactly what you want but does need to be understood and occasionally overridden for cases where a later task depends on that earlier effect.
