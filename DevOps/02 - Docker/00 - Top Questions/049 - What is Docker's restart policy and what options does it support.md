# What is Docker's restart policy and what options does it support

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-dockers-restart-policy-and-what-options-does-it-support

#### **Interviewer:**

What is a Docker restart policy and what options does it support?

#### **Himanshu:**

It tells the Docker daemon what to do when a container exits. Whether and how to automatically restart it.

- No is the default and never restarts automatically
- On-failure restarts only if the container exited with a non zero exit code optionally limited to a maximum number of retries
- Always restarts regardless of exit code even if it was stopped manually unless explicitly stopped again after that
- Unless-stopped is similar to always but respects an explicit manual stop

#### **Interviewer:**

What is the practical difference between always and unless-stopped since they sound quite similar?

#### **Himanshu:**

The difference shows up specifically around the Docker daemon itself restarting like from a host reboot.

A container set to always will restart when the daemon comes back up even if it had been manually stopped before that reboot.

Unless-stopped remembers that manual stop and will not restart it automatically after a daemon restart.

#### **Interviewer:**

Which restart policy would you typically use for a long running production service?

#### **Himanshu:**

Unless-stopped is usually the right default for most production services.

It gives you automatic recovery from a crash but still respects an intentional deliberate stop.

Always can be appropriate for something that should never be stopped under any circumstance.

#### **Interviewer:**

Is a restart policy alone enough to guarantee reliability or does it have real limitations?

#### **Himanshu:**

It has real limitations. It only restarts a container that has exited.

It does nothing at all for a container that is still technically running but is hung or deadlocked while never exiting.

That gap is exactly why a proper HEALTHCHECK combined with an orchestrator gives you meaningfully more robust automatic recovery.

#### **Interviewer:**

Have you had to pick between these restart policies for a real service and what drove that decision?

#### **Himanshu:**

Yes. A background worker process occasionally crashed on unusual unhandled input.

On-failure with a retry limit was the right fit. It recovered automatically without needing a human to intervene.

A separate always on API service used unless-stopped instead since it needed to keep running continuously.
