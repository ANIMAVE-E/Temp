# What is the difference between the linear and free strategies

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-the-linear-and-free-strategies

#### **Interviewer:**

What is the actual difference between the linear and free strategies?

#### **Himanshu:**

Linear keeps every host synchronized. Every host completes a given task before any host proceeds to the next one.

Free lets each host proceed through the play's tasks independently as fast as it can. Without waiting for other hosts to catch up.

#### **Interviewer:**

What are the actual practical tradeoffs between choosing linear versus free for a real play?

#### **Himanshu:**

- Linear gives predictable synchronized ordering that is easier to reason about
- Free can finish faster when hosts have meaningfully different performance
- Free loses the guarantee that all hosts are at the exact same task at any given moment

#### **Interviewer:**

Why would that loss of synchronized ordering matter for correctness in some playbooks?

#### **Himanshu:**

Because some playbooks depend on every host reaching a certain point before any host proceeds further. Something like a coordinated cutover step.

The free strategy would break that kind of coordination assumption since hosts no longer stay in lockstep with each other.

#### **Interviewer:**

How would you decide whether a specific play is safe to switch to the free strategy?

#### **Himanshu:**

Checking whether any task within that play depends on every host being at the same point in execution at the same time.

If no such dependency exists free is generally safe. If cross host coordination is needed anywhere in that play linear remains the safer and correct choice.

#### **Interviewer:**

Have you evaluated a real play for this kind of hidden cross host coordination dependency before considering switching its strategy?

#### **Himanshu:**

Yes before switching a play to the free strategy we carefully reviewed every task to confirm none of them depended on hosts staying synchronized with each other.

Finding no such dependency gave us confidence the switch was safe rather than something that could introduce a subtle race condition between hosts.

That careful review process became a standard step whenever considering the free strategy for any play. Not something to apply casually without first confirming it was safe for that specific play's actual logic.
