# What does the ps command show

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-does-the-ps-command-show

#### **Interviewer:**

What does ps show you?

#### **Himanshu:**

A snapshot of running processes at that exact moment.

- Process ID
- CPU and memory usage
- The command that started it
- Process state

#### **Interviewer:**

How do you usually run it in practice?

#### **Himanshu:**

Ps aux and mostly.

Shows every process on the system and not just the ones started by your own user and with full details in one screen.

That is my default go to whenever I need a quick full picture of what is running.

#### **Interviewer:**

What does the STAT column in that output tell you?

#### **Himanshu:**

The process state.

- R for running
- S for sleeping
- D for uninterruptible sleep and usually waiting on disk I O
- Z for zombie

D state is worth paying attention to specifically.

A process stuck there cannot even be killed with a normal signal until whatever I O it is waiting on finally completes.

Seeing a lot of processes in D state at once is usually a sign of a struggling disk or storage backend.

#### **Interviewer:**

Is ps output always accurate or can it be misleading in some way?

#### **Himanshu:**

It is mostly accurate. But a couple of things trip people up.

Memory numbers can be misleading if you are just adding up several processes. Since shared memory can get counted more than once across them.

Also. Since it is just a snapshot and a process that spikes CPU usage for a split second between two ps calls might never show up as high at all.

For a real time view you would want something like top instead.
