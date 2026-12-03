# How does a multi stage build reduce final image size

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-does-a-multi-stage-build-reduce-final-image-size

#### **Interviewer:**

How exactly does a multi stage build reduce the final image size?

#### **Himanshu:**

By only carrying forward what you explicitly COPY --from into the final stage.

Everything else from earlier stages is left behind entirely.

The build tools and intermediate files used in an earlier stage never become part of the final image's layers at all.

#### **Interviewer:**

Is it accurate to say the earlier stages just do not exist in the final image or is there some trace left behind?

#### **Himanshu:**

They do not exist in the final image. Each stage produces its own separate independent set of layers.

Only the final stage's layers plus whatever was explicitly copied in from earlier stages make up the image that gets tagged and pushed.

The intermediate stages are discarded entirely once the build finishes.

#### **Interviewer:**

What is the actual difference in layer composition between a single stage build and a multi stage one?

#### **Himanshu:**

A single stage build accumulates every single instruction's layer in order all in the same image.

- Even if you delete build tools in a later RUN instruction their installation layer still exists earlier in the image
- A multi stage build starts the final stage completely fresh from a clean minimal base
- Only an explicit COPY --from pulls specific files across from an earlier stage

That is the real mechanical reason it produces a smaller image.

#### **Interviewer:**

Are there any tradeoffs to using multi stage builds or is it strictly better than a single stage build?

#### **Himanshu:**

The main tradeoff is build complexity.

A multi stage Dockerfile is a bit more involved to write and reason about than a simple single stage one.

Build time itself is usually comparable or sometimes slightly better since Docker can still cache each stage's layers independently.

#### **Interviewer:**

Have you seen someone write a multi stage Dockerfile incorrectly in a way that lost the size benefit?

#### **Himanshu:**

Yes. Someone wrote what looked like a multi stage Dockerfile with two FROM instructions.

They set the final stage's base image to the same full SDK image as the build stage rather than a minimal runtime image.

The final image ended up nearly as large as a single stage build would have been.

Fixing the final stage's FROM to point at a proper minimal runtime base delivered the size reduction that had originally been expected.
