# What is the difference between a volume and a bind mount

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-a-volume-and-a-bind-mount

#### **Interviewer:**

What is the difference between a Docker volume and a bind mount?

#### **Himanshu:**

A volume is storage fully managed by Docker itself living in a location Docker controls.

A bind mount instead maps a specific existing path on the host filesystem directly into the container.

It is not managed by Docker at all. It is just an existing host directory made visible inside the container.

#### **Interviewer:**

Given both let you persist data outside the container when would you choose one over the other?

#### **Himanshu:**

Volumes are generally the better choice for data the application itself owns and manages.

Database files. Uploaded content. Anything Docker should be responsible for the lifecycle of.

Bind mounts are better when you need direct access to a specific existing host path.

Sharing your local source code into a container during development for example so edits made on the host are immediately reflected inside the running container.

#### **Interviewer:**

Why would a volume be preferred over a bind mount for something like database storage specifically?

#### **Himanshu:**

Portability is a big part of it. A volume is not tied to a specific host filesystem path or layout.

That matters if a container needs to move between different hosts or environments.

Docker also manages volume permissions and driver behavior more consistently.

A bind mount inherits whatever permission quirks the host filesystem already has which can behave differently across different host operating systems.

#### **Interviewer:**

Can you say more about that cross platform permission difference with bind mounts?

#### **Himanshu:**

On native Linux a bind mount's file ownership maps directly to actual host user and group IDs which is straightforward.

On Docker Desktop running inside a virtual machine layer bind mount performance and permission handling can behave noticeably differently.

This is part of why development environment behavior with bind mounts does not always perfectly predict production behavior.

#### **Interviewer:**

Have you had to switch between these two approaches for a real reason?

#### **Himanshu:**

Yes. A local development setup used bind mounts for hot reloading source code changes which worked well for that specific purpose.

An early attempt to reuse that exact same bind mount approach for a production database deployment caused subtle permission issues that had never shown up in development.

Switching production specifically to a named volume for the database resolved it immediately.
