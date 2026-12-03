# What happens to the rest of a play if a task fails on one host

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-happens-to-the-rest-of-a-play-if-a-task-fails-on-one-host

#### **Interviewer:**

What happens to the rest of a play if a task fails on one specific host?

#### **Himanshu:**

That specific host is removed from the rest of the play. Other hosts continue processing normally.

The overall play run still reports a failure at the end but healthy hosts are not blocked from completing their own remaining tasks.

#### **Interviewer:**

Why does Ansible default to this per host failure isolation rather than halting the entire play the moment any single host fails?

#### **Himanshu:**

- One host's problem should not necessarily block progress for every other unaffected host
- This default behavior matches most people's intuitive expectation
- It avoids one bad host from blocking an otherwise successful run across your whole fleet

#### **Interviewer:**

Does that failed host get skipped for the remainder of that entire play or just that one specific failed task?

#### **Himanshu:**

It is removed from the rest of that entire play. Not just the one task that failed.

Any tasks after that failure point in the play simply do not run at all against that specific failed host anymore for the remainder of that run.

#### **Interviewer:**

How would you control this default behavior if you wanted an entire play to halt on any single host failure?

#### **Himanshu:**

The any_errors_fatal setting changes this default. Making a failure on any single host halt the entire play immediately for every host. Not just remove that one specific host.

This is useful for situations where partial completion across only some hosts would be worse than stopping everything entirely.

#### **Interviewer:**

Have you used any_errors_fatal for a real situation where partial completion would have been worse than stopping entirely?

#### **Himanshu:**

Yes for a coordinated database migration where partial completion across only some replicas would have left our cluster in a inconsistent and potentially dangerous state.

Setting any_errors_fatal meant any single failure immediately halted the entire migration across every host rather than risking some replicas ending up migrated while others were left behind.

That was exactly the kind of scenario where the default per host isolation behavior would have been the wrong choice rather than the safer one.
