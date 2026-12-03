# What is the order of variable precedence in Ansible

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-order-of-variable-precedence-in-ansible

#### **Interviewer:**

What is the actual order of variable precedence in Ansible when the same variable is defined in multiple places?

#### **Himanshu:**

A long defined order roughly running from role defaults at the lowest precedence up through inventory variables play variables and finally extra vars passed on the command line at the highest.

Extra vars specifically always win over everything else regardless of where else that same variable might be defined.

#### **Interviewer:**

Why does Ansible give command line extra vars the absolute highest precedence above everything else?

#### **Himanshu:**

- It gives you a reliable way to override anything for a specific one off run
- This is useful for testing or emergency overrides without needing to edit any actual files
- Nothing else in the precedence chain can accidentally override something explicitly passed this way

#### **Interviewer:**

Why does understanding this precedence order matter in practice rather than just being trivia?

#### **Himanshu:**

Because debugging why a variable has an unexpected value requires knowing exactly where in that precedence chain the winning definition came from.

Without understanding the order you could waste real time checking the wrong location entirely while the actual winning value sits somewhere else in the chain.

#### **Interviewer:**

Is there a reliable way to inspect which value a variable resolved to and where it came from during a real run?

#### **Himanshu:**

Using the debug module to print a variable's actual resolved value during a play is the most direct way to confirm what it ended up being.

Combined with understanding the precedence order that confirmed value helps you trace backward toward figuring out exactly which definition won.

#### **Interviewer:**

Have you had to debug a real variable precedence confusion in a large codebase?

#### **Himanshu:**

Yes a variable had a unexpected value during a run and it took checking role defaults group_vars and the playbook itself before finding an inventory level override nobody remembered setting.

Understanding the actual precedence order was what let us systematically check each location in the correct priority sequence rather than guessing randomly at where the actual winning definition might be.

That experience is why understanding this precedence order well is worth the upfront investment rather than treating it as something to look up only when stuck.
