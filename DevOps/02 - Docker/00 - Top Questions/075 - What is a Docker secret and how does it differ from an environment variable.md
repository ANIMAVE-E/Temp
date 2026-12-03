# What is a Docker secret and how does it differ from an environment variable

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-docker-secret-and-how-does-it-differ-from-an-environment-variable

#### **Interviewer:**

What is a Docker secret and how does it differ from a plain environment variable?

#### **Himanshu:**

A Docker secret available in Swarm mode is sensitive data managed and stored encrypted by Swarm's own manager nodes.

It is made available to a service only as a file mounted inside the container not through the environment.

An environment variable is just plain text visible to anything that can inspect the container's configuration.

#### **Interviewer:**

Why does delivering a secret as a mounted file rather than through the environment matter for security?

#### **Himanshu:**

Environment variables are more broadly exposed than people often realize.

They can show up in docker inspect output or in crash dumps when something logs its full environment for debugging.

A secret mounted as a file at a specific path is more contained.

#### **Interviewer:**

How does a secret's data stay protected while it is stored within the Swarm cluster?

#### **Himanshu:**

- Secrets are encrypted at rest within Swarm's internal Raft log
- They are only ever transmitted to a node over an already mutually authenticated encrypted TLS connection
- A secret is only delivered to a node that has a service scheduled to use it

#### **Interviewer:**

Is this Swarm secrets mechanism the same thing as a Kubernetes Secret or are they different systems?

#### **Himanshu:**

They are conceptually quite similar. Both aim to solve the same underlying problem.

A base unencrypted Kubernetes Secret is arguably not dramatically more secure than an environment variable unless etcd encryption is specifically enabled.

Swarm secrets are encrypted at rest by default without needing that extra configuration step.

#### **Interviewer:**

Have you migrated a service from environment variable based secrets to Docker's proper secrets mechanism?

#### **Himanshu:**

Yes. A security review flagged that a database password was being passed as a plain environment variable visible in plain text in docker inspect output.

Migrating it to a Docker secret meant that password was now encrypted at rest and delivered only to the specific service that needed it.
