# What is an Ansible module

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-an-ansible-module

#### **Interviewer:**

What is an Ansible module?

#### **Himanshu:**

A small piece of code that performs one specific action on a target host. Installing a package managing a file or starting a service.

A task calls a module and passes it arguments describing exactly what state that module should achieve.

#### **Interviewer:**

What are some examples of common built in modules and what each one is responsible for?

#### **Himanshu:**

- Apt or yum for managing packages on Linux distributions
- Copy and template for managing files on remote hosts
- Service for managing whether a service is running or stopped
- User for managing user accounts

#### **Interviewer:**

Why does Ansible ship with such a large number of specific modules rather than relying entirely on a small generic command execution module?

#### **Himanshu:**

Because a specific module understands the actual desired state for its domain and can check it before deciding whether any change is even needed.

A generic command execution approach has no such awareness. It would run the same command every time regardless of whether it was necessary.

#### **Interviewer:**

What would happen if no built in module existed for something you needed to automate?

#### **Himanshu:**

You could write a custom module yourself or fall back to the more generic command or shell modules for that specific narrow case.

Custom modules exist for exactly this reason. Extending Ansible's built in coverage to whatever specific need your own environment has.

#### **Interviewer:**

Have you reached for a custom module because no built in one covered your specific need?

#### **Himanshu:**

Yes we needed to interact with an internal API our company built and no existing module covered that specific use case at all.

Writing a small custom module for it let us keep the same clean idempotent task syntax throughout our playbooks rather than falling back to raw shell commands that would have lacked that same reliability.

It took some upfront effort but paid off since every playbook interacting with that internal API could then rely on the same consistent well tested module behavior.
