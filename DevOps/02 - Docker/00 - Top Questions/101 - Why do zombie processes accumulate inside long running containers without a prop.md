# Why do zombie processes accumulate inside long running containers without a proper init

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-why-do-zombie-processes-accumulate-inside-long-running-containers-without-a-proper-init

#### **Interviewer:**

Why do zombie processes accumulate inside a long running container that lacks a proper init process?

#### **Himanshu:**

A zombie process is one that has already finished executing but whose exit status has not yet been read by its parent process.

Reaping zombies is normally PID 1's job but most regular applications were never written with that responsibility in mind.

#### **Interviewer:**

Can you walk through the actual mechanics of exactly how a zombie process ends up accumulating like this?

#### **Himanshu:**

When a child process exits the kernel keeps a small amount of information about it around until the parent calls wait to read that status.

If the parent process never calls wait that finished child stays around indefinitely as a zombie.

#### **Interviewer:**

Is a single zombie process a serious problem on its own?

#### **Himanshu:**

A single zombie by itself is almost harmless. It consumes very little in the way of actual resources.

- The real problem is accumulation over time in a container that spawns many children without reaping any
- Each accumulated zombie consumes a process table entry
- Enough accumulated zombies can eventually exhaust that limit preventing any new process from being created at all

#### **Interviewer:**

What specific kind of application is most at risk of this particular problem?

#### **Himanshu:**

Anything that regularly spawns short lived child processes as part of its own normal operation.

A script that shells out to run external commands frequently is the classic pattern most at risk here.

#### **Interviewer:**

Have you seen a real case of zombie process accumulation eventually causing a problem?

#### **Himanshu:**

Yes. A container running a script that regularly shelled out to external commands had been running continuously for several weeks.

It eventually started failing to spawn any new processes at all with a cryptic error.

Adding tini as a proper init process fixed it going forward and restarting the container cleared out the already accumulated zombies.
