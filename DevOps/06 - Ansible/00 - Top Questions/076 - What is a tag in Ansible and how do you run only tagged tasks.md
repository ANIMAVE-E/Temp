# What is a tag in Ansible and how do you run only tagged tasks

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-tag-in-ansible-and-how-do-you-run-only-tagged-tasks

#### **Interviewer:**

What is a tag in Ansible and how would you run only tasks matching a specific tag?

#### **Himanshu:**

A label you attach to a task play or role letting you selectively run or skip just the portions matching that label.

Running the playbook with the tags flag naming a specific tag runs only the tasks carrying that exact tag rather than the entire playbook.

#### **Interviewer:**

What are some concrete real world reasons a team would reach for tags?

#### **Himanshu:**

- Running just the configuration portion of a playbook without also running a slower provisioning section
- Testing one specific piece of logic in isolation without running the entire playbook
- Skipping a optional section that is not relevant for a particular run

#### **Interviewer:**

Can a single task carry more than one tag at once?

#### **Himanshu:**

Yes a task can have multiple tags attached simultaneously. Making it match any run that specifies any one of those tags.

This flexibility lets you organize tags around multiple useful groupings without needing to pick just one single category per task.

#### **Interviewer:**

Would you recommend tagging every single task defensively just in case someone might want to run it selectively someday?

#### **Himanshu:**

Not universally. Tagging everything defensively adds clutter without corresponding real benefit for tasks nobody needs to run in isolation.

Tagging deliberately around meaningful groupings that reflect real actual use cases keeps your tagging scheme useful rather than just noisy overhead.

#### **Interviewer:**

Have you used tags to solve a real workflow need where running the entire playbook would have been wasteful?

#### **Himanshu:**

Yes a playbook combined a slow initial provisioning section with a much faster ongoing configuration section that needed to run far more frequently.

Tagging the configuration section separately let us run just that fast portion repeatedly during active development without needing to wait through the slower provisioning section every single time.

That tag based separation sped up our iteration loop significantly during periods of active development on that specific configuration logic.
