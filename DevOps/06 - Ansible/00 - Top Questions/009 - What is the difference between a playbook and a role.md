# What is the difference between a playbook and a role

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-a-playbook-and-a-role

#### **Interviewer:**

What is the actual difference between a playbook and a role?

#### **Himanshu:**

A playbook is the entry point that defines which hosts get which configuration applied.

A role is a reusable self contained package of tasks variables and files that a playbook can call rather than defining everything inline itself.

#### **Interviewer:**

Why would a team organize their configuration into roles rather than just writing everything directly inside playbooks?

#### **Himanshu:**

- Roles are reusable across multiple playbooks and even across different projects
- They keep related tasks variables and files bundled together in one predictable structure
- A playbook calling several roles stays clean and readable rather than becoming one giant file

#### **Interviewer:**

Can a single playbook call multiple roles together to build up a complete server configuration?

#### **Himanshu:**

Yes this is a common pattern. A playbook might call a common role a web server role and a monitoring agent role together to fully configure one type of server.

Each role stays focused on its own specific responsibility while the playbook composes them into the complete desired configuration for that host.

#### **Interviewer:**

Would a simple one off task ever justify creating a full role rather than just writing a quick playbook?

#### **Himanshu:**

Not really. A role adds real structure that is only worth the overhead for something reusable.

For a truly one off task a simple playbook without the full role structure is often perfectly appropriate and avoids unnecessary ceremony.

#### **Interviewer:**

Have you refactored a growing playbook into proper roles and what benefit did it deliver?

#### **Himanshu:**

Yes an application deployment playbook that had grown to handle several different server types all inline became hard to maintain.

Splitting it into separate roles for each server type meant each one could be tested and updated independently without risking unintended effects on the others.

It also meant a new team member could understand any single role's specific responsibility quickly rather than needing to read through one enormous tangled playbook to find the relevant part.
