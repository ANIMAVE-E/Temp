# What is the difference between running roles via a playbook versus include_role

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-running-roles-via-a-playbook-versus-include-role

#### **Interviewer:**

What is the actual difference between running roles through a playbook's roles field versus using include_role?

#### **Himanshu:**

The roles field is processed statically before the play even starts running. Include_role is processed dynamically at the point it appears in the task list.

That timing difference mirrors the same static versus dynamic distinction discussed earlier between import_tasks and include_tasks.

#### **Interviewer:**

Why would you reach for include_role rather than the plain roles field for a specific playbook need?

#### **Himanshu:**

- Needing to conditionally decide which role to run based on a runtime variable
- Needing to run a role at a specific point interleaved among other tasks rather than only at the very start of a play
- Needing to loop over include_role to run the same role multiple times with different parameters

#### **Interviewer:**

What would be lost by choosing include_role over the plain roles field for a simple straightforward case?

#### **Himanshu:**

Some of that upfront static predictability. Include_role's dynamic resolution happens at run time rather than being fully known before execution begins.

For a case with no need for that dynamic flexibility the plain roles field is simpler and slightly more predictable to reason about.

#### **Interviewer:**

Would you recommend defaulting to the plain roles field unless you need include_role's dynamic capability?

#### **Himanshu:**

Yes. Reaching for the simpler more predictable option by default and only using include_role's dynamic flexibility when a real need for it exists.

That default bias toward simplicity keeps a playbook's structure easier to reason about for anyone reading it later without that dynamic flexibility being necessary.

#### **Interviewer:**

Have you had to use include_role for a case where the plain roles field could not express what you needed?

#### **Himanshu:**

Yes we needed to run the exact same role multiple times with different configuration parameters for each iteration. Something the plain roles field simply cannot express since it can only include a role once per play.

Using include_role within a loop let us run that role repeatedly with different parameters each time. Exactly the dynamic capability that specific need required.

For every other simpler case in that same playbook though we stuck with the plain roles field since include_role's added flexibility was not necessary there.
