# What is a multi stage build and why is it useful

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-multi-stage-build-and-why-is-it-useful

#### **Interviewer:**

What is a multi stage build and why is it useful?

#### **Himanshu:**

A Dockerfile with more than one FROM instruction each starting a separate build stage.

Only the final stage becomes the actual resulting image.

Earlier stages are typically used to compile or build something with just their output copied into the final stage.

#### **Interviewer:**

What problem does that solve compared to doing everything in a single stage?

#### **Himanshu:**

A build usually needs tools the running application never needs at runtime. A compiler. Build dependencies. Sometimes an entire SDK.

Without multi stage builds all of that tooling ends up baked permanently into the final image making it much larger than necessary.

It also gives an attacker a larger surface if that image were ever compromised.

#### **Interviewer:**

Can you walk through a concrete example of a multi stage Dockerfile?

#### **Himanshu:**

- Stage one uses a full SDK image copies source code in and runs the build command producing a compiled binary
- Stage two uses a minimal runtime base image and copies just the compiled output needed to run the application
- The final image contains only the runtime base plus that compiled output with none of the SDK from stage one

The result is a final image that can be dramatically smaller than one built the naive single stage way.

#### **Interviewer:**

How much of a difference does this make in practice size wise?

#### **Himanshu:**

It varies a lot by language and toolchain but the difference is often substantial.

A Go application built with a full SDK image single stage might be hundreds of megabytes.

The same binary in a multi stage build against a minimal base can end up under twenty megabytes.

For interpreted languages the gap is usually smaller since you still need some runtime present in the final stage.

#### **Interviewer:**

Have you converted a real Dockerfile from single stage to multi stage and what was the actual measured improvement?

#### **Himanshu:**

Yes. A service's Dockerfile was building and running from the same full SDK based image.

Resulting in an image over a gigabyte in size.

Splitting it into a build stage and a minimal runtime stage brought the final image down to under a hundred megabytes.

That noticeably sped up both image pulls in CI and container startup time in production.

Less data had to move over the network and less filesystem had to be prepared before the container could start.
