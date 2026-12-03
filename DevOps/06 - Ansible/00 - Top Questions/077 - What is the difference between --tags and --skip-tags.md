# What is the difference between --tags and --skip-tags

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-tags-and-skip-tags

#### **Interviewer:**

What is the actual difference between the tags flag and the skip-tags flag?

#### **Himanshu:**

Tags runs only the tasks matching the specified tag. Skip-tags runs everything except the tasks matching that specified tag.

They are inverse operations of each other. One is an inclusive filter. The other is an exclusive one.

#### **Interviewer:**

When would you reach for skip-tags rather than just using tags to include everything you want?

#### **Himanshu:**

- When most of the playbook is relevant except for one specific section
- It is easier to exclude one tagged section than to list every other tag you want included
- This is useful when the excluded portion is slow or not relevant for a specific run

#### **Interviewer:**

Can you combine tags and skip-tags together in the same run?

#### **Himanshu:**

Yes though it requires careful thought about exactly how the two filters interact together.

Combining them without understanding that interaction can produce a confusing result that does not match what you intended to run.

#### **Interviewer:**

Would you recommend keeping tag usage simple rather than combining many filters together in complex ways?

#### **Himanshu:**

Yes. A simple clear tagging scheme with straightforward filtering is far easier to reason about than a complex combination of many overlapping tags and filters.

Overly clever tag combinations tend to become confusing for anyone other than the person who originally set them up that specific way.

#### **Interviewer:**

Have you used skip-tags to solve a real workflow need where excluding was simpler than including?

#### **Himanshu:**

Yes a playbook had one slow provisioning section we wanted to skip during routine configuration updates while running everything else normally.

Using skip-tags against just that one specific slow section was simpler than trying to explicitly list every other tag we wanted included instead.

It was exactly the kind of situation where exclusion was the clearer more maintainable approach compared to trying to enumerate everything we did want to include.
