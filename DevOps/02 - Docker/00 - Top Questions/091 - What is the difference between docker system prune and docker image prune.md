# What is the difference between docker system prune and docker image prune

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-docker-system-prune-and-docker-image-prune

#### **Interviewer:**

What is the difference between docker system prune and docker image prune?

#### **Himanshu:**

Docker image prune specifically targets images. By default only dangling untagged ones unless you explicitly add -a to broaden it.

Docker system prune is considerably broader removing stopped containers dangling images unused networks and by default the build cache too.

#### **Interviewer:**

Why would you ever specifically want the narrower image prune rather than just always using the broader system prune?

#### **Himanshu:**

When you only want to reclaim image related space without touching anything else.

The narrower more targeted command reduces the actual blast radius of the cleanup operation.

#### **Interviewer:**

What does system prune's default handling of build cache specifically mean for someone relying on cached layers for build speed?

#### **Himanshu:**

Running system prune clears accumulated build cache by default which can slow down the very next build considerably.

- Docker system prune with --volumes goes even further and also removes unused volumes
- A more targeted combination of container prune and image prune avoids touching build cache or volumes at all

#### **Interviewer:**

Given --volumes on system prune is specifically flagged as risky why does that flag even exist?

#### **Himanshu:**

Because there are legitimate situations where you do want a full thorough cleanup.

Decommissioning a host entirely or resetting a disposable development environment back to a clean state.

#### **Interviewer:**

Have you seen someone reach for the broader system prune when the narrower image prune alone would have been safer?

#### **Himanshu:**

Yes. Someone ran a full docker system prune with volumes on a shared development host simply trying to reclaim some disk space.

A teammate had a named volume on that same host holding important test data they had been actively relying on.

Since that incident our team standard is to default to the narrower more targeted prune commands.
