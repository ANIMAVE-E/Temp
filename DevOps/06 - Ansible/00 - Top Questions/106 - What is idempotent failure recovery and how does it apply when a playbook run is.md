# What is idempotent failure recovery and how does it apply when a playbook run is interrupted

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-idempotent-failure-recovery-and-how-does-it-apply-when-a-playbook-run-is-interrupted

#### **Interviewer:**

What is idempotent failure recovery and how does it apply when a playbook run gets interrupted?

#### **Himanshu:**

The property that lets you safely rerun an interrupted playbook from the start without worrying about duplicating or corrupting anything already completed.

Because most Ansible tasks are idempotent by design a rerun simply reports no change for anything that already succeeded and continues from wherever it left off.

#### **Interviewer:**

Why does this property matter so much for how teams handle a interrupted playbook run?

#### **Himanshu:**

- You do not need to manually figure out exactly where the run stopped
- You do not need to manually undo anything before safely retrying
- Simply rerunning the same playbook is the correct and safe response in most cases

#### **Interviewer:**

Does this recovery property hold true for every single kind of task or are there exceptions?

#### **Himanshu:**

It depends on whether every task involved is idempotent. Command and shell tasks without a proper changed_when condition can break this guarantee.

Understanding which tasks in your specific playbook might not be safe to rerun matters for correctly trusting this recovery pattern for that specific playbook.

#### **Interviewer:**

What would you do for a task that is not idempotent and could cause a real problem if rerun after an interruption?

#### **Himanshu:**

Adding a proper check before that task confirming it has not already run. Or wrapping it in logic that makes it safe to execute more than once.

Identifying and specifically addressing these non idempotent tasks is exactly what makes an entire playbook trustworthy to simply rerun after any interruption.

#### **Interviewer:**

Have you relied on this idempotent recovery property after a real interrupted playbook run?

#### **Himanshu:**

Yes a playbook run was interrupted by a network blip partway through and we simply reran it from the start without any special recovery process.

Every already completed task correctly reported no change while the remaining incomplete work picked up right where it had left off.

That confidence to simply rerun without careful manual investigation is one of the most practically valuable benefits of building playbooks around properly idempotent tasks from the very start.
