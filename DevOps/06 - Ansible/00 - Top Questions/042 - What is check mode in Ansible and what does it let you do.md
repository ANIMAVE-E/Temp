# What is check mode in Ansible and what does it let you do

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-check-mode-in-ansible-and-what-does-it-let-you-do

#### **Interviewer:**

What is check mode in Ansible and what does it let you do?

#### **Himanshu:**

A mode that runs a playbook without making any real changes. Simulating what would happen and reporting it instead.

It lets you preview a playbook's effect before committing to running it for real against your infrastructure.

#### **Interviewer:**

What kind of information does check mode give you that helps decide whether a playbook is safe to run for real?

#### **Himanshu:**

- Which tasks would report a change if run
- Which tasks would report no change since the state already matches
- Any task that would fail even in this simulated mode

#### **Interviewer:**

Does every single module support check mode fully or are there limitations?

#### **Himanshu:**

Not every module supports it perfectly. Some cannot accurately simulate their effect without performing the real action.

Command and shell modules in particular have limited check mode support since they have no inherent awareness of what the command would do without executing it.

#### **Interviewer:**

Why does that limitation for command and shell modules matter for how much you can trust a check mode run?

#### **Himanshu:**

Because a playbook heavily relying on those two modules would give a incomplete or misleading check mode preview.

Understanding which modules your playbook uses and how well each one supports check mode is important for correctly interpreting what that preview is telling you.

#### **Interviewer:**

Have you relied on check mode to catch a real unexpected change before it happened for real?

#### **Himanshu:**

Yes running a playbook in check mode before a real production deployment showed a task proposing an unexpected change we had not intended.

Catching that during the check mode preview let us fix the underlying issue before ever running the playbook for real against production. Avoiding what could have been a real unintended disruption.

It became a standard step in our deployment process to always run check mode first for anything touching critical infrastructure.
