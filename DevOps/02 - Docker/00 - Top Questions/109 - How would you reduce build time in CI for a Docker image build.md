# How would you reduce build time in CI for a Docker image build

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-reduce-build-time-in-ci-for-a-docker-image-build

#### **Interviewer:**

How would you go about reducing Docker image build time specifically within a CI pipeline?

#### **Himanshu:**

Getting the Dockerfile's own layer caching right is the actual foundation.

Beyond that the specific problem in CI is that each fresh run often starts with no local cache at all.

#### **Interviewer:**

Can you walk through specifically how you would set up that external cache for a CI pipeline?

#### **Himanshu:**

- Use BuildKit which supports exporting build cache to a registry not merely local disk
- Docker buildx build with cache-to and cache-from options points at that shared external cache
- Every fresh CI runner can now import that previously exported cache

#### **Interviewer:**

Beyond caching specifically what other techniques would you use to meaningfully reduce CI build time?

#### **Himanshu:**

Parallelizing independent multi stage build stages which BuildKit already does automatically.

Keeping the actual build context itself lean with a proper.dockerignore.

#### **Interviewer:**

Is there a meaningful tradeoff between build speed and image size or do these two goals align well together?

#### **Himanshu:**

They tend to align quite well together for the most part.

A smaller image is faster to both pull and push and multi stage builds help meaningfully with both goals at once.

#### **Interviewer:**

Have you gone through a real CI build time optimization effort and what was the concrete measured result?

#### **Himanshu:**

Yes. A CI pipeline's typical build step was taking around six minutes per run largely because every fresh runner started with no cache at all.

Setting up BuildKit's registry based cache export and import brought that build down to well under a minute for a small source only change.
