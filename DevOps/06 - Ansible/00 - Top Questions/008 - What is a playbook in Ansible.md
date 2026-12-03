# What is a playbook in Ansible

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-playbook-in-ansible

#### **Interviewer:**

What is a playbook in Ansible?

#### **Himanshu:**

A YAML file describing one or more plays. Each play mapping a set of tasks to a group of hosts.

It is the primary way you express what configuration Ansible should apply and to which machines.

#### **Interviewer:**

What does the actual basic structure of a playbook look like?

#### **Himanshu:**

- A list of plays each specifying which hosts it targets
- Each play containing a list of tasks to execute
- Optional variables handlers and other settings scoped to that specific play

#### **Interviewer:**

Why does Ansible use plain YAML for playbooks rather than a more expressive programming language?

#### **Himanshu:**

Because YAML is readable even by someone without deep programming experience. Lowering the barrier for a whole team to read and review configuration.

That readability is a real deliberate design choice. Trading some programming flexibility for something a much wider audience can understand and review.

#### **Interviewer:**

Can a playbook reference reusable pieces of logic rather than defining every single task inline?

#### **Himanshu:**

Yes through roles and included task files a playbook can stay clean and high level while the actual detailed logic lives in reusable well organized pieces.

A large playbook that tries to define everything inline quickly becomes hard to read and maintain compared to one that delegates to well structured roles.

#### **Interviewer:**

Have you written a real playbook that started simple and grew complex enough to need restructuring into roles?

#### **Himanshu:**

Yes an early playbook configuring our web servers started as one flat file with every task defined directly inline.

As it grew to cover package installation configuration file management and service setup all in one place it became hard to navigate and understand at a glance.

Restructuring it into a proper role with clearly separated task files made the same logic dramatically easier to read and maintain going forward.
