# How do you run a container as a non root user

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-do-you-run-a-container-as-a-non-root-user

#### **Interviewer:**

How do you run a container as a non root user?

#### **Himanshu:**

The USER instruction in the Dockerfile sets which user subsequent instructions run as.

Which user the container itself runs as by default when started.

Most base images default to root unless a Dockerfile explicitly overrides that.

#### **Interviewer:**

Can you walk through what that looks like in a Dockerfile from a base image that only has root by default?

#### **Himanshu:**

- RUN a command to create a new user and group since many minimal base images do not include one out of the box
- Set ownership of any directories the application needs to read or write to that new user
- USER switching to that user for everything after it including the actual final running container

Any RUN instruction after the USER line executes as that non root user not as root.

#### **Interviewer:**

What issues commonly come up the first time someone does this that they were not expecting?

#### **Himanshu:**

Permission errors are the most common one.

The application trying to write to a directory that is still owned by root since ownership was never explicitly changed.

Binding to a privileged port below 1024 is another since a non root user cannot do that without an explicitly granted capability.

#### **Interviewer:**

How would you solve that privileged port problem for a non root container?

#### **Himanshu:**

Have the application listen on a higher unprivileged port like 8080 instead.

Handle the actual port 80 mapping at the load balancer or reverse proxy layer in front of it outside the container entirely.

Granting the specific CAP_NET_BIND_SERVICE capability is an alternative but changing the listening port is usually simpler and more portable.

#### **Interviewer:**

Have you gone through switching a real service to run as non root and what specifically broke the first time?

#### **Himanshu:**

Yes. A service switched to a non root user immediately failed to start.

It was trying to write log files to a directory that was still owned by root from the base image's default state.

Explicitly changing ownership of that specific log directory before the USER switch fixed it.
