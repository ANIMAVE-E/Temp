# What is the difference between COPY --chown and a separate chown RUN step

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-copy-chown-and-a-separate-chown-run-step

#### **Interviewer:**

What is the difference between using COPY --chown and a separate RUN chown instruction to set file ownership?

#### **Himanshu:**

COPY --chown sets ownership directly as part of the copy operation itself in a single layer.

A separate RUN chown afterward first copies the files with default ownership then changes ownership in a completely separate additional layer.

#### **Interviewer:**

Why does that difference in layer count matter here?

#### **Himanshu:**

Because both the original copied files and the later ownership change layer exist in the final image when you use a separate RUN chown.

COPY --chown avoids that duplication entirely since ownership is set correctly right at copy time.

#### **Interviewer:**

Can you give a sense of how significant that duplication is for image size?

#### **Himanshu:**

For a small number of small files the difference is negligible.

For a large application directory like node_modules that duplication across two separate layers can add up to a real measurable difference in final image size.

#### **Interviewer:**

Is there a functional difference beyond just image size or is it purely a size optimization?

#### **Himanshu:**

It is primarily a size and layer count optimization.

- COPY --chown sets ownership in one single layer
- COPY followed by a separate RUN chown sets ownership across two separate layers instead
- The end result for a running container is identical either way

#### **Interviewer:**

Have you measured a real size difference from switching to COPY --chown in a real Dockerfile?

#### **Himanshu:**

Yes. A Dockerfile copying a fairly large application directory then chowning it separately was adding a noticeable amount of extra size.

Switching to COPY --chown directly cut a meaningful chunk off the final image size.

The ownership change layer entirely disappeared. It was folded directly into the original copy step.
