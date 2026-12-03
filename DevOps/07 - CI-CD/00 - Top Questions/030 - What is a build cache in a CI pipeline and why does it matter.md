# What is a build cache in a CI pipeline and why does it matter

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-build-cache-in-a-ci-pipeline-and-why-does-it-matter

#### **Interviewer:**

What is a build cache in a CI pipeline and why does it matter?

#### **Himanshu:**

Storing intermediate outputs like downloaded dependencies between separate pipeline runs so later runs do not need to redo that same work from scratch.

It matters because dependency downloads and certain build steps can be some of the slowest parts of a pipeline. Caching avoids repeating that cost unnecessarily.

#### **Interviewer:**

What are some concrete examples of things a real pipeline would cache?

#### **Himanshu:**

- Downloaded package dependencies for your language's own package manager
- Compiled intermediate build artifacts that have not changed
- Docker layer caches for faster container image builds

#### **Interviewer:**

What would happen if a cache became stale and no longer accurately reflected your current dependencies?

#### **Himanshu:**

A build could use outdated cached dependencies rather than the versions your project currently requires. Producing a incorrect or inconsistent build.

This is exactly why cache keys typically incorporate something like a lock file's own hash. Ensuring the cache automatically invalidates whenever dependencies change.

#### **Interviewer:**

Why does that cache key strategy matter so much for keeping caching both fast and correct at the same time?

#### **Himanshu:**

Because a cache key based on something that changes exactly when the cache should invalidate gives you both speed and correctness together.

A poorly chosen cache key risks either never invalidating when it should or invalidating so often the cache provides little real benefit at all.

#### **Interviewer:**

Have you tuned a real cache key strategy and what problem did an earlier poorly chosen key cause?

#### **Himanshu:**

Yes an earlier cache key based purely on the branch name never invalidated when dependencies changed within that same branch.

That caused builds to occasionally use stale outdated dependencies until we switched the cache key to be based on our lock file's own hash instead.

That change ensured the cache automatically invalidated exactly when dependencies changed while still providing real speed benefit for the many runs where they had not.
