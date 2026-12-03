# What are Ansible facts

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-are-ansible-facts

#### **Interviewer:**

What are Ansible facts?

#### **Himanshu:**

System information Ansible automatically collects about a target host. Things like its operating system network interfaces and available memory.

These facts can then be referenced directly within tasks and templates to make decisions based on that host's actual real characteristics.

#### **Interviewer:**

What are some concrete examples of the kind of information Ansible facts capture?

#### **Himanshu:**

- The operating system distribution and version
- Network interface names and their IP addresses
- Available memory and CPU core count
- Mounted filesystems and their available space

#### **Interviewer:**

Why would having this information automatically available matter for writing a real playbook?

#### **Himanshu:**

Because it lets a single playbook adapt its behavior based on the actual target rather than needing separate hardcoded logic for every possible variation.

A task could install a package using the correct package manager name automatically based on the detected operating system fact rather than needing a manually maintained if else chain for every distribution.

#### **Interviewer:**

Does gathering facts add any real overhead to a playbook run?

#### **Himanshu:**

Yes some overhead since Ansible needs to connect and query the host for this information before the actual tasks even begin.

For very large inventories or very simple playbooks that do not need any facts this overhead is sometimes worth disabling explicitly.

#### **Interviewer:**

Have you used facts to write a playbook that adapted correctly across different target operating systems?

#### **Himanshu:**

Yes a playbook needed to install packages across a mix of Debian based and Red Hat based servers with different package manager commands.

Referencing the operating system family fact let one single task block correctly choose the right package manager for each host automatically rather than needing separate playbooks maintained for each distribution.

That single adaptable playbook simplified our automation compared to maintaining parallel versions for each operating system family separately.
