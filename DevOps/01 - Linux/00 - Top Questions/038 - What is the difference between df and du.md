# What is the difference between df and du

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-df-and-du

#### **Interviewer:**

Df versus du and when would you use each one?

#### **Himanshu:**

Df shows disk usage at the filesystem level.

How full is the entire mounted partition and as a whole.

#### **Interviewer:**

And du?

#### **Himanshu:**

Du shows usage for specific files and directories and one at a time.

If df tells me the disk is full and I use du to go find what is eating up all that space.

Df tells you there is a problem and du tells you where the problem is.

#### **Interviewer:**

Is du always perfectly accurate compared to df?

#### **Himanshu:**

Not always and no and this trips people up sometimes.

They can disagree slightly if a file was deleted. But a process still has it open.

Df still reflects that space as used. Since it is technically still allocated.

Du no longer sees the file at all. Since it has no directory entry to walk through anymore.

#### **Interviewer:**

So if you saw exactly that kind of mismatch and what would you do about it?

#### **Himanshu:**

I would use lsof piped through grep for deleted. This lists exactly which processes are still holding onto files that have been unlinked.

From there and restarting that specific process usually releases the space immediately.

It is a pretty satisfying fix once you know the trick. Since the disk usage number often drops instantly the moment the process closes those file handles.
