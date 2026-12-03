# What is a Dockerfile

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-dockerfile

#### **Interviewer:**

What is a Dockerfile?

#### **Himanshu:**

A plain text file containing a sequence of instructions that describe how to build a Docker image step by step.

Each instruction like FROM RUN or COPY adds a new layer to the resulting image.

#### **Interviewer:**

Can you walk through a simple example?

#### **Himanshu:**

- FROM sets the base image everything else builds on top of
- COPY brings files from the build context into the image
- RUN executes a command during the build such as installing dependencies
- EXPOSE documents which port the container listens on
- CMD sets the default command that runs when a container starts from this image

Docker processes these top to bottom. It builds up the image one layer at a time in exactly the order they appear in the file.

#### **Interviewer:**

Why does the order of these instructions in the file matter?

#### **Himanshu:**

Because of how Docker's build cache works. Each instruction's layer is cached and reused on the next build if nothing relevant to that instruction has changed.

But the moment one instruction's layer changes every layer after it in the file has to be rebuilt too. Even if those later instructions themselves did not change.

That is why instructions that change rarely like installing system dependencies are usually placed earlier.

Instructions that change often like copying application source code are placed later.

#### **Interviewer:**

Is a Dockerfile meant to be a one time thing you write once or does it need ongoing maintenance?

#### **Himanshu:**

It needs ongoing maintenance just like any other piece of code in the project.

Base image versions need updating for security patches. New build steps get added as the application's dependencies evolve.

Inefficiencies discovered over time like an unnecessarily large final image are worth going back and fixing.

Treating the Dockerfile as a first class part of the codebase reviewed in pull requests tends to produce much healthier images over the life of a project.

#### **Interviewer:**

Have you had to go back and meaningfully rework a Dockerfile after it was already in production use?

#### **Himanshu:**

Yes. An early Dockerfile for one of our services copied the entire project directory in before installing dependencies.

Every single code change invalidated the dependency install layer and forced a full reinstall on every build.

Reordering it to copy just the dependency manifest first then install dependencies then copy the rest of the source code cut build times down significantly.

Dependency installation could now stay cached across most code changes.

That reordering fix is a good example of why understanding the underlying caching model matters when writing a Dockerfile.
