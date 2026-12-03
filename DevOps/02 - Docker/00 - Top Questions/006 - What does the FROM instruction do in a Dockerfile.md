# What does the FROM instruction do in a Dockerfile

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-does-the-from-instruction-do-in-a-dockerfile

#### **Interviewer:**

What does the FROM instruction do in a Dockerfile?

#### **Himanshu:**

It sets the base image that everything else in the Dockerfile builds on top of.

Every subsequent instruction operates against the filesystem and configuration already present in that base image.

#### **Interviewer:**

What are some common choices for a base image and how would you pick between them?

#### **Himanshu:**

- A full OS image like ubuntu gives you a familiar environment with lots of tools available but results in a larger final image
- A slim variant strips out documentation and non essential packages while keeping the same package manager
- Alpine based images are much smaller and built on musl libc instead of glibc which occasionally causes subtle compatibility issues
- Distroless images contain just the application and its runtime dependencies with no shell and no package manager at all

The right choice depends on how much you value minimal image size against convenience for debugging and package availability.

#### **Interviewer:**

Can you use FROM more than once in a single Dockerfile?

#### **Himanshu:**

Yes. That is exactly what a multi stage build is. Multiple FROM instructions each starting a new build stage.

Only the final stage becomes the resulting image. Earlier stages are typically used for compiling or building something and only their output gets copied into the final stage.

#### **Interviewer:**

Why would you want that separation between build stages instead of just doing everything in one stage?

#### **Himanshu:**

A compiled language needs build tools. A compiler. Headers. Sometimes a full SDK. None of which the running application needs at runtime.

Doing the build in an earlier stage and copying just the compiled binary into a minimal final stage means the final image does not carry all that build tooling weight.

It keeps the image much smaller and reduces its attack surface too since tools that were never meant to run at runtime are not shipped at all.

#### **Interviewer:**

Have you had to reconsider your base image choice because of a real problem it caused?

#### **Himanshu:**

Yes. A Node application on an Alpine base was hitting a subtle DNS resolution bug related to musl libc's different behavior.

Switching to a slim Debian based image instead resolved it immediately. The image ended up somewhat larger but the reliability improvement was worth that tradeoff for that specific service.

It reinforced that the smallest image is not automatically the best choice. Compatibility with your actual runtime matters just as much as raw size.
