# What is a Docker image

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-docker-image

#### **Interviewer:**

What is a Docker image?

#### **Himanshu:**

It is a read only template containing everything needed to run an application.

Application code. A runtime. Libraries. Environment variables. Default configuration.

A container is what you get when you run that image. The image itself is just the static blueprint.

#### **Interviewer:**

How is an image structured internally?

#### **Himanshu:**

As a stack of layers. Each layer represents the filesystem changes from the instruction that created it.

These layers are stacked and merged together at runtime by a union filesystem. It presents a single unified view of the filesystem to whatever is running inside the container.

#### **Interviewer:**

Why does building an image as layers rather than as one single flat filesystem matter?

#### **Himanshu:**

Layers can be shared and cached across images. If two images both start from the same base image that base layer is stored once and reused not duplicated.

It also makes builds faster. Docker can reuse cached layers for any instruction that has not changed since the last build.

It makes pulling images over the network more efficient too. A host that already has a particular base layer cached does not need to download it again for a new image that shares that same base.

#### **Interviewer:**

Where does an image come from? How is one created?

#### **Himanshu:**

- Building from a Dockerfile which describes how to assemble the image step by step
- Pulling a pre-built image from a registry like Docker Hub or a private registry
- Committing a running container's current state into a new image though this is rarely the right approach beyond quick debugging

Building from a Dockerfile is by far the standard repeatable way to produce images for anything going into production.

#### **Interviewer:**

Why would committing a running container into an image be discouraged for production use?

#### **Himanshu:**

It captures whatever ad hoc state that container happens to be in at that exact moment. That is not reproducible or reviewable the way a Dockerfile is.

A Dockerfile is version controlled readable and rebuildable from scratch by anyone on the team.

A committed container image is essentially an opaque snapshot with no clear record of how it got that way.

For debugging a one off issue quickly it is fine. Anything that needs to be maintained going forward should go through a proper Dockerfile.
