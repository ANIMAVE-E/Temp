# What is the difference between include_tasks and import_tasks

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-include-tasks-and-import-tasks

#### **Interviewer:**

What is the actual difference between include_tasks and import_tasks?

#### **Himanshu:**

Import_tasks is processed statically at playbook parse time. Include_tasks is processed dynamically at actual run time.

That timing difference affects what each one can and cannot do.

#### **Interviewer:**

What does that static versus dynamic processing distinction mean in practice for how each behaves?

#### **Himanshu:**

- Import_tasks is resolved before the play even starts running so tags and conditionals apply to every task inside it uniformly
- Include_tasks is resolved during execution so it can use a variable to decide which file to include at run time
- Only include_tasks supports dynamic behavior like looping over the include itself

#### **Interviewer:**

Why would that dynamic capability of include_tasks matter for a real playbook need?

#### **Himanshu:**

Because sometimes you do not know which task file to include until run time. Based on a fact or a variable only known once the play starts executing.

Import_tasks simply cannot express that kind of dynamic decision since it is fully resolved before execution even begins.

#### **Interviewer:**

Is there a real performance or predictability tradeoff between choosing one over the other?

#### **Himanshu:**

Import_tasks is generally slightly more predictable and easier to reason about since everything is resolved upfront before any actual execution starts.

Include_tasks trades some of that upfront predictability for run time flexibility. Neither one is universally better. It depends on whether you need that dynamic capability.

#### **Interviewer:**

Have you had to choose between these two for a real playbook and what determined which one you picked?

#### **Himanshu:**

Yes we needed to include a different task file based on a runtime detected operating system fact which only include_tasks could express.

For most other static includes where the file to include never varied at run time we used import_tasks instead since its more predictable upfront resolution felt like the safer simpler default.

That distinction between needing dynamic behavior versus just wanting to break up a file for readability was the real deciding factor each time.
