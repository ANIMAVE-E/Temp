# What is the difference between an ENV and an ARG instruction

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-an-env-and-an-arg-instruction

#### **Interviewer:**

What is the difference between ENV and ARG in a Dockerfile?

#### **Himanshu:**

ARG defines a build time variable available only during the image build itself. Not in the resulting running container.

ENV defines an environment variable that persists into the final image. Available both during the build and inside any container run from that image.

#### **Interviewer:**

Can you give an example of when you would use ARG specifically rather than ENV?

#### **Himanshu:**

A version number for a dependency you want to install passed in at build time to control exactly which version gets baked into the image.

Once the build finishes that ARG value is gone. It has no effect on the running container at all.

#### **Interviewer:**

Can an ARG value be turned into something the running container can see?

#### **Himanshu:**

Yes. You can reference an ARG's value when setting an ENV.

ARG VERSION followed by ENV APP_VERSION set to that value is a common pattern.

The build time argument sets the value and the environment variable makes that same value visible to the actual running application.

#### **Interviewer:**

Is there a security consideration with ARG since it is meant to be build time only?

#### **Himanshu:**

Yes. ARG values are still visible in the image's build history even if never explicitly carried forward via ENV.

- Docker history can reveal ARG values that were used during the build
- This means ARG should never be used to pass secrets like passwords or API keys
- BuildKit secret mounts exist specifically for that purpose keeping sensitive values out of the image entirely

#### **Interviewer:**

Have you seen ARG misused for something sensitive and what happened?

#### **Himanshu:**

Yes. A Dockerfile used ARG to pass an API key needed to fetch a private package during the build.

That key ended up visible in the image's build history even though it was never carried forward into an ENV.

Anyone with access to that image could extract the key from its layer history.

Switching to a BuildKit secret mount for that specific credential fixed it properly.
