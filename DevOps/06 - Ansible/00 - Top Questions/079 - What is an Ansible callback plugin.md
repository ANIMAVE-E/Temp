# What is an Ansible callback plugin

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-an-ansible-callback-plugin

#### **Interviewer:**

What is an Ansible callback plugin?

#### **Himanshu:**

A plugin that hooks into events during a playbook run to customize how output is displayed or where it gets sent.

It lets you change or extend Ansible's default terminal output behavior without touching the actual playbook logic itself.

#### **Interviewer:**

What are some concrete real world examples of what a callback plugin might do?

#### **Himanshu:**

- Sending a structured summary of a run to a chat channel
- Formatting output as JSON for consumption by another tool
- Logging every task's result to an external monitoring system

#### **Interviewer:**

Why would you want to change how Ansible reports its own output rather than just relying on the default terminal display?

#### **Himanshu:**

Because the default terminal display only helps someone actively watching that terminal in real time.

A callback plugin sending structured output somewhere else lets a whole team stay informed about deployment runs without anyone needing to actively watch a terminal session at all.

#### **Interviewer:**

Does using a callback plugin require modifying your existing playbooks in any way?

#### **Himanshu:**

Generally no. Callback plugins are configured at the Ansible configuration level rather than within the playbook itself.

This means you can add or change callback behavior without touching your actual playbook logic at all. A clean separation between output handling and configuration logic.

#### **Interviewer:**

Have you configured a real callback plugin and what visibility improvement did it deliver for your team?

#### **Himanshu:**

Yes we configured a callback plugin sending a structured summary of every playbook run to our team's chat channel automatically.

It improved visibility since the whole team could see deployment activity without anyone needing to actively watch a terminal or ask around about what had happened.

That single configuration change made our deployment activity transparent to the whole team rather than only visible to whoever happened to be the one running it at that moment.
