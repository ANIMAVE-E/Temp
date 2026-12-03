# What are Ansible roles and why are they useful

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-are-ansible-roles-and-why-are-they-useful

#### **Interviewer:**

What are Ansible roles and why are they useful?

#### **Himanshu:**

A standardized way of packaging tasks variables files and handlers into a reusable self contained unit.

They are useful because they let you write configuration once and reuse it consistently across multiple playbooks and even multiple projects.

#### **Interviewer:**

What are the actual practical benefits a role delivers over just writing everything directly inline in a playbook?

#### **Himanshu:**

- Reusability across multiple playbooks without copying code
- A predictable standard directory structure everyone on the team already understands
- Easier testing and versioning since a role is a self contained unit

#### **Interviewer:**

Does adopting roles require rewriting an existing playbook from scratch or can it be done incrementally?

#### **Himanshu:**

It can be done incrementally. Extracting one logical piece of an existing playbook into its own role at a time rather than requiring one big rewrite.

That incremental extraction lets a team gradually adopt the role based structure without needing to pause other work for a large disruptive refactor.

#### **Interviewer:**

Would every single piece of playbook logic benefit from being extracted into its own role?

#### **Himanshu:**

Not necessarily. Something used only once in one specific playbook does not need the extra structure a role adds.

Roles earn their value through reuse. Extracting something purely for organizational tidiness without real reuse can add indirection without delivering much actual benefit.

#### **Interviewer:**

Have you adopted roles incrementally for a real growing codebase and what benefit did it deliver?

#### **Himanshu:**

Yes we gradually extracted our most commonly repeated configuration patterns into roles over several months rather than attempting one large upfront rewrite.

By the end nearly every playbook simply composed a handful of well tested reusable roles rather than each one reimplementing similar logic independently.

That incremental approach meant we kept shipping real work throughout the transition rather than needing to pause everything for a disruptive big bang restructuring effort.
