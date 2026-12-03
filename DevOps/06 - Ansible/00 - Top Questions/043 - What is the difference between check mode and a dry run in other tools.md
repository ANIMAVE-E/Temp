# What is the difference between check mode and a dry run in other tools

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-check-mode-and-a-dry-run-in-other-tools

#### **Interviewer:**

What is the actual difference between Ansible's check mode and a dry run in other tools like Terraform plan?

#### **Himanshu:**

Conceptually similar. Both simulate an operation without making real changes.

The real difference is completeness. Terraform plan can accurately simulate almost every change since it works against a well defined provider API. Ansible check mode's accuracy varies by module.

#### **Interviewer:**

Why does that accuracy vary so much between different Ansible modules?

#### **Himanshu:**

- Modules built around checking well defined desired state can simulate accurately
- Modules like command and shell have no inherent understanding of what a command would do
- This makes their check mode support limited or sometimes entirely unsupported

#### **Interviewer:**

Does this mean you should trust Ansible's check mode less than you would trust a tool like Terraform's plan?

#### **Himanshu:**

Somewhat yes for playbooks that lean heavily on command or shell tasks. For playbooks built mostly from well behaved purpose built modules the accuracy is much closer to Terraform's.

Knowing your own playbook's actual module composition helps you correctly calibrate how much to trust its specific check mode output.

#### **Interviewer:**

Would you recommend supplementing check mode with something else for critical changes rather than trusting it alone?

#### **Himanshu:**

Yes for anything critical. Testing against a real disposable staging environment in addition to reviewing the check mode output adds a much stronger real world confidence layer.

Check mode is a useful first pass filter. It should not be the only safety check for something high stakes.

#### **Interviewer:**

Have you been misled by check mode's limited accuracy for a shell heavy playbook?

#### **Himanshu:**

Yes a playbook relying heavily on shell commands showed a clean check mode run that did not reflect what happened when we ran it for real.

That gap between the simulated and actual outcome was directly traceable to the shell module's limited check mode support for those specific commands.

It reinforced our habit of testing shell heavy playbooks against a real disposable environment rather than trusting check mode alone for anything built substantially around those two specific modules.
