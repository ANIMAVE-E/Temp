# How would you design a playbook to be safely re-runnable after a partial failure

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-design-a-playbook-to-be-safely-re-runnable-after-a-partial-failure

#### **Interviewer:**

How would you design a playbook to be safely re runnable after a partial failure?

#### **Himanshu:**

Building it around idempotent tasks and using proper changed_when and failed_when conditions wherever a command's default behavior does not accurately represent what happened.

A well designed playbook should be safe to rerun from the start at any point without needing manual intervention to figure out exactly where it stopped.

#### **Interviewer:**

What are the actual specific design practices that make a playbook safely re runnable this way?

#### **Himanshu:**

- Favoring purpose built idempotent modules over command and shell wherever possible
- Adding explicit changed_when and failed_when conditions where a command's default behavior would be misleading
- Using blocks with rescue and always for risky operations needing real cleanup or rollback

#### **Interviewer:**

Why does this design discipline matter more for a production critical playbook than a simple internal one?

#### **Himanshu:**

Because a production critical playbook is far more likely to be interrupted or need rerunning during a real incident under real time pressure.

A playbook that is not safe to simply rerun forces someone into careful manual investigation during exactly the moment when speed and confidence matter most.

#### **Interviewer:**

Would you recommend testing this re runnability deliberately rather than just assuming a playbook is safe to rerun?

#### **Himanshu:**

Yes worth deliberately testing. Running a playbook partway then killing it and rerunning it against a disposable test environment confirms this property holds rather than just assuming it does.

That kind of deliberate testing catches gaps before they surface during an actual real production incident when it would matter most.

#### **Interviewer:**

Have you deliberately tested a real playbook's re runnability this way and found a gap before it mattered?

#### **Himanshu:**

Yes deliberately interrupting a playbook partway through and rerunning it against a test environment revealed one specific shell task without a proper changed_when condition that would have caused a problem on rerun.

Fixing that gap before it ever mattered in a real production incident was exactly the value of testing this property deliberately rather than assuming it just because most of our other tasks were properly idempotent.

That deliberate testing practice became a standard part of how we validated any production critical playbook before trusting it fully.
