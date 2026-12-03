# What is BuildKit and how is it different from the legacy builder

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-buildkit-and-how-is-it-different-from-the-legacy-builder

#### **Interviewer:**

What is BuildKit and how is it different from Docker's legacy builder?

#### **Himanshu:**

BuildKit is a newer build engine now the default in current Docker versions replacing the original legacy builder with a redesigned architecture.

It brings meaningful improvements in build performance caching behavior and security around handling sensitive build inputs.

#### **Interviewer:**

What is the biggest practical improvement BuildKit brings over the legacy builder?

#### **Himanshu:**

Parallel execution of independent build stages is a big one.

The legacy builder executed instructions strictly sequentially even when two stages in a multi stage build had no actual dependency on each other.

BuildKit can build independent stages concurrently which can meaningfully speed up multi stage builds.

#### **Interviewer:**

You mentioned secret handling specifically. How does BuildKit improve on that?

#### **Himanshu:**

BuildKit introduces secret mounts which make a sensitive value available only during a specific build step.

- The legacy builder had no clean equivalent. ARG was the closest option but ARG values remain visible in the image's build history
- A BuildKit secret mount is available only for the duration of the specific RUN step that explicitly requests it
- It leaves absolutely no trace in the final image or its layer history once the build completes

#### **Interviewer:**

Is there anything about BuildKit's caching specifically that differs meaningfully from the legacy builder's approach?

#### **Himanshu:**

Yes. BuildKit supports more advanced caching options including exporting and importing cache from an external location like a registry.

That is especially valuable in CI where each individual build often runs on a fresh ephemeral machine with no local cache carried over.

#### **Interviewer:**

Have you adopted BuildKit's registry cache feature in a CI pipeline and what was the actual impact?

#### **Himanshu:**

Yes. Our CI runners are ephemeral spun up fresh for every single build with no persistent local cache carried over between runs.

Configuring BuildKit to export its cache to our container registry let fresh CI runners reuse cached layers from previous builds.

That single change cut typical CI build times down significantly for the common case of small incremental code changes.
