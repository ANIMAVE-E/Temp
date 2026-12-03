# What is Docker and what problem does it solve

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-docker-and-what-problem-does-it-solve

#### **Interviewer:**

What is Docker and what problem does it solve?

#### **Himanshu:**

Docker packages an application together with everything it needs to run.

Code. Runtime. Libraries. System tools. All bundled into a single portable unit called an image.

The problem it solves is the classic it works on my machine issue.

#### **Interviewer:**

Can you say more about what that it works on my machine issue looked like before Docker?

#### **Himanshu:**

A developer's laptop might have a slightly different library version. A different OS patch level. A different config than the staging or production server.

Code that ran fine locally would sometimes break in a different environment. The difference was in the environment not the code itself.

Docker removes that ambiguity. The exact same image with the exact same dependencies baked in runs identically wherever it is deployed.

#### **Interviewer:**

How is that different from just documenting setup steps carefully like a detailed README?

#### **Himanshu:**

Documentation can drift out of date. It still relies on someone correctly following every step by hand on their own machine with whatever else happens to already be installed there.

An image is not a set of instructions to follow. It is the actual finished environment already built and frozen. There is no room for a manual step to be skipped.

#### **Interviewer:**

Beyond consistency what other practical benefits come from this?

#### **Himanshu:**

- Fast startup since containers share the host kernel rather than booting a full virtual machine
- Easy horizontal scaling by spinning up more identical containers from the same image
- Simple rollback by redeploying a previous image tag if a new release has a problem
- Isolation between applications running on the same host without the overhead of separate virtual machines

#### **Interviewer:**

Where have you personally seen this consistency save real time?

#### **Himanshu:**

Onboarding a new engineer used to take a full day just getting their local environment set up.

Matching specific versions of a database. A cache. Various services by hand.

With Docker Compose defining that whole stack a new engineer runs one command and has an identical environment within minutes.

That consistency compounds. Fewer environment specific bugs. Faster onboarding. More confidence that what works locally will also work in production.
