# What is the difference between ansible and ansible-playbook commands

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-ansible-and-ansible-playbook-commands

#### **Interviewer:**

What is the actual difference between the ansible command and the ansible-playbook command?

#### **Himanshu:**

The plain ansible command runs a single ad hoc module call against your inventory.

Ansible-playbook runs a full playbook file containing potentially many plays and tasks in sequence.

#### **Interviewer:**

What would be a good use case for the plain ansible command rather than writing a full playbook?

#### **Himanshu:**

- A quick one off check like confirming a service is running across a group of hosts
- Testing connectivity to a set of hosts before writing anything more elaborate
- A truly simple single action that does not warrant the structure of a full playbook

#### **Interviewer:**

Why would you reach for ansible-playbook rather than the plain ansible command for anything beyond that simple use case?

#### **Himanshu:**

Because a playbook lets you express ordered multi step logic conditionals and reusable structure that a single ad hoc command simply cannot express.

Anything repeatable or requiring more than one coordinated action belongs in a proper playbook rather than a one off ad hoc command.

#### **Interviewer:**

Does the plain ansible command support the same modules that a playbook's tasks would use?

#### **Himanshu:**

Yes it can call any module just like a playbook task would. The difference is scope and structure. Not which modules are available to it.

A single ad hoc ansible command call is equivalent to a playbook with exactly one task in exactly one play.

#### **Interviewer:**

Have you used the plain ansible command for a quick real world check rather than writing a full playbook?

#### **Himanshu:**

Yes during an incident I needed to quickly confirm whether a specific service was running across a whole fleet of servers.

A single plain ansible command with the service module gave me that answer within seconds. Writing a full playbook for that one off check would have been unnecessary overhead in that moment.

That kind of quick ad hoc check is honestly one of the most practically useful everyday applications of the plain ansible command beyond its use in any formal automated pipeline.
