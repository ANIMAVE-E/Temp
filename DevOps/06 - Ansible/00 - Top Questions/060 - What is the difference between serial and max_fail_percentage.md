# What is the difference between serial and max_fail_percentage

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-serial-and-max-fail-percentage

#### **Interviewer:**

What is the actual difference between serial and max_fail_percentage?

#### **Himanshu:**

Serial controls how many hosts are processed at once in each batch.

Max_fail_percentage controls how many of those hosts are allowed to fail before the entire play is halted entirely.

#### **Interviewer:**

Why would you need max_fail_percentage in addition to serial rather than relying on serial's batching alone?

#### **Himanshu:**

- By default Ansible only halts a play once one hundred percent of the hosts in a batch fail
- Without max_fail_percentage a batch could have most hosts fail and still technically continue
- This setting lets you define a more conservative failure threshold before halting

#### **Interviewer:**

Can you give a concrete example showing how these two settings would work together?

#### **Himanshu:**

With serial at ten hosts per batch and max_fail_percentage at twenty percent the play would halt if more than two of those ten hosts in a batch failed.

Without that explicit threshold the default behavior would only halt if every single host in that batch failed. A much more permissive and riskier default.

#### **Interviewer:**

Why does Ansible's default behavior lean toward that more permissive threshold rather than halting on any single failure?

#### **Himanshu:**

Because a single unrelated transient failure on one host should not necessarily halt an otherwise healthy rollout across the rest of the fleet.

Max_fail_percentage lets you deliberately tune that tolerance to match how much risk you are willing to accept for a specific rollout.

#### **Interviewer:**

Have you tuned max_fail_percentage for a real rollout and what threshold did you settle on?

#### **Himanshu:**

Yes for a critical production rollout we set max_fail_percentage quite conservatively at ten percent to halt quickly at the first sign of a widespread problem.

For a less critical internal tool we left it closer to the more permissive default since an isolated transient failure there was not worth halting the entire rollout over.

That deliberate tuning based on actual criticality rather than using one blanket setting everywhere reflected how much real risk each specific rollout could tolerate.
