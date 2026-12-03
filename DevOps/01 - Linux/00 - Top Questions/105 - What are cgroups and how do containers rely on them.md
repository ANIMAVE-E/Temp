# What are cgroups and how do containers rely on them

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-are-cgroups-and-how-do-containers-rely-on-them

#### **Interviewer:**

What are cgroups?

#### **Himanshu:**

Control groups cgroups for short let the kernel limit and account for resource usage of a group of processes.

CPU memory disk IO and network can all be constrained per group.

#### **Interviewer:**

How does a container use cgroups under the hood?

#### **Himanshu:**

When you set a memory or CPU limit on a container the container runtime creates a cgroup for it.

Every process inside that container gets placed into that cgroup.

The kernel then enforces the limit directly. If the container tries to use more memory than allowed the kernel steps in usually by invoking the OOM killer.

#### **Interviewer:**

What is the difference between cgroups v1 and v2?

#### **Himanshu:**

V1 had a separate hierarchy per resource controller. CPU memory and IO each had their own tree.

V2 unifies all of that into a single hierarchy which is simpler to reason about and avoids some ordering issues v1 had between controllers.

Most modern distros and container runtimes default to v2 now.

#### **Interviewer:**

Have you had to debug a container hitting its cgroup limits in production?

#### **Himanshu:**

Yes a service kept restarting and the logs showed nothing obviously wrong.

Checking the container's exit code showed 137 which is the classic signature of a SIGKILL from the OOM killer.

The container's memory limit was set too low for a recent traffic increase. Raising it and adding a memory usage alert before hitting the limit fixed it.

#### **Interviewer:**

How would you inspect cgroup limits and current usage directly on a host outside of a container tool?

#### **Himanshu:**

On cgroups v2 the values live under sys fs cgroup for the relevant group.

Files like memory.max and memory.current show the limit and live usage.

- Memory.max shows the configured memory ceiling for that cgroup
- Memory.current shows current usage against that ceiling
- Cpu.max shows the CPU quota and period for that cgroup
- Io.stat shows disk IO usage broken down per device

Reading these directly is useful when a container runtime's own reporting is not showing the full picture.
