# What is a lookup plugin used for in Ansible

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-lookup-plugin-used-for-in-ansible

#### **Interviewer:**

What is a lookup plugin used for in Ansible?

#### **Himanshu:**

Fetching data from an external source at run time for use directly within a playbook.

Things like reading a file's contents querying an environment variable or fetching a secret from an external system all go through lookup plugins.

#### **Interviewer:**

What are some concrete built in lookup plugins that ship with Ansible by default?

#### **Himanshu:**

- File for reading the contents of a local file
- Env for reading an environment variable
- Template for rendering a Jinja2 template and returning the result
- Password for generating or retrieving a stored password

#### **Interviewer:**

Why does Ansible need a separate lookup plugin concept rather than just letting you reference external data directly through a variable?

#### **Himanshu:**

Because a lookup fetches something dynamically at run time from outside your existing configuration. Not something already sitting in a defined variable.

It bridges the gap between your playbook's own internal variables and external systems or resources that live outside your configuration entirely.

#### **Interviewer:**

Can a custom lookup plugin be written for a internal or proprietary system your organization uses?

#### **Himanshu:**

Yes. Writing a custom lookup plugin lets you integrate any internal system into your playbooks the exact same clean way built in lookups work.

This is a common path for organizations with proprietary internal tooling that no built in lookup plugin could ever be expected to cover.

#### **Interviewer:**

Have you written or used a custom lookup plugin for a internal system?

#### **Himanshu:**

Yes we wrote a custom lookup plugin that fetched configuration values from an internal service our company built for centralized configuration management.

It let our playbooks reference that internal configuration the exact same clean way they would reference any built in lookup. Rather than needing some separate awkward integration mechanism.

That custom plugin became a standard part of how every team at our company wrote Ansible playbooks that needed access to centrally managed configuration values.
