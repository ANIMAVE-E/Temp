# What causes Docker image bloat and how do you reduce it

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-causes-docker-image-bloat-and-how-do-you-reduce-it

#### **Interviewer:**

What typically causes Docker image bloat and how would you go about reducing it?

#### **Himanshu:**

The most common causes are a heavy base image unnecessary build tooling left in the final image.

Layers that keep intermediate build artifacts around rather than cleaning them up properly.

#### **Interviewer:**

Can you walk through the main techniques for reducing image size?

#### **Himanshu:**

- Switch to a smaller base image like Alpine or a slim variant when compatibility allows for it
- Use multi stage builds so build only tooling never ends up in the final image at all
- Combine RUN instructions and clean up temporary files within the same instruction that created them
- Use a proper.dockerignore so unnecessary files never even enter the build context
- Avoid installing unnecessary optional packages that many package managers install by default

#### **Interviewer:**

Why does combining RUN instructions and cleaning up within the same instruction matter so much specifically?

#### **Himanshu:**

Because of how layers work.

A large temporary file downloaded in one RUN instruction still exists in that layer permanently even if a later separate RUN instruction deletes it.

Doing the download use and cleanup all within a single RUN instruction avoids that large file ever becoming a permanent part of any layer.

#### **Interviewer:**

How would you go about measuring where the bloat in an existing image is coming from before trying to fix it?

#### **Himanshu:**

Docker history shows the size contribution of each individual layer.

That is usually the first place to look to identify which instruction is contributing the most size.

Tools like dive give an even more detailed interactive view into exactly what files live in each layer.

#### **Interviewer:**

Have you gone through a real image size reduction effort and what was the measured before and after result?

#### **Himanshu:**

Yes. A service's image had grown to over a gigabyte over time from an accumulation of small inefficiencies nobody had ever cleaned up.

Working through the checklist systematically brought that same image down to under 150 megabytes.

That smaller image noticeably sped up both CI pull times and actual container startup time in production.
