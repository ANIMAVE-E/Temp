# What is .dockerignore used for

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-dockerignore-used-for

#### **Interviewer:**

What is.dockerignore used for?

#### **Himanshu:**

It excludes specified files and directories from the build context before that context is sent to the Docker daemon.

It works the same way.gitignore does.

#### **Interviewer:**

Why does excluding files from the build context specifically matter beyond just build speed?

#### **Himanshu:**

A leaner build context transfers faster which matters especially for a remote build server.

The bigger concern is usually what ends up accessible during the build.

A broad wildcard COPY instruction can accidentally pick up something sensitive that was never meant to be included.

#### **Interviewer:**

What kinds of things should typically go into a.dockerignore file?

#### **Himanshu:**

- .git since version control history has no reason to ever be inside a build context
- Node_modules or other dependency directories that get freshly installed during the actual build
- Local env files and any local secrets which should never risk ending up baked into an image layer
- Build artifacts and logs left over from previous local builds

#### **Interviewer:**

Does.dockerignore behave any differently for BuildKit compared to the legacy builder?

#### **Himanshu:**

The core syntax and behavior are essentially the same.

BuildKit is generally more efficient about how it processes the build context and gives clearer errors when a referenced file has been excluded.

#### **Interviewer:**

Have you personally seen a real problem caused by a missing or incomplete.dockerignore file?

#### **Himanshu:**

Yes. A Dockerfile without a proper.dockerignore accidentally picked up a local.env file containing real credentials.

A broad COPY instruction picked it up and baked it directly into an image layer that was then pushed to a registry.

The credentials had to be treated as compromised and rotated immediately.

After that incident a properly maintained.dockerignore became a required checked in part of every new service's Dockerfile setup.
