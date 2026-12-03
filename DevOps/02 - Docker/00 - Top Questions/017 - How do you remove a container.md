# How do you remove a container

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-do-you-remove-a-container

#### **Interviewer:**

How do you remove a container?

#### **Himanshu:**

Docker rm followed by the container's name or ID removes a stopped container permanently.

If it is still running you either need to stop it first or use docker rm -f to force removal.

That stops and removes it in one step.

#### **Interviewer:**

What happens to the container's data when it is removed?

#### **Himanshu:**

Its writable layer and anything stored only there is permanently deleted along with the container.

Anything stored in a named volume or a bind mount survives.

That data lives outside the container's own writable layer in storage that exists independently of any specific container's lifecycle.

#### **Interviewer:**

Is docker rm -f generally considered safe to use or should it be avoided in most situations?

#### **Himanshu:**

For a container you intend to discard it is fine.

It is a common convenience for cleaning up during local development.

For a production container forcibly killing it rather than letting it shut down gracefully first can interrupt in flight requests.

It can also skip cleanup logic the application expects to run on a normal shutdown signal.

A graceful stop first is the safer default there.

#### **Interviewer:**

Is there a way to have containers automatically remove themselves once they finish without needing a manual docker rm afterward?

#### **Himanshu:**

Yes. The --rm flag on docker run automatically removes the container as soon as it exits.

This is very commonly used for short lived one off containers.

Running a quick script or a test suite for example where you have no interest in keeping the stopped container around afterward for inspection.

#### **Interviewer:**

Have you run into a situation where removing a container too eagerly caused a problem?

#### **Himanshu:**

Yes. A container using --rm crashed during a debugging session.

It was automatically removed the instant it exited.

The logs and filesystem state at the moment of the crash were gone before anyone could look at them.

For anything actively being debugged dropping --rm temporarily and inspecting the stopped container manually before removing it yourself is a better approach.

It is a reasonable convenience for routine low stakes runs but not for anything you might need to investigate afterward.
