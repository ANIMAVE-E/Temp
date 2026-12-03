# What is a handler in Ansible

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-handler-in-ansible

#### **Interviewer:**

What is a handler in Ansible?

#### **Himanshu:**

A special kind of task that only runs when explicitly notified by another task. Typically used for actions like restarting a service after a config file changes.

It runs at most once at the end of a play regardless of how many tasks notified it during that run.

#### **Interviewer:**

Why would you want a service restart to happen through a handler rather than as a normal task run every single time?

#### **Himanshu:**

- A normal task would restart the service on every single playbook run regardless of whether anything changed
- A handler only fires when something changed that requires that restart
- This avoids unnecessary service restarts that could cause real disruption for no actual reason

#### **Interviewer:**

What does it mean that a handler runs at most once even if multiple tasks notify it during the same play?

#### **Himanshu:**

If three separate tasks all notify the same handler it still only runs one single time at the end. Not three separate times.

This is important for something like a service restart. You only want it to happen once even if several different configuration changes each individually triggered that same need.

#### **Interviewer:**

When exactly during a play's execution does a handler run relative to the tasks that notified it?

#### **Himanshu:**

By default handlers run at the very end of a play after every regular task has already completed.

This means a handler notified early in a play does not fire immediately. It waits until that natural end of play point unless you explicitly flush handlers earlier.

#### **Interviewer:**

Have you used a handler to solve a real problem with unnecessary repeated service restarts?

#### **Himanshu:**

Yes before understanding handlers properly our playbook restarted a web server on every single run regardless of whether its configuration had changed at all.

Moving that restart into a proper handler notified only by the actual config file task meant the service only restarted when something changed.

That single change eliminated unnecessary brief service interruptions that had previously been happening even during completely uneventful playbook runs.
