# What is the become directive used for

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-become-directive-used-for

#### **Interviewer:**

What is the become directive used for?

#### **Himanshu:**

Escalating privileges on the target host to run a task as a different user. Typically root through sudo.

It lets a task perform an action that its normal connection user would not have permission to do on its own.

#### **Interviewer:**

Why does Ansible need this explicit privilege escalation mechanism rather than just always connecting as root directly?

#### **Himanshu:**

- Connecting directly as root is generally considered a poor security practice
- Most environments restrict direct root SSH login entirely
- Become lets you connect as a normal restricted user and escalate only for specific tasks that need it

#### **Interviewer:**

Can become be set at different levels within a playbook or is it only a task level setting?

#### **Himanshu:**

It can be set at the task play or even the entire playbook level. Applying that escalation broadly rather than needing to repeat it on every single individual task.

This flexibility lets you apply become exactly where it is needed without unnecessary repetition across many tasks that all require the same escalation.

#### **Interviewer:**

Would you recommend setting become at the playbook level by default for convenience even if not every single task needs it?

#### **Himanshu:**

Generally not as a blanket default. Applying it only where needed follows the principle of least privilege more carefully.

Setting it broadly out of pure convenience can mean tasks running with more privilege than they require. Worth avoiding as a careless default habit.

#### **Interviewer:**

Have you had to think carefully about exactly where to apply become in a real playbook rather than just enabling it everywhere?

#### **Himanshu:**

Yes we reviewed a playbook that had become set at the entire play level even though only about half its tasks needed elevated privileges.

Scoping become down to just the specific tasks that needed it meant the rest ran with our normal restricted connection user's more limited privileges instead.

That more deliberate scoping reduced our overall privilege exposure without sacrificing any actual functionality the playbook needed to perform.
