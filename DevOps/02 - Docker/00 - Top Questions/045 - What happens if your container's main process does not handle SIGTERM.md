# What happens if your container's main process does not handle SIGTERM

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-happens-if-your-containers-main-process-does-not-handle-sigterm

#### **Interviewer:**

What happens if a container's main process does not handle SIGTERM?

#### **Himanshu:**

Docker sends SIGTERM first when stopping a container giving the process a chance to shut down gracefully.

If the process ignores it or is not listening for it at all nothing happens in response.

The process just keeps running exactly as it was right up until the stop timeout expires.

#### **Interviewer:**

What happens once that timeout expires?

#### **Himanshu:**

Docker sends SIGKILL which cannot be caught ignored or handled in any way at all.

The kernel terminates the process immediately with no opportunity for any cleanup.

By default that timeout is ten seconds though it can be configured differently.

#### **Interviewer:**

What is the real practical cost of a process always ending in a hard SIGKILL rather than a clean shutdown?

#### **Himanshu:**

- In flight requests get dropped abruptly rather than being allowed to finish
- Database connections are not closed cleanly potentially leaving stale connections lingering
- Any buffered data or in progress writes may be lost entirely since there was no chance to flush anything
- Every single deploy effectively becomes a small repeated outage for whatever was in flight

#### **Interviewer:**

How would you verify whether your application handles SIGTERM correctly rather than assuming it does?

#### **Himanshu:**

Run the container and send it a signal directly with docker kill --signal SIGTERM then watch what happens to the logs and the process.

A well behaved application should log something indicating it received the shutdown signal and then exit on its own within a reasonable time.

#### **Interviewer:**

Have you had to add SIGTERM handling to an application that was missing it?

#### **Himanshu:**

Yes. A service had no signal handling at all.

Every single deploy resulted in in flight requests being dropped abruptly visible as a small spike in error rates during every deploy window.

Adding an explicit SIGTERM handler that stopped accepting new connections and waited for existing ones to finish eliminated that spike almost entirely.
