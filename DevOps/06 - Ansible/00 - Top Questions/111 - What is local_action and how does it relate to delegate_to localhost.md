# What is local_action and how does it relate to delegate_to localhost

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-local-action-and-how-does-it-relate-to-delegate-to-localhost

#### **Interviewer:**

What is local_action and how does it relate to delegate_to localhost?

#### **Himanshu:**

An older shorthand syntax for running a task on the control node. Functionally equivalent to delegate_to set to localhost.

Modern Ansible style guides generally recommend the explicit delegate_to localhost form as clearer and more consistent with how delegation is expressed elsewhere.

#### **Interviewer:**

Why would delegate_to localhost be considered clearer than the older local_action shorthand?

#### **Himanshu:**

- It uses the exact same delegate_to keyword already familiar from delegating to any other host
- Local_action is a separate special case syntax that does not generalize the same way
- Consistency across your playbook's syntax helps readability for anyone maintaining it

#### **Interviewer:**

Does existing code using local_action need to be urgently migrated to the newer form?

#### **Himanshu:**

Not urgently. It still works and is not deprecated in a way that breaks anything.

For new code delegate_to localhost is the clearly recommended choice. Existing local_action usage can reasonably be left alone unless you are already touching that specific task anyway.

#### **Interviewer:**

Would you recommend a cleanup pass specifically to migrate existing local_action usage for consistency?

#### **Himanshu:**

Only as a low priority cleanup rather than something urgent. The functional behavior is identical so there is no real correctness risk in leaving it as is.

If you happen to already be touching that specific task for another reason updating it to the more modern form is a reasonable small improvement to make along the way.

#### **Interviewer:**

Have you encountered local_action in an older codebase and decided whether to migrate it?

#### **Himanshu:**

Yes an older playbook still used local_action in several places and we decided not to prioritize a dedicated migration pass since it was functioning correctly and posed no risk.

Whenever we happened to touch one of those specific tasks for an unrelated change we updated it to delegate_to localhost as a small incidental improvement rather than leaving it inconsistent.

Over time that gradual incidental cleanup meant most of the codebase naturally converged on the more modern consistent syntax without ever needing a dedicated disruptive migration effort.
