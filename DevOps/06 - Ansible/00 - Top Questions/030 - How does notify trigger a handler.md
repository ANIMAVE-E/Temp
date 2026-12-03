# How does notify trigger a handler

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-does-notify-trigger-a-handler

#### **Interviewer:**

How does the notify keyword trigger a handler?

#### **Himanshu:**

A task includes a notify field naming the handler that should fire if that task reports a change.

If the task results in no change the handler is never triggered by it at all.

#### **Interviewer:**

Why does that connection between an actual reported change and the handler firing matter?

#### **Himanshu:**

- It means the handler only fires when something needed it
- A task that reports no change correctly leaves the handler untouched
- This is exactly what keeps handlers from firing unnecessarily on every single run

#### **Interviewer:**

Can multiple different tasks notify the exact same handler?

#### **Himanshu:**

Yes a very common pattern. Several tasks touching related configuration might all notify the same service restart handler.

Regardless of how many of those tasks change something the handler still only fires that one single time at the end of the play.

#### **Interviewer:**

What would happen if you forgot to add notify to a task that needed to trigger a handler?

#### **Himanshu:**

The handler simply would never fire even if that task's change required it. A silent gap that could leave a service running with stale configuration.

This is exactly why carefully reviewing which tasks need a notify is a important part of writing a correct playbook. Not something to add as an afterthought.

#### **Interviewer:**

Have you caught a real bug caused by a missing notify on a task that needed one?

#### **Himanshu:**

Yes a configuration file update task was missing its notify entirely which meant the service never restarted to pick up that new configuration.

The playbook reported success every time even though the running service was quietly still using its old stale configuration the whole time.

Adding the missing notify fixed it immediately and it became a checklist item to verify whenever adding a new configuration task that a service depended on.
