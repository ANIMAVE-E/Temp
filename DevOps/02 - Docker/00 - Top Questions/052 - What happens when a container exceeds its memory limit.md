# What happens when a container exceeds its memory limit

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-happens-when-a-container-exceeds-its-memory-limit

#### **Interviewer:**

What happens when a container exceeds its configured memory limit?

#### **Himanshu:**

The kernel's OOM killer intervenes targeting a process inside that container's cgroup and terminating it forcibly.

Typically the container's main process.

Once the main process is killed this way the container itself exits generally showing exit code 137.

#### **Interviewer:**

Is there any warning before that happens or does it just happen abruptly?

#### **Himanshu:**

It happens quite abruptly from the application's own point of view.

There is no graceful warning or a chance to clean up before the OOM kill occurs.

The kernel is reacting to an immediate resource exhaustion condition. This is a hard forced termination not a negotiated shutdown.

#### **Interviewer:**

How would you confirm after the fact that a container died from hitting its memory limit rather than some other kind of crash?

#### **Himanshu:**

Docker inspect on the stopped container shows an OOMKilled field in its state.

True specifically indicates it was killed for exceeding memory as opposed to some other kind of failure.

Dmesg on the host also typically shows a kernel log entry naming the specific process the OOM killer targeted.

#### **Interviewer:**

If a container keeps getting OOM killed repeatedly what would you investigate to fix it?

#### **Himanshu:**

- Whether the memory limit is too low for the application's real legitimate needs
- Whether there is an actual memory leak in which case raising the limit would only delay the same failure
- Whether a sudden change in traffic is pushing memory usage unusually high

#### **Interviewer:**

Have you had to make that distinction between a leak and a limit that was simply too tight for a real service?

#### **Himanshu:**

Yes. A service was repeatedly hitting its memory limit and raising the limit did stop the immediate OOM kills.

Watching memory usage over the following days showed it was still slowly climbing just at a slower rate against the new higher limit.

That confirmed it was a leak not just a limit that had been set too conservatively.
