# What is the difference between gathering facts automatically and using setup module explicitly

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-gathering-facts-automatically-and-using-setup-module-explicitly

#### **Interviewer:**

What is the actual difference between Ansible's automatic fact gathering and explicitly using the setup module?

#### **Himanshu:**

Automatic gathering happens transparently at the start of a play without you writing anything for it yourself.

Explicitly calling the setup module lets you trigger fact gathering on demand at any point or with specific filtering options you control.

#### **Interviewer:**

Why would you want that explicit control rather than just relying on the automatic behavior every time?

#### **Himanshu:**

- Filtering to gather only a specific subset of facts rather than everything
- Re gathering facts partway through a play after something changed
- Gathering facts for a host that had gathering disabled at the play level for performance reasons

#### **Interviewer:**

What does that filtering to a specific subset of facts look like in practice and why would it matter?

#### **Himanshu:**

The setup module accepts a filter argument letting you request just facts matching a specific pattern rather than the entire full set.

This matters for performance on a host where gathering the complete fact set is slow but you only need one or two specific pieces of information.

#### **Interviewer:**

Does explicitly calling setup this way replace the facts already gathered automatically or add to them?

#### **Himanshu:**

It refreshes and merges with whatever facts were already gathered. Not a separate isolated collection disconnected from the automatic ones.

This means you can rely on the same fact variables throughout your play regardless of whether they came from the automatic gathering or an explicit setup call.

#### **Interviewer:**

Have you used explicit setup module calls with filtering for a real performance sensitive scenario?

#### **Himanshu:**

Yes for a very large inventory where full fact gathering was measurably slowing down our overall run time we disabled automatic gathering and used a filtered setup call for just the handful of facts our playbook needed.

That change meaningfully sped up our overall run time across hundreds of hosts since we were no longer collecting and transferring a large amount of fact data we never used at all.

It was a good example of a worthwhile performance optimization once we understood exactly which facts our playbooks depended on versus which were simply being collected by default.
