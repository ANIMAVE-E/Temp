# How would you reduce the feedback loop time for developers in a large monorepo

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-reduce-the-feedback-loop-time-for-developers-in-a-large-monorepo

#### **Interviewer:**

How would you reduce the feedback loop time for developers working in a large monorepo?

#### **Himanshu:**

Building and testing only the affected services for a given change rather than rebuilding the entire monorepo on every single push.

Combining that with aggressive caching and parallelization across whatever needs to run.

#### **Interviewer:**

How would you determine which services need to be built and tested for a given change?

#### **Himanshu:**

- Mapping dependency graphs between packages and services ahead of time
- Diffing changed files against that graph to find what got affected
- Only triggering builds and tests for that affected subset

#### **Interviewer:**

What would go wrong if that dependency graph was incomplete or out of date?

#### **Himanshu:**

A affected service could get skipped entirely. Its tests would never run and a real regression could slip through undetected.

That risk is exactly why the dependency graph needs to stay accurate and why teams often run a fuller periodic build as a safety net.

#### **Interviewer:**

Would you apply this selective build and test approach to every single change or only certain kinds of changes?

#### **Himanshu:**

Every change benefits from it since the entire point is scoping work down to what changed rather than rebuilding everything blindly.

Even a tiny change to a shared library would still correctly trigger every service that depends on it through that dependency graph.

#### **Interviewer:**

Have you implemented this kind of selective feedback loop optimization in a real large monorepo?

#### **Himanshu:**

Yes our monorepo had grown large enough that every push was rebuilding and testing every service regardless of what changed.

We built a dependency graph and wired the pipeline to only build and test affected services which cut feedback time down significantly.

Developers noticed the difference immediately since a small isolated change no longer waited behind an entire unrelated monorepo build.
