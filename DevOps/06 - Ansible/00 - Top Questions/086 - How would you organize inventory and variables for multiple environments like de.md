# How would you organize inventory and variables for multiple environments like dev and prod

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-organize-inventory-and-variables-for-multiple-environments-like-dev-and-prod

#### **Interviewer:**

How would you organize inventory and variables for multiple environments like dev and production?

#### **Himanshu:**

Separate inventory files per environment each with their own group_vars scoped to that environment.

A shared roles directory reused across every environment while only the actual inventory and variable values differ between them.

#### **Interviewer:**

What does a typical directory layout for this kind of multi environment organization look like?

#### **Himanshu:**

- An inventories directory with separate subdirectories for dev staging and production
- Each environment subdirectory holding its own inventory file and group_vars
- A shared roles directory referenced identically from every environment's own playbook

#### **Interviewer:**

Why does keeping roles shared across every environment matter rather than duplicating them per environment?

#### **Himanshu:**

Because a fix or improvement to shared role logic should apply consistently everywhere. Not require separately updating a duplicated copy per environment.

Duplicating roles per environment would risk configuration drift between environments over time as each duplicated copy evolves independently.

#### **Interviewer:**

Does this kind of separate directory per environment structure prevent the same accidental wrong environment mistake that workspace confusion in Terraform can cause?

#### **Himanshu:**

Yes for the same underlying reason. Being in the wrong directory is visually obvious in a way that a wrong flag or wrong context switch is not.

That same structural safety principle applies here just as much as it does for any other tool managing multiple environments.

#### **Interviewer:**

Have you organized a real multi environment Ansible setup this way and how did it hold up over time?

#### **Himanshu:**

Yes we structured our inventories directory with separate dev staging and production subdirectories each with their own inventory and group_vars while sharing one single roles directory across all three.

It held up well over more than a year of active use. Any role improvement automatically benefited every environment on its own next run without needing separate duplicated updates.

The clear visual separation between environment directories also meaningfully reduced the risk of anyone accidentally running a playbook against the wrong environment by mistake.
