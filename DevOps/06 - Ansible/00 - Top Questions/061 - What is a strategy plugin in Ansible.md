# What is a strategy plugin in Ansible

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-strategy-plugin-in-ansible

#### **Interviewer:**

What is a strategy plugin in Ansible?

#### **Himanshu:**

A plugin controlling exactly how Ansible coordinates task execution across multiple hosts within a play.

It determines whether every host must finish one task before any host moves to the next or whether hosts can proceed independently.

#### **Interviewer:**

Why does Ansible need a pluggable strategy mechanism rather than just one single fixed execution model?

#### **Himanshu:**

- Different needs call for different coordination behavior across hosts
- Some playbooks need every host synchronized at each step
- Others benefit from letting faster hosts proceed without waiting on slower ones

#### **Interviewer:**

What is the actual default strategy Ansible uses if you never explicitly specify one?

#### **Himanshu:**

The linear strategy which keeps every host synchronized. All hosts must complete a given task before any of them move on to the next task.

This default matches most people's intuitive mental model of how a playbook should behave step by step.

#### **Interviewer:**

Would you recommend changing away from that default strategy for most typical playbooks?

#### **Himanshu:**

Not usually. The default linear behavior is what most people expect and reason about correctly without needing to think carefully about execution ordering.

Changing strategy is a deliberate choice for specific performance needs. Not something to reach for casually without understanding the actual tradeoff involved.

#### **Interviewer:**

Have you had a real reason to change away from the default strategy for a specific playbook?

#### **Himanshu:**

Yes for a playbook running against hosts with widely varying performance characteristics the default synchronized behavior meant fast hosts sat idle waiting on slow ones every single step.

Switching that specific playbook to the free strategy let faster hosts proceed independently which meaningfully reduced our overall total run time.

That was a deliberate performance tradeoff we made only after understanding exactly what changed about task ordering guarantees as a result of that switch.
