# What is a loop in Ansible and how do you iterate over a list

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-loop-in-ansible-and-how-do-you-iterate-over-a-list

#### **Interviewer:**

What is a loop in Ansible and how would you iterate over a list with it?

#### **Himanshu:**

A mechanism for running the same task once for each item in a list rather than writing that task repeatedly by hand.

You add a loop keyword to a task referencing the list and the task then runs once per item with that item accessible through a special variable.

#### **Interviewer:**

What are some concrete real world examples of when you would reach for a loop?

#### **Himanshu:**

- Installing several packages from one list rather than one task per package
- Creating multiple user accounts from a list of usernames
- Applying the same configuration change across a list of files

#### **Interviewer:**

Why would using a loop be preferable to just writing out several nearly identical tasks by hand?

#### **Himanshu:**

Because a loop keeps the logic in one single place. A change to that logic only needs to happen once rather than being repeated across every duplicated task.

It also keeps the playbook itself shorter and easier to read at a glance compared to a long list of nearly identical repeated tasks.

#### **Interviewer:**

Does the order items are processed in a loop matter and is it predictable?

#### **Himanshu:**

Yes items are processed in the exact order they appear in the list. Predictable and not reordered by Ansible on its own.

This matters whenever the order of operations across those items matters for correctness. Like installing dependencies before the package that needs them.

#### **Interviewer:**

Have you used a loop to replace a set of duplicated tasks in a real playbook?

#### **Himanshu:**

Yes an early playbook had five nearly identical tasks each installing one specific package with only the package name differing between them.

Replacing those five separate tasks with one single task using a loop over a list of package names made the playbook shorter and meant adding a new package only required adding one line to that list rather than duplicating an entire task block.

It was a simple change that made a meaningful difference in how easy that playbook was to maintain going forward.
