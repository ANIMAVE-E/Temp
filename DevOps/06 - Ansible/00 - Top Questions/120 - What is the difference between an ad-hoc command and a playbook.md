# What is the difference between an ad-hoc command and a playbook

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-an-ad-hoc-command-and-a-playbook

#### **Interviewer:**

What is the actual difference between an ad hoc command and a playbook?

#### **Himanshu:**

An ad hoc command is a single one time module call run directly through the plain ansible command.

A playbook is a structured reusable file describing potentially many plays and tasks meant to be run repeatedly.

#### **Interviewer:**

Why does that distinction matter for how each one fits into a real workflow?

#### **Himanshu:**

- An ad hoc command is disposable. Not something meant to be saved or reused later
- A playbook is meant to be version controlled reviewed and run repeatedly
- Choosing the right one for a given need keeps your actual workflow appropriately structured

#### **Interviewer:**

Would you ever convert a useful ad hoc command into a proper playbook later?

#### **Himanshu:**

Yes common. An ad hoc command that turns out to be something you keep running repeatedly is a signal it deserves to become a proper reusable playbook instead.

That natural progression from quick exploration to formalized reusable automation is a healthy and common pattern.

#### **Interviewer:**

Does an ad hoc command support the exact same level of complexity as a playbook task in terms of conditionals and loops?

#### **Himanshu:**

Not as cleanly. Ad hoc commands are meant for simple direct module calls. Not for expressing conditionals loops or multi step logic the way a proper playbook can.

Trying to force complex logic into an ad hoc command is exactly the signal that it is time to move that logic into a proper playbook instead.

#### **Interviewer:**

Have you converted a real ad hoc command you kept reusing into a proper playbook?

#### **Himanshu:**

Yes I found myself running the exact same ad hoc command to check disk space across our fleet several times a week during a period of active capacity monitoring.

Converting that into a small proper playbook with a clean readable report output made it easier to run consistently and share the results with the rest of the team.

That small investment paid for itself quickly once running it stopped requiring remembering the exact right ad hoc syntax every single time.
