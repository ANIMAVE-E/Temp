# What is ansible-lint and what kinds of issues does it catch

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-ansible-lint-and-what-kinds-of-issues-does-it-catch

#### **Interviewer:**

What is ansible-lint and what kinds of issues does it catch?

#### **Himanshu:**

A static analysis tool specifically built for Ansible content that checks playbooks and roles against a broad set of established rules.

It catches everything from simple style inconsistencies to risky patterns that could cause real problems during an actual run.

#### **Interviewer:**

What are the actual different severity levels of issues ansible-lint typically distinguishes between?

#### **Himanshu:**

- Errors representing something likely to break or behave incorrectly
- Warnings representing a deviation from recommended best practice without necessarily breaking anything
- Style suggestions that are more about consistency and readability

#### **Interviewer:**

Why does distinguishing between these severity levels matter for how a team responds to ansible-lint output?

#### **Himanshu:**

Because treating every single warning with the same urgency as a error would waste real effort chasing issues that do not matter much.

Configuring your CI pipeline to fail only on real errors while just surfacing lower severity warnings for awareness keeps the tool's output useful rather than overwhelming.

#### **Interviewer:**

Can ansible-lint's own rule set be customized to match a specific team's own conventions?

#### **Himanshu:**

Yes through its own configuration file you can disable specific rules or adjust their severity to match what your team cares about.

This flexibility means you are not forced to accept every single default opinion the tool ships with if some do not fit your team's actual established conventions.

#### **Interviewer:**

Have you customized ansible-lint's rule set for a real team and what did you change?

#### **Himanshu:**

Yes we disabled a specific rule about task naming conventions that conflicted with our own team's already established and reasonable naming style.

Keeping every other default rule active while customizing that one specific conflict meant ansible-lint's output stayed useful rather than constantly flagging something we had already deliberately decided to do differently.

That small customization made the tool feel like it was working with our team's conventions rather than fighting against them unnecessarily.
