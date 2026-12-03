# What is the difference between a process and a thread

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-a-process-and-a-thread

#### **Interviewer:**

How is a thread different from a process?

#### **Himanshu:**

A process has its own memory space and completely isolated from every other process.

A thread lives inside a process and shares that same memory with other threads in it.

#### **Interviewer:**

Why does that sharing matter?

#### **Himanshu:**

It makes threads much lighter and faster to create.

Spinning up a new thread is way cheaper than spinning up a whole new process.

No new memory space needs to be allocated and no new page tables and none of that overhead.

#### **Interviewer:**

Is there a downside to that shared memory though?

#### **Himanshu:**

Yes. A real one.

A bug in one thread and like corrupting shared memory and can bring down the entire process.

Processes do not have that risk with each other. Since they are fully isolated.

One process crashing does not directly take down another process running alongside it.

#### **Interviewer:**

So when would you reach for separate processes instead of threads?

#### **Himanshu:**

When I want real isolation.

If one component crashing should not affect the others at all and separate processes are the safer choice.

Threads make more sense when you need to share state efficiently and the overhead of fully separate processes is not worth it for that use case.

#### **Interviewer:**

Can you give a concrete example where each approach makes sense?

#### **Himanshu:**

Sure.

A web browser is a good example of leaning toward processes.

Modern browsers run each tab as a separate process and specifically so one crashing tab does not take down the entire browser.

A web server handling many concurrent requests is a good example of leaning toward threads.

Threads let it handle a lot of requests efficiently and sharing things like connection pools and caches and without the overhead of a full new process for every single request.
