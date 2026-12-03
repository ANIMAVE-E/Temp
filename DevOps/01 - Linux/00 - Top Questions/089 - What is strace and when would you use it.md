# What is strace and when would you use it

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-strace-and-when-would-you-use-it

#### **Interviewer:**

What is strace and when do you reach for it?

#### **Himanshu:**

It traces every system call a process makes and in real time.

- File opens
- Reads and writes
- Network calls

You see exactly what the process is asking the kernel to do and as it happens.

#### **Interviewer:**

When would that be useful in real debugging?

#### **Himanshu:**

I use it when something is mysteriously hanging or slow and the application's own logs are not telling me why.

Strace shows exactly what it is stuck waiting on at the operating system level. This application logs often simply cannot show.

#### **Interviewer:**

Does strace slow down the process it is tracing?

#### **Himanshu:**

Yes. Noticeably. Since every single system call gets intercepted and logged.

I would not leave it attached to something latency sensitive in production for long.

Just long enough to catch the actual issue and then detach it.

#### **Interviewer:**

Is there a lighter weight alternative for production use and where strace's overhead is too risky?

#### **Himanshu:**

Ltrace is similar. But focused on library calls instead of raw system calls. Though it still carries meaningful overhead too.

For production and I would lean more toward existing application metrics first and only reach for strace as a last resort against a specific and already identified stuck process.

#### **Interviewer:**

Can strace attach to a process that is already running or does it only work when you start something fresh under it?

#### **Himanshu:**

Yes. It can attach to an already running process and using strace -p PID.

That is the more common way I use it in practice. Since the problem process is usually already stuck by the time I get involved and rather than something I am starting fresh specifically to trace.
