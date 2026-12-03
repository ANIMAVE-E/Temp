# How would you handle a playbook that needs to run tasks in a specific host order

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-handle-a-playbook-that-needs-to-run-tasks-in-a-specific-host-order

#### **Interviewer:**

How would you handle a playbook that needs to run tasks against hosts in a specific order rather than all at once?

#### **Himanshu:**

Using order settings on the play or structuring separate plays each targeting a specific subset in the sequence you need.

For simple ordering needs even just listing hosts in your inventory in the desired sequence combined with the linear strategy handles most cases correctly.

#### **Interviewer:**

What are the actual different ordering options Ansible provides for controlling exactly how hosts are processed within a play?

#### **Himanshu:**

- The default inventory order following exactly how hosts are listed
- Sorted order processing hosts alphabetically regardless of inventory listing order
- Reverse sorted order for the opposite alphabetical sequence
- Random order for cases where a randomized sequence is desired

#### **Interviewer:**

Why would a team need something more sophisticated than simple ordering for a complex host sequencing requirement?

#### **Himanshu:**

Because some requirements involve dependencies between specific hosts rather than just needing them processed in some general sequence.

Something like needing one specific host to complete entirely before a different specific host even starts requires separate plays rather than relying purely on ordering settings alone.

#### **Interviewer:**

How would you structure separate plays to express that kind of host to host dependency?

#### **Himanshu:**

Defining one play targeting the prerequisite host that must complete first followed by a separate play targeting the dependent hosts.

Since plays within a playbook run sequentially this structure naturally guarantees the correct ordering without needing anything more elaborate.

#### **Interviewer:**

Have you structured a real playbook using separate plays to enforce a host to host dependency?

#### **Himanshu:**

Yes a database primary needed to be fully configured before any replica hosts could correctly join the cluster.

Structuring that as one play targeting just the primary followed by a second play targeting the replicas guaranteed the primary was ready before any replica ever attempted to join.

That simple sequential play structure was enough to express that real dependency without needing any more elaborate cross host coordination mechanism.
