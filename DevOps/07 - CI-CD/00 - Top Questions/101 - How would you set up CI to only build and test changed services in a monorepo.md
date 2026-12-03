# How would you set up CI to only build and test changed services in a monorepo

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-set-up-ci-to-only-build-and-test-changed-services-in-a-monorepo

#### **Interviewer:**

How would you set up CI to only build and test changed services in a monorepo?

#### **Himanshu:**

Diffing the changed files in a push against a dependency graph mapping which service owns which paths.

Only triggering build and test jobs for services that appear affected by that diff rather than running the entire pipeline.

#### **Interviewer:**

What would you use to build and maintain that dependency graph between services?

#### **Himanshu:**

- Build tooling that already understands package dependencies like Bazel Nx or Turborepo
- A simple manually maintained mapping when the monorepo is small enough
- CI native path filters as a simpler starting point before adopting heavier tooling

#### **Interviewer:**

Why might simple path filters be insufficient for a large monorepo with shared libraries?

#### **Himanshu:**

A shared library change would only trigger jobs for services matching that library's own path. Every dependent downstream service could get silently skipped.

That is exactly why dependency aware tooling matters once shared code starts crossing multiple service boundaries.

#### **Interviewer:**

How would you validate that this selective build setup was not silently skipping something it should have run?

#### **Himanshu:**

Running a full build periodically as a safety net and comparing results against what the selective pipeline caught.

Any mismatch would immediately signal the dependency graph needed correcting before it silently missed something real.

#### **Interviewer:**

Have you built this kind of selective CI setup for a real monorepo before?

#### **Himanshu:**

Yes we adopted Nx specifically because it understood our package dependency graph and could correctly compute what was affected by a change.

It cut our CI time down significantly since only affected services triggered builds rather than the entire monorepo running every single time.

We also kept a nightly full build running as a safety net which once caught a dependency the graph had missed.
