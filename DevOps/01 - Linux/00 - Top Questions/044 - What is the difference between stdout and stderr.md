# What is the difference between stdout and stderr

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-stdout-and-stderr

#### **Interviewer:**

What is the difference between stdout and stderr?

#### **Himanshu:**

Stdout is normal output and the expected result of a command.

Stderr is specifically reserved for error messages.

#### **Interviewer:**

Why are they kept separate instead of just using one combined output stream?

#### **Himanshu:**

So you can handle each of them differently.

You can redirect regular output to a log file. While errors still show up directly on your screen.

Or the other way around and depending on what you need at that moment.

#### **Interviewer:**

How would you redirect both stdout and stderr into the same file at once?

#### **Himanshu:**

Command > file 2>&1.

That redirects stdout to the file first and then points stderr at wherever stdout is currently pointing. This is now that same file.

Order matters there.

Writing it the other way around does not combine them the way most people expect it to.

#### **Interviewer:**

Why does a script silently failing sometimes turn out to be a stdout versus stderr issue?

#### **Himanshu:**

It happens when a script only captures or checks stdout. But the actual error message was written to stderr instead.

The script sees empty or unexpected output on stdout and does not realize an error even occurred. Because it never looked at stderr at all.

That is exactly why properly written scripts capture and check both streams and not just the one that seems most obviously relevant.
