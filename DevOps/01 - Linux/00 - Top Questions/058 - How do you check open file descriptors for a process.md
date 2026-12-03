# How do you check open file descriptors for a process

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-check-open-file-descriptors-for-a-process

#### **Interviewer:**

How do you see what file descriptors a process currently has open?

#### **Himanshu:**

Lsof -p PID.

That lists everything that process has open and files and sockets and pipes and all of it and in one view.

#### **Interviewer:**

How would you just get a count instead of the full detailed list?

#### **Himanshu:**

Pipe it into wc.

Lsof -p PID | wc -l gives a quick number. This is handy for comparing against the configured limit.

#### **Interviewer:**

When would you need to check this in practice?

#### **Himanshu:**

Mostly when debugging a too many open files error or when investigating a suspected file descriptor leak.

Watching that count grow steadily over time and without ever shrinking back down and is a pretty clear sign that something is not closing connections or files properly.

#### **Interviewer:**

Does this technique only apply to actual files or does it cover more than that?

#### **Himanshu:**

It covers a lot more than files.

On Linux and almost everything counts as a file descriptor and network sockets included.

That is exactly why lsof is also so useful for figuring out what a process has open on the network side and not just what disk files it currently has open.

#### **Interviewer:**

If you found a process with a rapidly growing file descriptor count and how would you narrow down what type of resource was leaking?

#### **Himanshu:**

I would look at the actual lsof output closely and not just the count.

It shows the type of each descriptor and whether it is a regular file and a socket and a pipe and so on.

If it is mostly sockets and that usually points at network connections not being closed properly.

If it is mostly regular files and that points more toward file handles being opened and never closed inside the application's own code.
