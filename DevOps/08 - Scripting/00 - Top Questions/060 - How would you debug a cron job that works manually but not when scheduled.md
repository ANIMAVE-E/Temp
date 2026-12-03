# How would you debug a cron job that works manually but not when scheduled

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-debug-a-cron-job-that-works-manually-but-not-when-scheduled

#### **Interviewer:**

How would you debug a cron job that works manually but not when scheduled?

#### **Himanshu:**

Checking environment differences first since cron runs with a much more minimal environment than an interactive shell.

Adding explicit logging inside the cron job itself to capture exactly what happens during a scheduled run.

#### **Interviewer:**

Why would cron's minimal environment specifically be the most common cause of this kind of discrepancy?

#### **Himanshu:**

- Cron does not load the same shell profile or environment variables an interactive session has
- A command relying on an environment variable set in your shell profile would fail under cron
- That minimal environment is the single most common reason a script behaves differently under cron

#### **Interviewer:**

What would you do to capture what a cron job experiences during a real scheduled run?

#### **Himanshu:**

Redirecting standard output and standard error to a log file directly within the cron job's own definition.

That captured output reveals the actual error the job hit rather than relying on cron's own default silent failure behavior.

#### **Interviewer:**

Would you try reproducing the cron environment locally rather than just adding logging and waiting for the next scheduled run?

#### **Himanshu:**

Yes reproducing cron's minimal environment locally speeds up debugging significantly compared to waiting for the next scheduled run.

Running the exact command with a stripped down environment mimicking cron often reproduces the failure immediately for faster iteration.

#### **Interviewer:**

Have you debugged a real cron job failure this way and what was the actual root cause?

#### **Himanshu:**

Yes a cron job called a tool relying on a path variable that only existed in the interactive shell's profile.

Redirecting output to a log file revealed a command not found error immediately pointing at that missing path variable.

Explicitly setting the required path inside the cron job's own script fixed it without needing any further investigation.
