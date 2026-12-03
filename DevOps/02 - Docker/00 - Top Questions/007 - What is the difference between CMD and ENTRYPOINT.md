# What is the difference between CMD and ENTRYPOINT

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-cmd-and-entrypoint

#### **Interviewer:**

What is the difference between CMD and ENTRYPOINT in a Dockerfile?

#### **Himanshu:**

ENTRYPOINT defines the fixed command that always runs when the container starts.

CMD provides default arguments to that entrypoint or a default command entirely if no ENTRYPOINT is set.

#### **Interviewer:**

Can you walk through what happens when both are set together in the same Dockerfile?

#### **Himanshu:**

ENTRYPOINT stays fixed as the command that runs. CMD's contents get passed to it as default arguments.

If someone runs the container and supplies their own arguments at the end of the docker run command those override CMD's defaults.

ENTRYPOINT itself still always runs. It cannot be overridden that same way.

#### **Interviewer:**

Can you give a concrete example of this pattern being useful?

#### **Himanshu:**

A common pattern is ENTRYPOINT set to a fixed binary like a specific CLI tool with CMD supplying a default subcommand or flags.

Someone running the container without extra arguments gets the default behavior from CMD.

Someone who does supply their own arguments effectively replaces just those default flags while the underlying entrypoint binary itself stays fixed.

#### **Interviewer:**

Why would you choose to use only CMD without any ENTRYPOINT at all?

#### **Himanshu:**

When you want the entire command to be easily replaceable not just its arguments.

A generic base image meant to run different things depending on how it is invoked might set only CMD.

It comes down to whether you want to lock in a fixed executable through ENTRYPOINT or provide a fully replaceable default through CMD alone.

#### **Interviewer:**

Have you seen a real Dockerfile misuse this in a way that caused confusion?

#### **Himanshu:**

Yes. A Dockerfile used the shell form of ENTRYPOINT instead of the exec form.

That meant the actual application process ran as a child of a shell not as PID 1 directly.

It broke signal handling. SIGTERM sent to the container was received by the shell rather than forwarded to the actual application.

Switching to the exec form using the JSON array syntax fixed it. That distinction catches a lot of people the first time they run into it.
