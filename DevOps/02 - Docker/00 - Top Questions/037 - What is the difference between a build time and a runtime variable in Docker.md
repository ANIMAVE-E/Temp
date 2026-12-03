# What is the difference between a build time and a runtime variable in Docker

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-a-build-time-and-a-runtime-variable-in-docker

#### **Interviewer:**

What is the difference between a build time and a runtime variable in Docker?

#### **Himanshu:**

A build time variable set via ARG only affects how the image itself is constructed.

It has no effect on a container after the image is built.

A runtime variable typically passed with -e on docker run affects the behavior of the actual running container.

It can be changed without rebuilding the image at all.

#### **Interviewer:**

Why does that distinction matter when designing how an application gets configured?

#### **Himanshu:**

Anything baked in at build time is fixed for that specific image. Changing it means building a whole new image.

Anything supplied at runtime can differ per environment without needing a separate image for each variation.

The exact same image can run in staging with one set of runtime config and in production with another.

#### **Interviewer:**

Can you give an example of a value that should clearly be build time versus one that should clearly be runtime?

#### **Himanshu:**

- A specific dependency version to install during the build is naturally build time
- A database connection string is naturally runtime since the same image should point at different databases
- A feature flag that differs by environment is runtime so the same tested image can behave differently without a rebuild

#### **Interviewer:**

What would go wrong if a value like a database connection string were baked in at build time instead?

#### **Himanshu:**

You would need a completely separate image build for every single environment purely to point at different backend URLs.

It also means credentials would end up baked into the image itself visible in its layers.

That is both a security risk and operationally painful since rotating a credential would require rebuilding the image.

#### **Interviewer:**

Have you had to fix a case where something was wrongly baked in as build time when it should have been runtime?

#### **Himanshu:**

Yes. An early service had its API base URL hardcoded via ARG at build time.

A completely separate image had to be built for staging versus production purely to point at different backend URLs.

Moving that URL to a runtime environment variable instead let us build one image and promote that exact same tested image straight to production.
