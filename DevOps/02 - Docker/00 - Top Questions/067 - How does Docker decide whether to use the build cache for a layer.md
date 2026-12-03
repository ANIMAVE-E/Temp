# How does Docker decide whether to use the build cache for a layer

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-does-docker-decide-whether-to-use-the-build-cache-for-a-layer

#### **Interviewer:**

How does Docker decide whether to reuse the cache for a given layer rather than rebuilding it?

#### **Himanshu:**

For each instruction Docker checks whether a previous build already produced a layer with the exact same instruction and the exact same relevant inputs.

If it finds a match it reuses that existing cached layer directly.

#### **Interviewer:**

What counts as matching inputs specifically? Is it just the instruction text or is there more to it?

#### **Himanshu:**

For a RUN instruction it is essentially the exact command text itself byte for byte.

For COPY or ADD it also factors in the actual content of the files being copied checked via a checksum.

Not merely their filenames or modification timestamps.

#### **Interviewer:**

Does the cache check also depend on the state of the layer immediately before it in the chain?

#### **Himanshu:**

Yes and this is really the key mechanism behind the cascading invalidation effect.

Even if a specific instruction's own text is unchanged if the layer before it was invalidated and rebuilt this layer's cache is considered invalid too.

#### **Interviewer:**

Is there a way to see during an actual build which layers were cached versus which were rebuilt?

#### **Himanshu:**

- Docker's build output explicitly shows CACHED next to any step that reused an existing cached layer
- Watching this output during a build is a quick way to confirm whether your Dockerfile ordering is achieving good cache reuse
- A build showing far fewer CACHED steps than expected is a strong signal something is invalidating the cache too early

#### **Interviewer:**

Have you used that CACHED output specifically to debug an unexpectedly slow build?

#### **Himanshu:**

Yes. A build that should have reused most of its cache was instead rebuilding almost every single layer from scratch.

Watching the build output line by line showed exactly which instruction was the first to lose its cache.

It turned out to be an ARG referencing a timestamp value that changed on every single build invalidating everything after it.

Removing that unnecessary always changing build argument restored proper cache reuse for the vast majority of builds.
