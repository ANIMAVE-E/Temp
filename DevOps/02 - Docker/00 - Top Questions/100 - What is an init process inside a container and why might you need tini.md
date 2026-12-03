# What is an init process inside a container and why might you need tini

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-an-init-process-inside-a-container-and-why-might-you-need-tini

#### **Interviewer:**

What is an init process inside a container and why might you need something like tini?

#### **Himanshu:**

On a full Linux system PID 1 is normally init or systemd responsible for reaping zombie processes and handling signals correctly.

Inside a container whatever process you run becomes PID 1 by default and most regular applications were never designed for that role.

#### **Interviewer:**

What specifically goes wrong when a regular application ends up running directly as PID 1 without any proper init process?

#### **Himanshu:**

- Signal handling behaves differently for PID 1 so an app not written for it may not respond correctly to SIGTERM
- Zombie processes do not get properly reaped since that is specifically PID 1's job
- Both problems compound in a long running container gradually accumulating zombies and consistently ending in a hard kill

#### **Interviewer:**

How does tini specifically solve this? What exactly does it do?

#### **Himanshu:**

Tini is a minimal init process purpose built to run as PID 1 inside a container instead of your actual application.

It correctly forwards signals like SIGTERM to your actual application process running underneath it.

#### **Interviewer:**

How would you add tini to a container and is there an even simpler alternative?

#### **Himanshu:**

You can install tini directly in the Dockerfile and set it as the ENTRYPOINT.

Docker also has a simpler built in --init flag that automatically adds a minimal init process without needing to install tini yourself.

#### **Interviewer:**

Have you had to add tini or Docker's built in --init flag to fix a real problem?

#### **Himanshu:**

Yes. A Node application running directly as PID 1 never handled SIGTERM properly.

Deploys always ended in a hard SIGKILL after the full stop timeout elapsed.

Adding Docker's --init flag fixed it immediately and it shut down cleanly within a couple seconds.
