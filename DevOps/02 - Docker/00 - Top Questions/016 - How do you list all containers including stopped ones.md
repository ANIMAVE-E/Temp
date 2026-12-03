# How do you list all containers including stopped ones

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-do-you-list-all-containers-including-stopped-ones

#### **Interviewer:**

How do you list all containers including stopped ones?

#### **Himanshu:**

Docker ps -a. The -a flag tells it to include every container regardless of state not just currently running ones.

Without -a docker ps only shows containers that are currently up and running.

#### **Interviewer:**

Why would you need to see stopped containers at all rather than just the running ones?

#### **Himanshu:**

Debugging a crashed container is the most common reason.

A container that exited unexpectedly still exists on disk until it is explicitly removed.

Docker ps -a lets you find it. Check its exit code. Check its logs even after it has stopped running.

That is often exactly when you need that information most.

#### **Interviewer:**

What does the exit code shown next to a stopped container tell you?

#### **Himanshu:**

It reflects how the container's main process exited.

- Exit code 0 means the process exited cleanly on its own
- Exit code 137 means it was killed with SIGKILL very often from the OOM killer
- Exit code 1 is a generic application error and the specific meaning depends on the application itself
- Exit code 139 typically indicates a segmentation fault

Checking that code first before digging into logs often narrows down what happened considerably.

#### **Interviewer:**

Do stopped containers just accumulate forever if nobody removes them?

#### **Himanshu:**

Yes and that is a common source of disk space issues.

Especially on hosts running frequent short lived containers like CI runners.

Docker container prune removes all stopped containers in one shot.

Running that on a schedule keeps that from accumulating unnoticed.

#### **Interviewer:**

Have you had to dig through stopped containers to solve an actual production issue?

#### **Himanshu:**

Yes. A batch job container had failed silently overnight.

By the time anyone checked docker ps showed nothing running at all which was initially confusing.

Docker ps -a revealed the stopped container with exit code 1.

Docker logs against that specific stopped container's ID showed the actual application error that had caused it to fail.

That is exactly why relying only on docker ps without -a can hide the very evidence you need when something has already failed and stopped.
