# What is the difference between kill -9 and a graceful shutdown

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-kill-9-and-a-graceful-shutdown

#### **Interviewer:**

Kill -9 versus a graceful shutdown and what is different between them?

#### **Himanshu:**

Graceful means sending SIGTERM.

The application gets a real chance to close database connections and flush buffers and finish requests that are already in flight.

Kill -9 skips all of that entirely and the process is simply gone the instant the signal arrives.

#### **Interviewer:**

Why not just always use kill -9. Since it works faster anyway?

#### **Himanshu:**

Because it skips any cleanup the application was in the middle of doing.

- Open files may not get closed properly
- In progress database writes can be left half finished
- Network connections get dropped abruptly instead of closing cleanly

I only reach for kill -9 when the normal kill is not working and as a last resort rather than a default habit.

#### **Interviewer:**

Have you personally seen kill -9 cause a real problem in production?

#### **Himanshu:**

Yes..

I once saw a database process forcibly killed with kill -9 during what was meant to be a routine restart.

Because it was mid write at the exact moment it got killed and the database came back up in an inconsistent state and needed a recovery process to fix before it could serve traffic normally again.

A normal kill would have let it flush pending writes and shut down cleanly first and avoiding all of that.

#### **Interviewer:**

How would you design a shutdown process for a service to avoid this kind of situation entirely?

#### **Himanshu:**

The application needs to handle SIGTERM properly in the first place and that is the real foundation.

On receiving it and stop accepting new requests and finish whatever is already in progress and close connections cleanly and then exit on its own.

Combine that with a reasonable grace period before anything escalates to SIGKILL and you get a shutdown that is both fast and safe under almost all normal circumstances.
