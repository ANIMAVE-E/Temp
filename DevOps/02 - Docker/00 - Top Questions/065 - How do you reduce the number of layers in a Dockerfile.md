# How do you reduce the number of layers in a Dockerfile

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-do-you-reduce-the-number-of-layers-in-a-dockerfile

#### **Interviewer:**

How would you reduce the number of layers in a Dockerfile?

#### **Himanshu:**

Combining multiple related RUN instructions into a single one chained together is the most common technique.

Each separate RUN COPY or ADD instruction produces its own layer.

#### **Interviewer:**

Can you give a concrete before and after example of this consolidation?

#### **Himanshu:**

Instead of three separate RUN instructions to update package lists install a package and clean up the cache.

Each producing its own layer chaining them together into one single RUN instruction produces just one combined layer instead.

#### **Interviewer:**

Why does doing the cleanup within that same combined instruction matter rather than in a later separate RUN?

#### **Himanshu:**

Because of how layers work.

A file that exists at any point within a single layer's own build step and is deleted before that step finishes never gets persisted into the final image.

If the cleanup happens in a later separate RUN instruction the earlier layer still contains that file permanently.

#### **Interviewer:**

Is reducing layer count purely about image size or are there other benefits too?

#### **Himanshu:**

- Smaller image size when combined with proper cleanup happening in the same instruction
- Fewer layers to pull and push which can modestly speed up registry operations
- A cleaner more readable Dockerfile since related setup steps are grouped together logically

#### **Interviewer:**

Is there a point where combining too many things into a single RUN instruction hurts more than it helps?

#### **Himanshu:**

Yes. Going too far can hurt build caching.

One giant combined RUN instruction gets invalidated entirely if any single part of it changes.

A reasonable middle ground is grouping instructions that logically change together while keeping unrelated setup steps in their own instructions.
