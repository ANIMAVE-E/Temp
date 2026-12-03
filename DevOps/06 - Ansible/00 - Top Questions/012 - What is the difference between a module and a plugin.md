# What is the difference between a module and a plugin

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-a-module-and-a-plugin

#### **Interviewer:**

What is the actual difference between a module and a plugin in Ansible?

#### **Himanshu:**

A module performs a specific action against a target host as part of a task.

A plugin extends Ansible's own core behavior. Things like how it connects to hosts formats output or looks up external data.

#### **Interviewer:**

What are the actual different categories of plugins Ansible supports?

#### **Himanshu:**

- Connection plugins controlling how Ansible reaches a target host
- Callback plugins controlling how output is displayed or logged
- Lookup plugins fetching data from an external source for use within a playbook
- Filter plugins transforming data within Jinja2 expressions

#### **Interviewer:**

Why does this distinction between modules and plugins matter for understanding Ansible's own architecture?

#### **Himanshu:**

Because modules and plugins operate at different layers. Modules do the actual work on target hosts. Plugins shape how Ansible itself behaves around that work.

Understanding that separation helps when you need to extend Ansible. Knowing whether you need a new module or a new plugin for what you are trying to achieve.

#### **Interviewer:**

Can you give a concrete example of a real situation where you would reach for a plugin rather than a module?

#### **Himanshu:**

Wanting Ansible's own output sent to a custom logging system would call for a callback plugin rather than a module since it is about output behavior. Not an action on a target host.

A module simply would not be the right tool for that kind of need since it is fundamentally about changing how Ansible itself reports what happened. Not about performing an action on any specific host.

#### **Interviewer:**

Have you used a plugin to change how Ansible itself behaved for a real workflow need?

#### **Himanshu:**

Yes we used a callback plugin to send structured playbook run summaries directly to our team's chat channel rather than only appearing in the raw console output.

It improved visibility into deployment runs for the whole team without anyone needing to actively watch a terminal during every single deployment.

That plugin based extension point was exactly the right mechanism for that need since it was about Ansible's own reporting behavior rather than any specific action on a target host.
