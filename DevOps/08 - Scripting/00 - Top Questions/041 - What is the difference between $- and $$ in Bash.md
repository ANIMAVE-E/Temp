# What is the difference between $? and $$ in Bash

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-and-in-bash

#### **Interviewer:**

What is the actual difference between the exit status variable and the process id variable in Bash?

#### **Himanshu:**

The exit status variable holds the return code of the last command that ran.

The process id variable holds the process id of the currently running shell itself rather than any command's result.

#### **Interviewer:**

Why would you need the shell's own process id inside a script at all?

#### **Himanshu:**

- Creating a unique temporary file name tied to this specific script run
- Writing a lock file identifying exactly which process instance holds it
- Logging the process id for later correlation with system level process information

#### **Interviewer:**

Why would using that process id be safer for a unique temp file name than something like a random number?

#### **Himanshu:**

The process id is guaranteed unique among currently running processes on that system at any given moment.

A random number could theoretically collide with another concurrently running instance without extra care taken.

#### **Interviewer:**

Would you rely on the process id alone for a lock file or combine it with other information?

#### **Himanshu:**

Combining it with the hostname makes more sense if the lock could ever be checked across multiple different machines.

On a single machine the process id alone is usually sufficient for a reliable simple lock file.

#### **Interviewer:**

Have you used the process id variable in a real script for something like a lock file?

#### **Himanshu:**

Yes a script designed to prevent two instances running simultaneously wrote its own process id into a lock file at startup.

That lock file let the script check whether a matching process was still running before deciding to proceed or exit.

It was a simple pattern that reliably prevented accidental concurrent runs of that specific script.
