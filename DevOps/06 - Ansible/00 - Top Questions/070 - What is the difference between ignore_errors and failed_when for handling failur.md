# What is the difference between ignore_errors and failed_when for handling failures

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-ignore-errors-and-failed-when-for-handling-failures

#### **Interviewer:**

What is the actual difference between ignore_errors and failed_when for handling task failures?

#### **Himanshu:**

Ignore_errors lets a play continue past a task that failed. The failure still happened. Ansible just does not stop the play because of it.

Failed_when redefines what counts as a failure in the first place for that specific task.

#### **Interviewer:**

Why does that distinction matter for correctly interpreting a playbook's own reported outcome?

#### **Himanshu:**

- Ignore_errors still shows the task as failed in the run summary even though execution continued
- Failed_when can make a task that would have failed by default report success instead
- Using the wrong one for a given situation can mislead anyone reading that run's summary

#### **Interviewer:**

When would you reach for ignore_errors rather than a custom failed_when condition?

#### **Himanshu:**

When a task might fail for a legitimate reason but you want the rest of the play to continue regardless of that specific outcome.

Failed_when is better suited when you can express precisely what should and should not count as a failure for that task. Ignore_errors is more of a blunt continue anyway regardless of what happened.

#### **Interviewer:**

Is there a real risk of overusing ignore_errors across a playbook rather than using it selectively?

#### **Himanshu:**

Yes. Sprinkling it everywhere can mask real problems that deserved attention rather than being silently continued past.

Using it deliberately for specific understood cases rather than as a blanket habit keeps a playbook's failure reporting meaningful and trustworthy.

#### **Interviewer:**

Have you seen a real problem masked by overly liberal use of ignore_errors in a playbook?

#### **Himanshu:**

Yes a playbook had ignore_errors scattered across several tasks and a important failure went completely unnoticed for weeks since the play always reported overall success regardless.

Removing ignore_errors from tasks where it was not necessary and replacing it with proper failed_when conditions where appropriate restored trustworthy failure reporting across that entire playbook.

It was a good lesson in treating ignore_errors as a deliberate targeted tool. Not a default habit reached for whenever a task's failure felt inconvenient to deal with properly.
