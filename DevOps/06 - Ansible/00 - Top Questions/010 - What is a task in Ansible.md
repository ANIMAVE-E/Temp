# What is a task in Ansible

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-task-in-ansible

#### **Interviewer:**

What is a task in Ansible?

#### **Himanshu:**

A single unit of work within a play. Calling a specific module with the arguments needed to perform that action.

A play is just an ordered list of these tasks executed against its targeted hosts.

#### **Interviewer:**

What does a basic task look like structurally in a playbook?

#### **Himanshu:**

- A name describing what the task does
- The specific module being called such as one for installing a package
- Arguments configuring exactly how that module should behave

#### **Interviewer:**

Why does giving every task a clear descriptive name matter beyond just documentation?

#### **Himanshu:**

Because that name shows up directly in the output when the playbook runs. Making it immediately clear which task succeeded or failed.

A task without a clear name just shows the raw module call in output. Harder to quickly understand at a glance during a real run.

#### **Interviewer:**

Do tasks within a play run in the exact order they are written or can Ansible reorder them?

#### **Himanshu:**

They run in the exact order written. Ansible does not reorder tasks within a play on its own.

That predictable ordering is important since many real configuration sequences depend on earlier steps completing before later ones can correctly run.

#### **Interviewer:**

Have you relied on that strict task ordering to solve a real sequencing requirement?

#### **Himanshu:**

Yes a playbook needed to install a package before configuring its settings file and only then start its service.

Writing those as sequential tasks in exactly that order guaranteed each step happened after its actual prerequisite was already in place. Without needing any separate explicit dependency mechanism at all.

That simple straightforward ordering behavior is one of the things that makes Ansible playbooks easy to reason about even for someone newer to the tool.
