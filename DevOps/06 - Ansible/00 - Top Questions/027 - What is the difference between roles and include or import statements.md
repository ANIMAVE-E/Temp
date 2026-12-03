# What is the difference between roles and include or import statements

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-roles-and-include-or-import-statements

#### **Interviewer:**

What is the actual difference between using roles versus include or import statements?

#### **Himanshu:**

A role follows a standardized directory structure and is treated as a full reusable unit with its own defaults handlers and metadata.

Include and import statements pull in specific task files directly without that full role structure. More lightweight for smaller reuse needs.

#### **Interviewer:**

What would be a good reason to reach for a simple include or import rather than the full role structure?

#### **Himanshu:**

- A small piece of reusable logic that does not need its own variables handlers or metadata
- Breaking up one large playbook into smaller readable files without needing full role packaging
- A quick reuse need where the full role ceremony would be unnecessary overhead

#### **Interviewer:**

Does choosing include or import over a full role limit what you can express compared to a role?

#### **Himanshu:**

Somewhat. You lose the built in structure for defaults handlers and dependency management a proper role provides.

For something simple that structure was never needed anyway. For something that will grow more complex over time a proper role is usually the better long term choice.

#### **Interviewer:**

Would you recommend starting with a simple include or import and later upgrading to a full role if the need grows?

#### **Himanshu:**

Yes a reasonable approach. Starting simple and only investing in the full role structure once reuse or complexity justifies it.

Premature role creation for something that never grows complex just adds unnecessary structure without delivering proportional benefit.

#### **Interviewer:**

Have you started with a simple include and later upgraded it into a full role once the need grew?

#### **Himanshu:**

Yes a small included task file handling a specific configuration step started simple but grew to need its own variables and a handler as our requirements evolved.

At that point converting it into a proper role made sense since it had organically grown into something that needed that fuller structure.

Starting simple and evolving toward more structure only once needed felt like the right progression rather than over engineering something from the very start before we even knew how complex it would eventually become.
