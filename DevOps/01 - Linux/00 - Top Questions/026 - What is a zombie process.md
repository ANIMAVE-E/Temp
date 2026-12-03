# What is a zombie process

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-a-zombie-process

#### **Interviewer:**

What is a zombie process exactly?

#### **Himanshu:**

A process that finished running. But its parent has not collected its exit status yet.

It is dead. But it still has an entry sitting in the process table.

#### **Interviewer:**

Is that something to worry about?

#### **Himanshu:**

A few zombies briefly and not really a problem.

They clean up on their own once the parent process reads the exit status.

That usually happens almost instantly in a well behaved program.

#### **Interviewer:**

When does it become a real problem then?

#### **Himanshu:**

When zombies keep piling up and never clear.

That usually means the parent process has a bug and is not calling wait properly to collect the exit status.

Each zombie only takes up a tiny amount of resources on its own. But enough of them can eventually exhaust the process table entirely. This prevents new processes from starting at all.

#### **Interviewer:**

Can you kill a zombie process directly to clean it up?

#### **Himanshu:**

No. That is the thing and kill does not work on a zombie.

It is already dead and there is nothing left running to send a signal to.

The only real fix is dealing with the parent process.

Either it eventually reaps the zombie itself or you restart the parent. This causes the zombie to get reparented and cleaned up in the process.

#### **Interviewer:**

How would you find and confirm zombie processes on a system?

#### **Himanshu:**

Ps aux and look for a Z in the STAT column.

You can also count them quickly with something like ps aux piped through grep for that Z state.

If I find a growing number of them and my next step is always to identify the parent process. Since that is where the actual bug lives and not in the zombies themselves.
