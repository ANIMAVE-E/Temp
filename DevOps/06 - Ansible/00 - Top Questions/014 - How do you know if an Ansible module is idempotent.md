# How do you know if an Ansible module is idempotent

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-do-you-know-if-an-ansible-module-is-idempotent

#### **Interviewer:**

How would you know if a given Ansible module is idempotent?

#### **Himanshu:**

Checking the module's own documentation which typically states its idempotent behavior explicitly.

Running it twice in a row and confirming the second run reports no change is also a simple direct way to verify it yourself.

#### **Interviewer:**

Are all built in Ansible modules idempotent by default or does that vary?

#### **Himanshu:**

- Most purpose built modules are idempotent by design
- The command and shell modules are notably not idempotent on their own
- Those two specifically just execute whatever command you give them every single run regardless of current state

#### **Interviewer:**

Why are the command and shell modules specifically the exception rather than following the same idempotent pattern as most other modules?

#### **Himanshu:**

Because they simply execute an arbitrary command without any built in awareness of what that command does or what state it should achieve.

Ansible has no way to check current state for an arbitrary shell command the way a purpose built module can for a specific well defined action.

#### **Interviewer:**

What can you do to make a command or shell task behave more idempotently despite that inherent limitation?

#### **Himanshu:**

Using changed_when to explicitly define what output or condition indicates a real change happened.

Without that explicit condition Ansible would report every single run of that command as a change even when the underlying reality never changed at all.

#### **Interviewer:**

Have you had to add this kind of explicit changed_when condition to a shell task to make it behave more correctly?

#### **Himanshu:**

Yes a shell task running a specific system command always reported as changed even on repeated runs where nothing had changed.

Adding a changed_when condition checking the command's actual output for a specific marker indicating a real change fixed that misleading reporting completely.

It made our playbook's summary output finally trustworthy again rather than always showing changes even during uneventful runs.
