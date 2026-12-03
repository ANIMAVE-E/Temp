# What is the difference between graceful shutdown and a forced container kill

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-graceful-shutdown-and-a-forced-container-kill

#### **Interviewer:**

What is the difference between a graceful shutdown and a forced kill for a container?

#### **Himanshu:**

A graceful shutdown sends SIGTERM first giving the process a chance to clean up and exit on its own within a grace period.

A forced kill sends SIGKILL directly terminating the process immediately with no opportunity for cleanup.

#### **Interviewer:**

How do you trigger each of these with Docker directly?

#### **Himanshu:**

Docker stop attempts a graceful shutdown. SIGTERM first then SIGKILL automatically if the process has not exited by the time the timeout expires.

Docker kill sends SIGKILL immediately by default skipping the graceful attempt entirely.

#### **Interviewer:**

Why would you ever deliberately want a forced kill rather than always going through the graceful path?

#### **Himanshu:**

If a process is hung and will never respond meaningfully to SIGTERM anyway.

Waiting out the full grace period before it gets killed regardless just wastes time for no real benefit.

Going straight to SIGKILL gets you to the same eventual outcome faster.

But that should be the exception you reach for deliberately not the default way containers are normally stopped.

#### **Interviewer:**

What determines how long Docker waits during a graceful stop before falling back to a forced kill?

#### **Himanshu:**

The -t flag on docker stop controls the grace period defaulting to ten seconds if not specified explicitly.

An application that needs longer to drain in flight work should have that timeout configured to match its real needs.

#### **Interviewer:**

Have you had to tune that grace period timeout for a real application's actual needs?

#### **Himanshu:**

Yes. A service processing occasionally long running background jobs needed more than the default ten seconds to finish a job cleanly before exiting.

Increasing the stop timeout to thirty seconds specifically for that service gave it enough time to finish or safely checkpoint its current work.

Rather than being killed mid job and potentially leaving it in a inconsistent state.
