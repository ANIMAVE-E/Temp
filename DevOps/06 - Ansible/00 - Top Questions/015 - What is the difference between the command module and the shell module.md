# What is the difference between the command module and the shell module

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-the-command-module-and-the-shell-module

#### **Interviewer:**

What is the actual difference between the command module and the shell module?

#### **Himanshu:**

The command module runs a command directly without invoking a shell. No pipes redirects or shell variables are supported.

The shell module runs the command through an actual shell. Supporting pipes redirects and shell specific syntax.

#### **Interviewer:**

Why does that lack of shell involvement in the command module matter for safety?

#### **Himanshu:**

- Without a shell interpreting the command there is no risk of shell injection through unexpected input
- It avoids depending on whatever shell happens to be configured as default on the target host
- This makes command more predictable and safer than shell for simple command execution

#### **Interviewer:**

Given that safety advantage why would anyone still reach for the shell module at all?

#### **Himanshu:**

Because some tasks require shell specific features like piping one command's output into another or using shell variable expansion.

The command module simply cannot express those patterns since it deliberately does not invoke a shell interpreter at all.

#### **Interviewer:**

What would you recommend as a default choice between these two when either one could technically work?

#### **Himanshu:**

Reaching for command by default and only falling back to shell when you need a shell specific feature it requires.

That default bias toward the safer option is a reasonable habit even if the actual security difference is small for any specific given task.

#### **Interviewer:**

Have you had to choose between these two for a real task and what made the difference matter?

#### **Himanshu:**

Yes a task needed to pipe the output of one command into grep to filter it which required the shell module since command alone cannot express a pipe at all.

For most other simpler tasks though we defaulted to command since it did not need any shell specific feature and kept things a bit more predictable and safer overall.

That habit of defaulting to the safer option unless needed became a small but consistent part of how we wrote playbooks across the team.
