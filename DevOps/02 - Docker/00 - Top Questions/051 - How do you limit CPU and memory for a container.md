# How do you limit CPU and memory for a container

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-do-you-limit-cpu-and-memory-for-a-container

#### **Interviewer:**

How do you limit CPU and memory for a Docker container?

#### **Himanshu:**

--memory sets a hard memory ceiling and --cpus sets a CPU limit both specified directly on docker run.

Under the hood these translate directly into cgroup settings applied to the container's own cgroup by the Docker daemon.

#### **Interviewer:**

Can you walk through a concrete example of setting both?

#### **Himanshu:**

Docker run with --memory 512m and --cpus 1.5 limits that container to 512 megabytes of memory and one and a half CPU cores.

The CPU value does not have to be a whole number.

The kernel enforces it by throttling the container once it exceeds that over any given period.

#### **Interviewer:**

What happens if the container tries to use more memory than its limit allows?

#### **Himanshu:**

The kernel's OOM killer targets a process within that container's cgroup once the limit is exceeded and terminates it.

This usually shows up as the container exiting with code 137.

Docker inspect will show OOMKilled as true in the container's state.

#### **Interviewer:**

Why would you deliberately set these limits rather than letting containers use whatever resources they need?

#### **Himanshu:**

- Prevents one runaway or leaking container from starving every other container on the same host
- Makes resource usage predictable which matters a lot for capacity planning across a fleet
- Surfaces bugs like a memory leak faster since the container hits its limit and gets killed

#### **Interviewer:**

Have you had to tune these limits after seeing a real problem in production?

#### **Himanshu:**

Yes. A service had no explicit memory limit at all.

A memory leak in it slowly consumed the entire host's memory over several hours degrading every other container running on that host.

Setting an explicit memory limit on it meant only that one specific container was killed and restarted the next time that same leak occurred.
