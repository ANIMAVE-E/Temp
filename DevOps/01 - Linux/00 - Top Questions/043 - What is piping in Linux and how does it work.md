# What is piping in Linux and how does it work

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-piping-in-linux-and-how-does-it-work

#### **Interviewer:**

What is piping and how does it work?

#### **Himanshu:**

The pipe symbol takes the output of one command and feeds it directly as input into the next command.

No temporary file is needed in between and it all happens in memory.

#### **Interviewer:**

Can you give a quick example?

#### **Himanshu:**

Ps aux | grep nginx.

Ps lists every process running on the system.

Grep then filters that output down to just the lines mentioning nginx.

#### **Interviewer:**

How many commands can you chain together like that?

#### **Himanshu:**

As many as you want and in principle.

Each command in the chain takes the previous output and transforms it a bit further and passes the result along to the next one.

It is common to see three or four commands chained together to build up a fairly specific result.

#### **Interviewer:**

Is there a limit to how much data can flow through a pipe at once?

#### **Himanshu:**

There is a buffer size involved. But for most practical scripting purposes you will never hit it.

The shell handles the flow automatically and processing data as it becomes available rather than waiting for the entire output to be ready first.

That is what allows something like tail -f piped into grep to work live and streaming matches as new lines appear and instead of waiting for the file to finish.

#### **Interviewer:**

Does the exit code of a piped command chain reflect all the commands or just the last one?

#### **Himanshu:**

By default and just the last command in the pipe.

That can hide a real failure earlier in the chain. Since the overall exit code only reflects success or failure of that final command.

Bash has an option called pipefail specifically to fix this and making the whole pipeline fail if any single command in it fails and not just the last one.

That is something I always set in scripts where I care about catching errors reliably.
