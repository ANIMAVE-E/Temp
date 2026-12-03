# What is the difference between docker cp and a bind mount for moving files

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-docker-cp-and-a-bind-mount-for-moving-files

#### **Interviewer:**

What is the difference between docker cp and a bind mount when it comes to moving files into or out of a container?

#### **Himanshu:**

Docker cp does a one time copy of a file or directory at the exact moment you run that specific command.

A bind mount instead creates a live continuously synced view of a host path inside the container.

#### **Interviewer:**

When would you reach for docker cp specifically rather than setting up a bind mount for the same purpose?

#### **Himanshu:**

For a one off need like grabbing a specific log file out of a running container for inspection.

A bind mount needs to be set up when the container is first created. Docker cp works against an already running container at any point.

#### **Interviewer:**

Can you use docker cp against a running container without stopping or restarting it first?

#### **Himanshu:**

Yes and that is exactly one of its key advantages.

- Docker cp from a container to a local path copies data out of the container
- Docker cp from a local path into a container copies data in
- Neither direction requires stopping restarting or recreating the container at all

#### **Interviewer:**

What are the actual practical limitations of docker cp compared to a bind mount?

#### **Himanshu:**

Since it is a one time copy any changes made after that specific copy operation are simply not reflected on the other side.

It is also not suitable for something the application needs to keep actively writing to continuously.

#### **Interviewer:**

Have you used docker cp for a real practical debugging purpose?

#### **Himanshu:**

Yes frequently. Pulling a specific crash dump or a heap snapshot file out of a running container for offline analysis is a common use case.

Anything intended to persist or be reused repeatedly really should go through a proper volume instead.
