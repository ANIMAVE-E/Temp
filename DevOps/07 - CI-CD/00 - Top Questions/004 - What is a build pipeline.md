# What is a build pipeline

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-build-pipeline

#### **Interviewer:**

What is a build pipeline?

#### **Himanshu:**

An automated sequence of steps that compiles tests and packages code into a deployable artifact.

It runs the same way every time. Removing the variability that comes from a human manually performing those same steps by hand.

#### **Interviewer:**

What are the actual typical stages you would find in a well structured build pipeline?

#### **Himanshu:**

- Fetching the source code from version control
- Compiling or building the actual application code
- Running automated tests against that build
- Packaging the result into a deployable artifact

#### **Interviewer:**

Why does a build pipeline need to run consistently the exact same way every single time rather than allowing some flexibility?

#### **Himanshu:**

Because consistency is exactly what makes the resulting artifact trustworthy. A build that behaves differently depending on who or what triggered it undermines that trust entirely.

Any variability in the build process introduces real uncertainty about whether the resulting artifact reflects what the source code was truly meant to produce.

#### **Interviewer:**

What would happen if a build pipeline's steps were not properly isolated from the specific machine running them?

#### **Himanshu:**

You could get different results depending on what happened to already be installed on that specific machine. A classic works on my machine problem at the pipeline level.

This is exactly why build pipelines typically run in clean isolated environments like fresh containers rather than depending on whatever state happens to already exist on a shared machine.

#### **Interviewer:**

Have you debugged a real build pipeline inconsistency traced back to environment differences between runs?

#### **Himanshu:**

Yes a build occasionally produced different results depending on which specific runner machine happened to execute it. Traced back to a stale cached dependency left over from an earlier unrelated build.

Moving to clean isolated containers for every single build run eliminated that inconsistency completely since nothing could persist between separate build runs anymore.

It reinforced why proper isolation between build runs matters. Not just as a theoretical best practice but as something that prevents real confusing bugs.
