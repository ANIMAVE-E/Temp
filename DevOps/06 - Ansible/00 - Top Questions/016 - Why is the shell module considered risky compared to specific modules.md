# Why is the shell module considered risky compared to specific modules

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-why-is-the-shell-module-considered-risky-compared-to-specific-modules

#### **Interviewer:**

Why is the shell module considered risky compared to a specific purpose built module?

#### **Himanshu:**

Because it has no built in idempotency and no awareness of desired state. It just executes whatever command you give it every single time.

A purpose built module like package or service understands what it is trying to achieve. Shell has no such understanding at all.

#### **Interviewer:**

What are the actual concrete risks that come from that lack of idempotency and state awareness?

#### **Himanshu:**

- Running the same shell command twice could cause unintended duplicate effects
- It always reports as changed by default even when nothing needed to happen
- It can also introduce shell injection risk if input is not carefully sanitized

#### **Interviewer:**

Why would using shell purely out of convenience rather than necessity be a real problem over time?

#### **Himanshu:**

Because a playbook full of shell commands loses the reliability and clear reporting that using proper purpose built modules would have provided.

It becomes harder to trust what a playbook run did or did not change when most of its logic is opaque shell commands rather than well understood modules.

#### **Interviewer:**

What would you recommend as a review practice for catching unnecessary shell module usage in a real codebase?

#### **Himanshu:**

Using ansible-lint which flags shell and command usage where a purpose built module would have been the more appropriate choice.

Treating that specific lint warning seriously during code review rather than dismissing it as a minor style preference helps keep shell usage limited to cases where it is necessary.

#### **Interviewer:**

Have you caught and fixed real unnecessary shell usage through this kind of review practice?

#### **Himanshu:**

Yes ansible-lint flagged a shell task installing a package with apt-get directly when the proper apt module would have handled it far more reliably.

Replacing that shell command with the actual apt module gave us proper idempotency and clean change reporting that the raw shell command had never provided.

It was a good example of exactly the kind of low effort high value fix that a consistent lint practice catches before it becomes an ingrained bad habit across a whole codebase.
