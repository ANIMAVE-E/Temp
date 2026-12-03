# When would you use an ad-hoc Ansible command instead of writing a playbook

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-when-would-you-use-an-ad-hoc-ansible-command-instead-of-writing-a-playbook

#### **Interviewer:**

When would you reach for an ad hoc Ansible command rather than writing a proper playbook?

#### **Himanshu:**

For a quick one off check or action that you do not expect to need to repeat or share with anyone else.

Things like a quick connectivity test or checking a service's current status across a group of hosts fit this well.

#### **Interviewer:**

What are some concrete real world examples of exactly when an ad hoc command is the right tool for the job?

#### **Himanshu:**

- Confirming SSH connectivity to a newly provisioned host before writing anything more elaborate
- Quickly checking whether a specific service is running during an active incident
- Testing a specific module's behavior in isolation before committing it to a real playbook

#### **Interviewer:**

Why would reaching for a full playbook instead feel like overkill for these specific kinds of needs?

#### **Himanshu:**

Because writing and saving a playbook file for something meant to be run exactly once adds real unnecessary overhead without any corresponding real benefit.

The whole point of an ad hoc command is skipping that structure for something that truly does not need it.

#### **Interviewer:**

Is there ever a risk of relying too heavily on ad hoc commands rather than eventually formalizing repeated actions into playbooks?

#### **Himanshu:**

Yes. If the same ad hoc command keeps getting run repeatedly that is a real signal it deserves to become a proper reviewable version controlled playbook instead.

Treating every single action as disposable even when it is repeated regularly means losing the real benefits that a properly structured playbook would have provided.

#### **Interviewer:**

Have you used an ad hoc command during a real incident where writing a full playbook would have wasted valuable time?

#### **Himanshu:**

Yes during an active incident I needed to quickly confirm whether a specific service was running across our entire fleet within seconds.

A single ad hoc command with the service module gave me that answer immediately. Writing a full playbook for that one off urgent check would have wasted real time during a moment when speed mattered most.

That kind of quick targeted ad hoc usage during time sensitive situations is honestly one of the most practically valuable everyday applications of the plain ansible command.
