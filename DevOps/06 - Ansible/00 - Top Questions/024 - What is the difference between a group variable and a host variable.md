# What is the difference between a group variable and a host variable

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-a-group-variable-and-a-host-variable

#### **Interviewer:**

What is the actual difference between a group variable and a host variable?

#### **Himanshu:**

A group variable applies to every host within that specific group at once.

A host variable applies to just one specific individual host. Overriding any group level value for that host alone.

#### **Interviewer:**

What would be a good real world example of when a host variable is necessary rather than a group variable?

#### **Himanshu:**

- A specific host needing a unique IP address that no other host in its group shares
- One particular server needing a different resource allocation than the rest of its group
- A exceptional configuration override for just one specific machine

#### **Interviewer:**

If a host belongs to a group and both the group and the host itself define the same variable which one wins?

#### **Himanshu:**

Host variables take precedence over group variables in Ansible's variable precedence order.

This makes sense conceptually. A more specific override for one particular host should reasonably win over a broader group level default.

#### **Interviewer:**

Would you recommend relying heavily on host variables or keeping their usage minimal?

#### **Himanshu:**

Minimal for the most part. Excessive host level overrides can make an inventory harder to reason about since the group structure no longer fully predicts each host's actual behavior.

Reaching for host variables specifically for exceptions rather than routine configuration keeps that group based mental model still largely reliable.

#### **Interviewer:**

Have you seen a real inventory where excessive host variable usage became a maintenance problem?

#### **Himanshu:**

Yes an inventory had accumulated so many individual host level overrides over time that understanding any single host's actual effective configuration required checking a long scattered list of exceptions.

We eventually consolidated many of those common overrides back into properly scoped subgroups instead. Restoring a much clearer relationship between group membership and actual host behavior.

That cleanup made the inventory dramatically easier to reason about for anyone who had not been involved in accumulating all those individual exceptions over time.
