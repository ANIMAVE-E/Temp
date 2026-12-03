# What is a meta dependency in an Ansible role

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-meta-dependency-in-an-ansible-role

#### **Interviewer:**

What is a meta dependency in an Ansible role?

#### **Himanshu:**

A declaration inside a role's meta file specifying another role that must run before this one can.

Ansible automatically runs those declared dependencies first before executing the role that declared them.

#### **Interviewer:**

What would be a good real world example of when a role needs this kind of declared dependency?

#### **Himanshu:**

- A role configuring an application that requires a common base role to have already run first
- A role depending on another role having already installed a shared prerequisite package
- Any ordering requirement between two roles that a caller should not need to manage manually themselves

#### **Interviewer:**

Why would expressing this dependency within the role's own meta file be better than requiring every caller to manually order their role calls correctly?

#### **Himanshu:**

Because it puts that ordering responsibility inside the role itself where it belongs rather than relying on every single caller remembering to get it right.

A caller simply calling the dependent role automatically gets the correct ordering without needing to know or care about that underlying dependency relationship at all.

#### **Interviewer:**

Does Ansible run a declared meta dependency more than once if multiple roles in the same playbook happen to depend on it?

#### **Himanshu:**

By default yes it can run multiple times unless the dependency is marked to run only once.

Understanding this default behavior matters since a dependency with non idempotent side effects could cause a real problem if it ran more than intended across a playbook.

#### **Interviewer:**

Have you used a meta dependency to correctly express a real ordering requirement between two roles?

#### **Himanshu:**

Yes an application role depended on a common base role having already configured certain foundational settings before it could correctly proceed.

Declaring that dependency in the application role's own meta file meant every caller automatically got correct ordering without needing to remember to call the base role first themselves.

It removed an entire class of potential mistake where someone might have otherwise called the application role directly without realizing it depended on that base role running first.
