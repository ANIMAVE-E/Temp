# How would you design a Dockerfile for a compiled language versus an interpreted one

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-design-a-dockerfile-for-a-compiled-language-versus-an-interpreted-one

#### **Interviewer:**

How would you design a Dockerfile differently for a compiled language versus an interpreted one?

#### **Himanshu:**

A compiled language benefits enormously from a multi stage build.

An interpreted language generally needs the actual interpreter present in the final image too since source code is what runs.

#### **Interviewer:**

Can you walk through what that difference looks like comparing something like Go against something like Python?

#### **Himanshu:**

- Go compiles into a single static binary and the final stage can be an extremely minimal base
- Python needs the actual interpreter installed plus whatever dependencies the application requires

This is exactly why compiled language images can end up dramatically smaller than interpreted language images.

#### **Interviewer:**

Are there still real meaningful image optimization techniques available for interpreted languages?

#### **Himanshu:**

Yes definitely. Even though you cannot strip the interpreter itself away you can still separate build only dependencies from runtime dependencies.

A Python application with dependencies that require compilation can still use a multi stage build.

#### **Interviewer:**

Does dependency caching strategy also differ meaningfully between compiled and interpreted languages in a Dockerfile?

#### **Himanshu:**

The general underlying principle stays exactly the same. Copy just the dependency manifest first and install dependencies before copying source code.

The specific manifest file itself differs but the underlying caching strategy stays identical across every language.

#### **Interviewer:**

Have you had to design Dockerfiles for both a compiled and an interpreted service and did you learn anything different?

#### **Himanshu:**

Yes. A Go service and a Python service on our team ended up with dramatically different final image sizes.

The Go service landed under twenty megabytes while the Python service landed around 150 even after careful optimization.
