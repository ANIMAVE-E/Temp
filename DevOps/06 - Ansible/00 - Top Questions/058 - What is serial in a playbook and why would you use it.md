# What is serial in a playbook and why would you use it

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-serial-in-a-playbook-and-why-would-you-use-it

#### **Interviewer:**

What is serial in a playbook and why would you use it?

#### **Himanshu:**

A play level setting that controls how many hosts are processed at once rather than running against every targeted host simultaneously.

You would use it to roll out a change gradually across a fleet rather than applying it to everything all at once.

#### **Interviewer:**

What would go wrong if a risky change were applied to every host at once without any serial control at all?

#### **Himanshu:**

- A subtle bug in that change would affect the entire fleet simultaneously
- There would be no opportunity to catch a problem before it spread everywhere
- This is the same class of risk a canary deployment strategy elsewhere is designed to avoid

#### **Interviewer:**

How would you configure serial to process hosts in manageable batches rather than either all at once or strictly one at a time?

#### **Himanshu:**

Setting serial to a specific number or percentage of the total targeted hosts rather than leaving it at its default of processing everything simultaneously.

A percentage based value scales naturally as your fleet grows without needing to manually adjust a fixed number every time your host count changes.

#### **Interviewer:**

Does serial let you stop a rollout partway through if something goes wrong on an earlier batch?

#### **Himanshu:**

Yes combined with proper failure handling a bad batch can halt the rest of the rollout from proceeding to subsequent batches.

That built in stop on failure behavior is exactly what makes serial useful as a safety mechanism. Not just a way to pace out the actual work being done.

#### **Interviewer:**

Have you used serial to catch a real problem before it spread across your entire fleet?

#### **Himanshu:**

Yes a configuration change applied with serial set to a small batch size revealed an unexpected issue on the very first batch it was applied to.

Because the rollout was serialized the remaining hosts never received that broken change at all. It automatically halted once the first batch's failure was detected.

That single catch alone was worth every bit of the small extra time serial added to the overall rollout compared to applying it everywhere all at once.
