# What is the difference between docker build and docker run

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-docker-build-and-docker-run

#### **Interviewer:**

What is the difference between docker build and docker run?

#### **Himanshu:**

Docker build creates an image from a Dockerfile. It is a build time operation.

Docker run creates and starts a container from an existing image. It is a runtime operation.

#### **Interviewer:**

Can you walk through what happens during each of these separately?

#### **Himanshu:**

Docker build reads the Dockerfile and executes each instruction in sequence.

It produces a new image made up of the resulting layers tagged with whatever name you specify.

Docker run takes that image or any existing image and creates a new container from it with a fresh writable layer.

It sets up its networking and any specified volume mounts and starts the container's main process running.

#### **Interviewer:**

Does docker run ever also involve building anything or is it strictly separate from docker build?

#### **Himanshu:**

It is strictly separate. Docker run only works with an image that already exists.

Either built locally or pulled from a registry.

If you run docker run against an image tag that is not present locally Docker will attempt to pull it from a registry first.

That pull is not the same thing as a build. It is just fetching an already built image not constructing one from a Dockerfile.

#### **Interviewer:**

Why does this separation between build and run matter operationally?

#### **Himanshu:**

It lets you build an image once and run it many times potentially on completely different machines without rebuilding for each run.

It also means the build step which can be slow only needs to happen when the Dockerfile or its inputs change.

Starting and stopping containers from an already built image is fast and can happen constantly. Scaling up and down. Restarting after a crash. Without ever touching the build process at all.

#### **Interviewer:**

Have you seen someone conflate build and run in a way that caused a real problem in CI for example?

#### **Himanshu:**

Yes. An early CI pipeline was rebuilding the image on every single deploy step.

Even ones that just needed to restart an already deployed already built image on a different environment.

That meant every deploy paid the full build cost again unnecessarily when it should have just pulled the already built already tested image and run it fresh.

Separating build once then run or redeploy that same built image across environments cut deploy time down significantly.

It also meant we were testing and deploying the exact same artifact rather than risking a slightly different rebuild at each stage.
