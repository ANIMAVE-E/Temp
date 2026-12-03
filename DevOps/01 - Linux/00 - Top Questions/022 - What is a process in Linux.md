# What is a process in Linux

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-a-process-in-linux

#### **Interviewer:**

What is a process and in Linux terms?

#### **Himanshu:**

It is a running instance of a program.

- Its own memory space
- Its own process ID
- Its own set of open files

Each one is fully isolated from every other process by default.

#### **Interviewer:**

Can the same program run as multiple separate processes at once?

#### **Himanshu:**

Yes. Definitely.

Run the same program twice and you get two completely separate processes.

Same underlying code. But isolated from each other and with different memory and a different process ID each.

They do not share state unless you explicitly set that up.

#### **Interviewer:**

How does the kernel keep track of all these running processes?

#### **Himanshu:**

It maintains something called a process table.

One entry per process and holding its state and PID and parent PID and current resource usage.

That is exactly what tools like ps are reading from.

They are not doing anything magical and just querying the kernel's own internal bookkeeping.

#### **Interviewer:**

What is stored in that record for each process and at a lower level?

#### **Himanshu:**

Sometimes called a process control block.

- The process state and running and sleeping or stopped
- CPU register values
- Memory mappings
- The open file table
- Scheduling information

Basically everything the kernel needs to pause a process and resume it later without losing anything.

That is exactly what makes context switching between processes possible in the first place.
