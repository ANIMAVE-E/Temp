# What is the difference between become and become_user

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-become-and-become-user

#### **Interviewer:**

What is the actual difference between become and become_user?

#### **Himanshu:**

Become is a boolean flag turning privilege escalation on or off for a task.

Become_user specifies exactly which user to escalate to. Defaulting to root if not explicitly set otherwise.

#### **Interviewer:**

Why would you need become_user to be something other than root for a real world case?

#### **Himanshu:**

- An application that needs to run as its own dedicated service account rather than root
- A task that only needs the permissions of a specific non root user rather than full root access
- Following least privilege by escalating only to exactly the specific user required rather than always defaulting to full root

#### **Interviewer:**

Does setting become_user to a non root user still require the same kind of sudo configuration as escalating to root?

#### **Himanshu:**

Yes. The underlying host still needs to be configured to allow that specific escalation to that specific target user through sudo or an equivalent mechanism.

Without that proper host side configuration the escalation attempt would simply fail regardless of which specific user you were trying to become.

#### **Interviewer:**

Would you recommend defaulting to root escalation for convenience or being more deliberate about the specific become_user for each task?

#### **Himanshu:**

Being more deliberate wherever practical. Escalating only to exactly the specific user a task needs follows least privilege more carefully than defaulting to root out of convenience.

For simple environments where this distinction matters less defaulting to root is a reasonable pragmatic choice. For anything security sensitive the more deliberate approach is worth the extra care.

#### **Interviewer:**

Have you configured become_user to a specific non root user for a real security sensitive task?

#### **Himanshu:**

Yes a task managing an application's own configuration files needed to run as that application's dedicated service account rather than full root.

Setting become_user specifically to that service account meant the task had exactly the permissions it needed. Nothing more and nothing less than what the actual work required.

That deliberate scoping was a small extra effort that meaningfully reduced our overall privilege exposure across the fleet.
