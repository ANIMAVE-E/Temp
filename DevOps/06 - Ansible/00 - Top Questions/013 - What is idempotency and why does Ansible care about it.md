# What is idempotency and why does Ansible care about it

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-idempotency-and-why-does-ansible-care-about-it

#### **Interviewer:**

What is idempotency and why does Ansible care about it so much?

#### **Himanshu:**

The property where running the same operation multiple times produces the exact same end result as running it once.

Ansible cares because playbooks are meant to be run repeatedly and safely. Idempotency is what makes that repeated running safe rather than risky.

#### **Interviewer:**

What would go wrong if a task were not idempotent and you ran the same playbook twice?

#### **Himanshu:**

- A non idempotent task could create a duplicate resource on a second run
- It could apply a change that was only ever meant to happen once
- It could report a change every single run even when nothing needed to change

#### **Interviewer:**

How do most built in Ansible modules achieve this idempotent behavior under the hood?

#### **Himanshu:**

By checking the current state on the target host before deciding whether any change is needed at all.

If the desired state already matches reality the module reports no change rather than blindly reapplying the same action regardless.

#### **Interviewer:**

Why does that no change reporting matter beyond just correctness?

#### **Himanshu:**

Because it gives you an accurate signal of what a run did. A playbook reporting zero changes confirms your infrastructure already matches the desired state.

Without that accurate signal you would have no reliable way to distinguish a uneventful run from one that quietly reapplied every single change unnecessarily.

#### **Interviewer:**

Have you relied on idempotency to safely rerun a playbook after an interrupted run?

#### **Himanshu:**

Yes a playbook run was interrupted partway through by a network blip and we simply reran it from the start without worrying about duplicating anything already completed.

Every task that had already succeeded correctly reported no change on the second run while only the incomplete tasks did any real work.

That confidence to simply rerun a playbook without careful manual reasoning about exactly where it had stopped is one of the most valuable practical benefits idempotency provides.
