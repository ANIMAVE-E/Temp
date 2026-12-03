# How would you handle Windows hosts differently from Linux hosts in Ansible

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-handle-windows-hosts-differently-from-linux-hosts-in-ansible

#### **Interviewer:**

How would you handle Windows hosts differently from Linux hosts in Ansible?

#### **Himanshu:**

Using WinRM as the connection method instead of SSH and Windows specific modules designed for that platform's own conventions.

Playbooks targeting Windows hosts use different modules for common tasks like package management and service control compared to their Linux equivalents.

#### **Interviewer:**

What are the actual concrete differences in modules you would use for a common task across these two platforms?

#### **Himanshu:**

- Win_package instead of apt or yum for installing software on Windows
- Win_service instead of the plain service module for managing Windows services
- Win_copy and win_template instead of the standard copy and template modules

#### **Interviewer:**

Why does Ansible need this separate set of Windows specific modules rather than having the same modules work identically across both platforms?

#### **Himanshu:**

Because Windows and Linux have fundamentally different underlying package management service control and file system conventions.

A single unified module trying to abstract over both platforms would lose the platform specific detail each operating system requires to work correctly.

#### **Interviewer:**

Can a single playbook target both Windows and Linux hosts together or does it need to be split into separate playbooks?

#### **Himanshu:**

A single playbook can target both through separate plays each using the appropriate platform specific modules for its own targeted group.

Combining them within one playbook file works fine as long as each individual play stays correctly scoped to the platform it is meant to configure.

#### **Interviewer:**

Have you managed a real mixed fleet with both Windows and Linux hosts through Ansible?

#### **Himanshu:**

Yes we managed a mixed fleet where most infrastructure was Linux but a handful of specific legacy applications required Windows hosts.

Structuring our playbook with separate plays for each platform using their respective appropriate modules let us manage both from within the same overall automation without any real friction.

It took some initial learning to understand the Windows specific module ecosystem but once established it worked just as reliably as our existing Linux automation.
