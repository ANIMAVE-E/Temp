# What is a Linux distribution

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-a-linux-distribution

#### **Interviewer:**

What exactly is a Linux distribution?

#### **Himanshu:**

It is the Linux kernel packaged together with a bunch of software around it.

- A package manager
- Default tools and utilities
- Sometimes a desktop environment
- A set of default configuration choices

The kernel itself is the same across almost every distribution.

What differs is everything built around it.

#### **Interviewer:**

So Ubuntu and CentOS are running the same kernel underneath?

#### **Himanshu:**

Pretty much and yes.

Same kernel and different packaging on top.

That is exactly why apt on Ubuntu and yum on CentOS feel so different. Even though the operating system core is similar.

Each distribution also makes its own decisions about default settings and release cycles and philosophy.

Debian based distros tend to prioritize stability.

Others like Arch prioritize having the newest packages available.

#### **Interviewer:**

How would you choose a distro for a production server?

#### **Himanshu:**

Depends a lot on the team's existing comfort level.

Ubuntu LTS and RHEL or one of its clones like Rocky Linux and are both extremely common choices.

I would look closely at the long term support timeline.

You do not want to be forced into an upgrade cycle in the middle of running production workloads.

Support and patching cadence matters a lot too and especially for security fixes.

Beyond that and it often comes down to what the team already knows well.

Switching distros purely for a marginal technical benefit is rarely worth the operational disruption.

#### **Interviewer:**

Does the distro choice matter as much once containers are involved?

#### **Himanshu:**

Less than you would think.

The container base image matters more than the host OS in a lot of cases.

Your application runs inside that image and regardless of what the underlying host happens to be running.

A host running Ubuntu can happily run containers built on an Alpine base or a Debian base or anything else.

The host OS mostly just needs to run the container runtime reliably.

That said and the host still matters for things like kernel version compatibility and available drivers. So it is not completely irrelevant.
