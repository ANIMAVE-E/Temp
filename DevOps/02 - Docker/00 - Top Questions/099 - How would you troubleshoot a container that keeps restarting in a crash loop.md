# How would you troubleshoot a container that keeps restarting in a crash loop

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-troubleshoot-a-container-that-keeps-restarting-in-a-crash-loop

#### **Interviewer:**

How would you troubleshoot a container that is stuck in a restart crash loop?

#### **Himanshu:**

Docker logs first but specifically checking the logs from the container's previous run not just its current one.

A container that has already restarted may have very little logged yet in its brand new current instance.

#### **Interviewer:**

What is the most common general category of cause for a crash loop like this?

#### **Himanshu:**

- The application itself crashing immediately on startup due to a bug
- A missing or incorrect required configuration causing the application to fail its own startup validation
- A dependency being unreachable and the application choosing to crash rather than retry gracefully
- A resource limit being hit almost immediately with an OOM kill right at startup

#### **Interviewer:**

If the restart policy keeps the container endlessly retrying does that make diagnosis harder in practice?

#### **Himanshu:**

It can especially if the restart happens so quickly that useful log output gets lost before you have a real chance to capture it.

Temporarily overriding the restart policy to prevent the automatic restart while you actively investigate is often a useful diagnostic technique.

#### **Interviewer:**

How would you distinguish between an application bug causing the crash versus a missing dependency being the real cause?

#### **Himanshu:**

The actual error message in the logs usually tells you fairly directly.

A connection refused error strongly points at a missing or unreachable dependency.

A stack trace pointing at a specific line deep within the application's own code more strongly suggests a application bug.

#### **Interviewer:**

Have you debugged a real crash loop and what turned out to be the root cause?

#### **Himanshu:**

Yes. A service was crash looping right after a deploy and the logs showed a connection refused error against its database.

It initially looked exactly like a database outage on the surface.

It turned out a configuration change in that same deploy had accidentally pointed the application at the entirely wrong database hostname.
