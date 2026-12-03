# What is a detached container versus an attached one

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-detached-container-versus-an-attached-one

#### **Interviewer:**

What is the difference between a detached container and an attached one?

#### **Himanshu:**

A detached container runs in the background. Your terminal is not connected to its output at all.

An attached container has your terminal directly connected to its stdin stdout and stderr.

You see its output live and depending on setup can send it input directly.

#### **Interviewer:**

How does a container end up in one mode versus the other?

#### **Himanshu:**

Docker run -d starts it detached from the very beginning.

Docker run without -d starts it attached by default. Your terminal stays connected until the container exits.

Or until you manually detach using Ctrl P then Ctrl Q which detaches without stopping the container.

#### **Interviewer:**

Why does that Ctrl P Ctrl Q detach sequence specifically matter rather than just closing the terminal window?

#### **Himanshu:**

Because depending on how the terminal session was set up simply closing the terminal can sometimes send a signal that stops the container along with it.

Rather than leaving it running detached in the background.

Ctrl P then Ctrl Q is the sequence specifically designed to cleanly detach without affecting the container's state at all.

#### **Interviewer:**

For a production service would you generally want it running attached or detached?

#### **Himanshu:**

Detached essentially always for anything meant to keep running independently of a specific terminal session.

Attached mode is really meant for interactive foreground use.

Running a quick script and watching its output directly or an interactive debugging session.

Not for something that needs to keep running reliably regardless of what happens to the terminal that started it.

#### **Interviewer:**

Have you seen a container unexpectedly stop because it was accidentally running attached rather than detached?

#### **Himanshu:**

Yes. Someone started a container without -d during a demo on a shared machine.

Later that same terminal session got closed by someone else entirely unrelated to the demo and the attached container stopped along with it.

Nobody had intended for that container to be tied to that terminal session's lifetime. It just happened to default to attached mode since -d was not specified.

That specific incident is part of why -d has become the default habit on our team for basically anything beyond a quick throwaway interactive check.
