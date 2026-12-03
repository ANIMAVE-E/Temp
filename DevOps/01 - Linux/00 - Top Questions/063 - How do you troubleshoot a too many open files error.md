# How do you troubleshoot a too many open files error

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-troubleshoot-a-too-many-open-files-error

#### **Interviewer:**

You see a too many open files error. What is your first move?

#### **Himanshu:**

Check the current limit with ulimit -n.

Then check how many the process has open right now with lsof -p PID | wc -l.

#### **Interviewer:**

If it is close to the limit and what is the real fix?

#### **Himanshu:**

Raising the limit helps in the short term.

But if usage is still growing after that and that usually points to a file descriptor leak somewhere in the application.

The real fix at that point is in the code and closing connections and files it forgot to close properly.

#### **Interviewer:**

How would you find exactly what is leaking?

#### **Himanshu:**

Compare lsof output over time and a few minutes apart and diff what changed.

If the same type of connection keeps appearing without ever closing and that narrows down where the leak is coming from pretty quickly.

#### **Interviewer:**

Would raising the limit ever be considered a permanent enough fix on its own?

#### **Himanshu:**

For a well behaved app that just needs more headroom and yes and that can be a legitimate permanent fix.

For an app that is leaking descriptors and raising the limit just delays the eventual crash and it does not stop it from happening.

Distinguishing between those two cases is the important first step before deciding what the actual fix should be.

#### **Interviewer:**

Have you dealt with this specific issue in a real production incident?

#### **Himanshu:**

Yes..

A service was slowly leaking database connections that were never being closed properly after each request.

It ran fine for days and then suddenly started throwing too many open files errors under normal traffic and once the leaked connections finally accumulated past the limit.

Raising the limit bought us time to deploy the actual fix. But the real solution was closing that connection leak in the code itself.
