# How do you debug a script that is not finding a command

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-debug-a-script-that-is-not-finding-a-command

#### **Interviewer:**

A script reports command not found. How do you debug that?

#### **Himanshu:**

First and check which commandname.

If that comes back empty and the command is not in PATH at all or it simply is not installed on that machine.

#### **Interviewer:**

What if it works fine when you run it interactively. But fails inside the script?

#### **Himanshu:**

That usually means cron or some other non interactive execution context and has a different and more limited PATH than your normal login shell.

Scripts run by cron do not source your bashrc. So any aliases or PATH additions defined there simply do not apply when the script runs.

#### **Interviewer:**

How would you fix that specifically for a cron job?

#### **Himanshu:**

Either use the full absolute path to the command directly inside the script or explicitly set PATH at the very top of the script itself.

That way the script does not depend on whatever environment happens to be active at the moment it happens to run and it behaves consistently whether triggered manually or by cron.

#### **Interviewer:**

Any other common cause of this kind of error worth checking?

#### **Himanshu:**

Sometimes it is just a plain typo in the command name and that is easy to miss when scanning quickly.

Worth double checking spelling carefully before assuming the problem is environment related.

Also worth checking that the script has execute permission on the file it is trying to call. If it is calling another local script rather than a system command.
