# What is a play in Ansible terminology

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-play-in-ansible-terminology

#### **Interviewer:**

What is a play in Ansible terminology?

#### **Himanshu:**

A mapping between a group of hosts and a set of tasks to execute against them.

A single playbook file can contain multiple plays each targeting a different group of hosts if needed.

#### **Interviewer:**

Why would a playbook need more than one play rather than just one covering everything?

#### **Himanshu:**

- Different groups of hosts often need different sets of tasks
- A play targeting web servers looks nothing like one targeting database servers
- Splitting them into separate plays keeps each one focused and readable

#### **Interviewer:**

Do plays within the same playbook run in the order they are written or can Ansible reorder them?

#### **Himanshu:**

They run in the exact order written just like tasks within a single play do.

That predictable sequential execution is important when one play's changes need to happen before another play's tasks make sense to run.

#### **Interviewer:**

Can two different plays within the same playbook target completely different sets of hosts?

#### **Himanshu:**

Yes each play independently declares which hosts it targets. They do not need to share the same target group at all.

This is exactly what lets one playbook orchestrate a coordinated deployment across different types of servers in one single run.

#### **Interviewer:**

Have you written a real playbook with multiple plays coordinating across different host types?

#### **Himanshu:**

Yes a deployment playbook had one play configuring database servers first followed by a second play configuring application servers that depended on that database being ready.

Keeping those as two separate plays within one playbook let us express that real dependency ordering clearly while still running the whole coordinated deployment through a single command.

It made the overall deployment sequence easy to follow just from reading the playbook's own structure from top to bottom.
