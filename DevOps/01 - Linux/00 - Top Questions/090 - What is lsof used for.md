# What is lsof used for

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-lsof-used-for

#### **Interviewer:**

What is lsof used for?

#### **Himanshu:**

It lists open files for processes.

On Linux and almost everything counts as a file and including network sockets. So this ends up covering a lot more than just regular files on disk.

#### **Interviewer:**

What is a common practical use case for it?

#### **Himanshu:**

Finding which process is holding a particular file open.

Also useful for finding what a process is listening on and from the network side.

Another common one is finding deleted files that are still held open and quietly eating disk space that seemingly cannot be found anywhere.

#### **Interviewer:**

Can you filter lsof output by user or by a specific file?

#### **Himanshu:**

Yes. Lsof -u username filters by user.

You can also just pass a file path directly as an argument and it will show you exactly which process. If any and currently has that specific file open.

#### **Interviewer:**

How would you use lsof to investigate a specific port instead of a file?

#### **Himanshu:**

Lsof -i colon 8080 and for example and shows exactly what is bound to port 8080.

That is a quick way to confirm whether a service is listening where you expect or to find what is blocking a port you were trying to use.

#### **Interviewer:**

Is lsof output always instantaneous or can running it be slow on a busy system?

#### **Himanshu:**

It can be slow on a system with a very large number of open files or network connections. Since it has to enumerate everything at the moment you run it.

On a particularly busy production server and I have seen a full unfiltered lsof take a noticeably long time. This is exactly why filtering by process and user or a specific file upfront is usually the better approach rather than running it completely unfiltered.
