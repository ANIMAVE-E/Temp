# What is a block in Ansible and how does it group tasks

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-block-in-ansible-and-how-does-it-group-tasks

#### **Interviewer:**

What is a block in Ansible and how does it group tasks?

#### **Himanshu:**

A construct that groups related tasks together so they can share common settings like a when condition or error handling behavior.

It lets you apply something like a single when condition to an entire group of tasks at once rather than repeating it individually on each one.

#### **Interviewer:**

What are the actual practical benefits of using a block rather than just repeating settings on every individual task?

#### **Himanshu:**

- Avoiding repetitive duplication of the same when condition or become setting across many tasks
- Keeping related tasks visually grouped together for easier reading
- Enabling structured error handling through the rescue and always sections

#### **Interviewer:**

Does a block behave any differently from a plain sequential list of tasks beyond just this shared settings convenience?

#### **Himanshu:**

The bigger difference comes from its optional rescue and always sections which add real error handling capability a plain flat task list simply does not have.

Without a block you would have no clean way to express something like try this and if it fails do this instead within your playbook's own structure.

#### **Interviewer:**

Would you recommend wrapping every set of related tasks in a block regardless of whether you need that error handling capability?

#### **Himanshu:**

Not necessarily. For simple sequential tasks without any shared condition or need for error handling a plain task list is simpler and sufficient.

Reaching for a block specifically when you need shared settings or error handling keeps your playbook's structure meaningful rather than adding unnecessary nesting everywhere.

#### **Interviewer:**

Have you used a block to apply a shared condition across several related tasks in a real playbook?

#### **Himanshu:**

Yes several tasks specific to one operating system all needed the exact same when condition checking that operating system fact.

Wrapping them in a single block with that condition applied once at the block level meant we did not need to repeat that identical when clause on every single individual task.

It made that section of the playbook noticeably cleaner and meant updating that condition later only required changing it in one single place rather than several repeated ones.
