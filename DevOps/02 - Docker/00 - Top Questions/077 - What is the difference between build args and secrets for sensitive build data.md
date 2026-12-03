# What is the difference between build args and secrets for sensitive build data

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-build-args-and-secrets-for-sensitive-build-data

#### **Interviewer:**

What is the difference between using ARG and using BuildKit's secret mounts for sensitive data needed during a build?

#### **Himanshu:**

ARG values are still recorded in the image's build history and can be extracted by anyone with access to that image.

A BuildKit secret mount is available only during the specific RUN step that explicitly requests it and leaves no trace afterward.

#### **Interviewer:**

Can you walk through exactly how you would use a secret mount in a Dockerfile?

#### **Himanshu:**

- RUN --mount=type=secret referencing the secret only within that specific RUN instruction
- The secret's actual value is supplied at build time via docker build --secret
- That value exists only in memory for the duration of that one instruction and is never written to any layer

#### **Interviewer:**

Why can't you just use ARG for something like a private registry token since ARG values do disappear from the final container?

#### **Himanshu:**

Because ARG values are still fully visible in the image's build history.

Docker history can reveal them even though they never made it into the running container's own environment.

Anyone who can pull that image can potentially extract the ARG value from its history.

#### **Interviewer:**

Is there ever a legitimate reason to still use ARG for something sensitive given secret mounts exist?

#### **Himanshu:**

Not really. At this point BuildKit secret mounts are well supported.

There is very little practical reason to fall back to ARG for anything sensitive.

#### **Interviewer:**

Have you migrated a Dockerfile from ARG to secret mounts for something sensitive?

#### **Himanshu:**

Yes. A Dockerfile was using ARG to pass a private registry token needed to install some internal dependencies.

A security review flagged that the token was visible in the image's build history.

Migrating that step to a BuildKit secret mount meant the token was available only during that install step and absent from the final image entirely.
