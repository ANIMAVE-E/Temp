# What is an orphan process

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-an-orphan-process

#### **Interviewer:**

What is an orphan process?

#### **Himanshu:**

Its parent process died before it did.

The kernel does not just leave it floating around unattended though.

It gets adopted and usually by systemd and PID 1 on most modern systems.

#### **Interviewer:**

Is that a problem and the same way a zombie process is?

#### **Himanshu:**

No. Not at all and it is fine and completely normal.

An orphan is still alive and running and it simply has a new parent now.

A zombie is dead but not yet cleaned up.

Those are different situations. Even though people sometimes mix the two terms up.

#### **Interviewer:**

Would you ever intentionally create an orphan process on purpose?

#### **Himanshu:**

Yes. And that is basically what daemonizing a process does.

A process detaches itself from its original parent shell. So it keeps running independently even after that shell closes.

It gets reparented to init or systemd in the process. This is exactly the orphan mechanism we are talking about and just used deliberately.

#### **Interviewer:**

What would happen to an orphaned process's open files or network connections?

#### **Himanshu:**

Those stay completely intact.

Becoming an orphan only changes who the parent process is.

It does not touch the process's own memory and open files or active network connections at all.

From the process's own point of view and almost nothing about its actual execution changes and it just gets a new PID listed as its parent.
