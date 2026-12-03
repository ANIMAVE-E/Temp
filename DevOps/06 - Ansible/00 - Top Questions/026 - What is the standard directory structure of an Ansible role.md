# What is the standard directory structure of an Ansible role

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-standard-directory-structure-of-an-ansible-role

#### **Interviewer:**

What is the actual standard directory structure of an Ansible role?

#### **Himanshu:**

A predictable set of subdirectories including tasks handlers templates files vars defaults and meta.

Each subdirectory has a specific well defined purpose and Ansible automatically knows to look in the right place for each kind of content.

#### **Interviewer:**

What does each of these standard subdirectories hold?

#### **Himanshu:**

- Tasks holds the actual list of tasks the role performs
- Handlers holds handlers that tasks within the role can notify
- Templates and files hold static and templated content the role deploys
- Defaults and vars hold the role's own variable definitions at different precedence levels

#### **Interviewer:**

Why does Ansible distinguish between the defaults and vars directories for variables rather than having just one?

#### **Himanshu:**

Because they carry different precedence. Defaults sit at the lowest precedence meant to be easily overridden by anything calling the role.

Vars sit at a much higher precedence meant to hold values the role itself relies on internally that should not be casually overridden by a caller.

#### **Interviewer:**

What is the actual practical consequence of putting something in vars that should really have been in defaults?

#### **Himanshu:**

A caller trying to override that value through a normal group or host variable would find their override silently losing to the role's own higher precedence vars definition.

This is a common source of confusion for someone newer to roles. Understanding that precedence distinction upfront avoids a lot of head scratching later.

#### **Interviewer:**

Have you run into this exact defaults versus vars confusion in a real role you were working with?

#### **Himanshu:**

Yes a role had an important setting defined in vars rather than defaults and a caller's attempt to override it through group_vars silently had no effect at all.

Understanding the actual precedence difference explained exactly why that override was not taking effect and moving that specific value to defaults fixed it immediately.

It became a good teaching example for why understanding this specific structural distinction matters rather than just following the standard directory layout blindly without understanding why it exists.
