# What is the difference between a callback plugin and a lookup plugin

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-a-callback-plugin-and-a-lookup-plugin

#### **Interviewer:**

What is the actual difference between a callback plugin and a lookup plugin?

#### **Himanshu:**

A callback plugin changes how Ansible reports output about a run's events.

A lookup plugin fetches data from an external source for use within a playbook. A completely different purpose serving a different point in the workflow.

#### **Interviewer:**

Can you give a concrete example contrasting what each of these two plugin types would be used for?

#### **Himanshu:**

- A callback plugin sending run results to a monitoring dashboard after execution
- A lookup plugin fetching a secret from an external vault before a task uses it
- One operates on output after the fact. The other supplies input before execution

#### **Interviewer:**

Why does Ansible distinguish between these two plugin categories rather than having one unified plugin type?

#### **Himanshu:**

Because they operate at completely different points in a playbook's lifecycle. One before tasks run to supply data. The other after events happen to report them.

Keeping them as distinct categories makes each one's specific purpose and interface clearer for anyone building or using either kind of plugin.

#### **Interviewer:**

Would a real playbook ever use both types of plugins together in the same run?

#### **Himanshu:**

Yes very common. A lookup plugin fetching secrets combined with a callback plugin reporting the run's overall outcome are both operating simultaneously within the exact same playbook run.

They serve completely independent purposes so there is no real conflict or overlap between using both together in the same actual workflow.

#### **Interviewer:**

Have you used both a lookup plugin and a callback plugin together in a real production playbook?

#### **Himanshu:**

Yes a deployment playbook used a lookup plugin to fetch database credentials from our secrets manager at the start of the run while a callback plugin reported the overall deployment outcome to our team's chat channel at the end.

Those two plugin types worked together seamlessly since they operated at different points in the run without ever interfering with each other.

It was a good example of how Ansible's plugin architecture lets you compose different capabilities together without needing to build any custom integration logic between them yourself.
