# What is the difference between caching dependencies and caching the full build in a Dockerfile

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-caching-dependencies-and-caching-the-full-build-in-a-dockerfile

#### **Interviewer:**

What is the actual difference between caching just dependencies versus caching the entire build in a Dockerfile?

#### **Himanshu:**

Caching just dependencies means the layer installing your application's dependencies is reused whenever the manifest itself has not changed.

Caching the full build would mean reusing the entire build output including any actual compilation step.

#### **Interviewer:**

Why is dependency caching alone the more common practical approach?

#### **Himanshu:**

Because source code changes are frequent while dependency changes are comparatively much less frequent.

Dependency layer caching alone already captures the overwhelming majority of the real time savings for the common everyday case.

#### **Interviewer:**

Is there a way to also meaningfully cache actual build output beyond just dependency installation?

#### **Himanshu:**

- BuildKit's cache mount feature lets a specific directory persist across separate builds
- This is useful for a compiler's own incremental build cache directory
- It differs from simple layer caching since a cache mount survives across builds even when the layer itself gets rebuilt

#### **Interviewer:**

What would go wrong if you tried to rely purely on regular Docker layer caching for this same purpose?

#### **Himanshu:**

Regular layer caching is fundamentally all or nothing for a given layer.

A source code change invalidates the entire compile layer forcing a full rebuild from scratch.

#### **Interviewer:**

Have you used a BuildKit cache mount to speed up a compiled build and what was the actual measured impact?

#### **Himanshu:**

Yes. A Rust service had quite slow build times since Rust compilation is notoriously CPU intensive.

Adding a BuildKit cache mount for cargo's own build cache directory cut typical build times dramatically for a small source change.
