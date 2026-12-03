# What is a container's PID 1 and why does it matter

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-containers-pid-1-and-why-does-it-matter

#### **Interviewer:**

What is a container's PID 1 and why does it matter?

#### **Himanshu:**

It is the first process started inside the container's own PID namespace.

It plays a special role similar to how PID 1 on a full Linux system has responsibilities beyond just being a regular process.

PID 1 is responsible for reaping zombie processes and receives signals like SIGTERM differently than a normal process would.

#### **Interviewer:**

What does receiving signals differently as PID 1 mean in practice?

#### **Himanshu:**

The kernel does not apply a process's default signal handling behavior to PID 1 automatically.

If your application does not explicitly register a handler for SIGTERM and it happens to be running as PID 1 it may simply not respond to that signal at all.

Docker's graceful stop sends SIGTERM first then has no effect and falls back to a hard SIGKILL after the timeout.

#### **Interviewer:**

Why does that matter for a graceful shutdown specifically?

#### **Himanshu:**

Because SIGKILL gives the application zero chance to clean up. Finish an in flight request. Close a database connection properly.

An application that properly handles SIGTERM as PID 1 gets that grace period to shut down cleanly.

One that does not just gets killed abruptly the moment the stop timeout expires.

#### **Interviewer:**

How would you fix an application that does not handle being PID 1 correctly without changing the application's own code?

#### **Himanshu:**

A minimal init process run as the actual PID 1 instead of the application itself. Tini is the most common choice.

- Tini becomes PID 1 and properly forwards signals like SIGTERM to the actual application process underneath
- Tini also correctly reaps zombie processes which the application itself might not handle correctly
- Docker has a built in --init flag that adds a minimal init process automatically without needing tini explicitly

#### **Interviewer:**

Have you run into a container that was not shutting down cleanly because of this exact PID 1 issue?

#### **Himanshu:**

Yes. A Node application was running directly as PID 1 and never handled SIGTERM explicitly.

Deploys always ended with the container hard killed by SIGKILL after the full grace period timeout elapsed.

Adding Docker's --init flag fixed it immediately. SIGTERM started reaching the application properly through the init process.

It shut down gracefully within a couple seconds instead of always hitting the hard kill timeout.
