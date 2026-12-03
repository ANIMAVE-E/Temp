# How would you implement error handling similar to try catch finally in Ansible

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-implement-error-handling-similar-to-try-catch-finally-in-ansible

#### **Interviewer:**

How would you implement error handling similar to try catch finally in Ansible?

#### **Himanshu:**

Using a block with its main tasks section as the try. Rescue as the catch. Always as the finally.

Together these three sections give you the same conceptual structure as that classic error handling pattern from more traditional programming languages.

#### **Interviewer:**

Can you walk through a concrete example mapping each section to its actual role in a real playbook?

#### **Himanshu:**

- The main tasks section attempts a risky operation like applying a configuration change
- The rescue section handles rolling that change back if it failed
- The always section releases any lock or resource regardless of what happened

#### **Interviewer:**

Does Ansible's version of this pattern behave identically to try catch finally in every respect?

#### **Himanshu:**

Conceptually very similar though simpler in some ways since Ansible does not have distinct exception types the way many programming languages do.

Any failure in the main section triggers rescue the same way regardless of what specifically caused it. There is no equivalent to catching different exception types differently.

#### **Interviewer:**

Would you recommend using this full block rescue always pattern for every single risky task or only selectively?

#### **Himanshu:**

Selectively for risky operations where a failure would leave something in a problematic state without proper handling.

For simple straightforward tasks adding this full structure would be unnecessary overhead without a corresponding real benefit.

#### **Interviewer:**

Have you built a real playbook using this full pattern and what risky operation did it protect?

#### **Himanshu:**

Yes a block performing a database schema migration used this full pattern. The main section applied the migration. Rescue reverted it if anything failed partway through. Always released a coordination lock regardless of the outcome.

That structure meant a failed migration never left the database in a broken intermediate state and never left the coordination lock stuck blocking future attempts either.

Building that resilience directly into the playbook's own structure gave us real confidence to run risky migrations without needing someone standing by ready to manually intervene if something went wrong.
