# What are the main components of the Linux operating system

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-are-the-main-components-of-the-linux-operating-system

#### **Interviewer:**

What are the main components of the Linux operating system?

#### **Himanshu:**

There are four big pieces really.

- The kernel. This talks to hardware directly
- The shell. This you use to give commands
- The file system. This organizes everything on disk
- System utilities and the small programs like ls or grep that do actual work

Each piece has a clear responsibility.

The kernel never talks to you directly.

You interact through the shell and the shell talks to the kernel on your behalf.

#### **Interviewer:**

Which one matters most for a DevOps engineer day to day?

#### **Himanshu:**

Honestly. The shell and the utilities.

You are scripting and debugging with those constantly.

You rarely touch the kernel directly. Unless something is broken.

A driver issue or a kernel panic and those are the rare cases where kernel level knowledge becomes necessary.

Day to day work is almost entirely at the shell and utility layer.

#### **Interviewer:**

Do all Linux distributions use the same shell?

#### **Himanshu:**

No. But bash is the most common default by far.

Some distros use zsh as the interactive default now and mostly for nicer completions and prompts.

Dash shows up too and often as the shell that runs system scripts. Since it is faster than bash for that purpose.

Whatever the default is and you can almost always install and switch to a different shell if you want.

#### **Interviewer:**

Is the file system considered part of the kernel or is it separate?

#### **Himanshu:**

The actual filesystem code lives inside the kernel.

Ext4 and xfs and btrfs and all of those are kernel level drivers.

But the layout you see day to day and things like etc and var and usr and that is more of a convention than a kernel feature.

That convention is called the Filesystem Hierarchy Standard.

Different distros mostly agree on it. This is exactly why muscle memory carries over so well between them.

#### **Interviewer:**

How would you explain this whole picture to someone brand new to Linux?

#### **Himanshu:**

I would use a simple analogy.

Think of the kernel as the engine of a car.

The shell is the steering wheel and the thing you interact with to control it.

Utilities are the tools in the glovebox and each one built for a specific job.

You never touch the engine directly.

You steer and the engine does the real work underneath and completely out of sight.
