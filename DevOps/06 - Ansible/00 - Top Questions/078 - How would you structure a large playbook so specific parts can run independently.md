# How would you structure a large playbook so specific parts can run independently

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-structure-a-large-playbook-so-specific-parts-can-run-independently

#### **Interviewer:**

How would you structure a large playbook so specific parts can run independently of each other?

#### **Himanshu:**

Breaking it into separate roles or included task files each handling one specific logical concern.

Combined with meaningful tags on each section this lets you run any specific part in isolation without needing to run the entire playbook every single time.

#### **Interviewer:**

What would a well organized structure for a large multi part playbook look like?

#### **Himanshu:**

- Separate roles for distinct concerns like networking application setup and monitoring
- Meaningful tags on each role reflecting its actual purpose
- A top level playbook composing those roles together rather than defining everything inline itself

#### **Interviewer:**

Why does this structure matter more as a playbook grows larger over time?

#### **Himanshu:**

Because a large monolithic playbook becomes harder to navigate test and selectively run as it accumulates more and more logic over time.

Breaking it into well organized independent pieces from early on pays off as complexity naturally grows rather than needing a disruptive restructuring much later.

#### **Interviewer:**

Does structuring a playbook this way add real overhead for a small simple playbook that will never grow much?

#### **Himanshu:**

For something destined to stay small this level of structure would honestly be unnecessary overhead without corresponding real benefit.

Matching the structure's complexity to the playbook's actual and anticipated scope is more sensible than applying maximum structure everywhere regardless of actual need.

#### **Interviewer:**

Have you restructured a real playbook that had grown too large and monolithic into this kind of well organized independent structure?

#### **Himanshu:**

Yes a playbook that had organically grown to handle networking application deployment and monitoring setup all inline became hard to run or test any single piece independently.

Restructuring it into separate tagged roles for each of those three concerns meant we could finally run just the monitoring setup in isolation during testing without needing to run the entire slower combined playbook every single time.

That restructuring effort paid for itself many times over in the improved iteration speed it gave us for testing and running individual pieces going forward.
