# What is a build context in Docker

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-build-context-in-docker

#### **Interviewer:**

What is a build context in Docker?

#### **Himanshu:**

It is the set of files and directories sent to the Docker daemon when you run a build.

Typically the directory you specify at the end of a docker build command.

Everything the Dockerfile's COPY and ADD instructions can reference has to come from within that context.

#### **Interviewer:**

Why can't a Dockerfile just reference a file from anywhere on the filesystem outside the build context?

#### **Himanshu:**

Because the build can happen on a completely different machine than the one you are running the docker build command from.

A remote build server for example.

The Docker client packages up the build context and sends it to the daemon which might not even be on the same machine.

Anything the Dockerfile needs has to be included in that context. Nothing implicit from the local filesystem carries over.

#### **Interviewer:**

Does the size of the build context matter for build performance?

#### **Himanshu:**

Yes. A large build context takes longer to transmit to the daemon even for files the Dockerfile never uses.

A common mistake is running docker build from a directory containing large unrelated files like node_modules log files or.git history.

All of that gets sent to the daemon even if nothing in the Dockerfile references it.

#### **Interviewer:**

How would you control what ends up in the build context?

#### **Himanshu:**

A.dockerignore file works the same way as.gitignore. It excludes specified patterns from the build context before it even gets sent to the daemon.

- .git since version control history is never needed inside the image
- Node_modules or other dependency directories that get reinstalled fresh during the build anyway
- Local env files and secrets which should never end up baked into an image layer
- Build artifacts and logs from previous local builds

#### **Interviewer:**

Have you seen a build context issue cause a real problem beyond just slow builds?

#### **Himanshu:**

Yes. A Dockerfile without a.dockerignore accidentally included a local.env file containing real credentials in the build context.

A COPY instruction that used a broad wildcard picked it up and baked it directly into an image layer.

That image had already been pushed to a registry before anyone noticed. The credentials had to be treated as compromised and rotated immediately.

After that incident a.dockerignore excluding env files and secrets became a mandatory part of our Dockerfile template checked in code review for every new service.
