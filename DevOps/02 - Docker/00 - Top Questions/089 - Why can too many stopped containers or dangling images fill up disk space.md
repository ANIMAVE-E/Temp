# Why can too many stopped containers or dangling images fill up disk space

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-why-can-too-many-stopped-containers-or-dangling-images-fill-up-disk-space

#### **Interviewer:**

Why can too many stopped containers or dangling images fill up disk space over time?

#### **Himanshu:**

Neither a stopped container nor a dangling image is automatically cleaned up by Docker on its own.

Both continue to physically occupy real disk space until something explicitly removes them.

#### **Interviewer:**

What specifically is a dangling image as opposed to just any regular unused image?

#### **Himanshu:**

A dangling image is one with no tag at all. Typically the previous version of an image left behind after rebuilding and retagging with the same tag.

Docker images will show it with none as both its repository and tag.

#### **Interviewer:**

What specifically causes stopped containers to accumulate in a fairly typical CI or development environment?

#### **Himanshu:**

- Running containers without the --rm flag so they are left sitting around after they exit
- CI pipelines that run many short lived containers per build possibly many times a day
- Debugging sessions where a container is deliberately kept around temporarily but never cleaned up

#### **Interviewer:**

How would you prevent this from becoming a ongoing problem?

#### **Himanshu:**

A scheduled prune job using an appropriate age filter running on a regular cadence catches most of this routine accumulation automatically.

--rm on any container meant to be short lived and disposable also prevents a meaningful portion of the accumulation.

#### **Interviewer:**

Have you had a real disk space incident caused by this kind of accumulation and how did you fix it going forward?

#### **Himanshu:**

Yes. A CI runner host ran completely out of disk space.

Months of accumulated stopped containers and dangling images from countless previous builds turned out to be the actual root cause.

Adding a scheduled prune with an appropriate age filter running nightly kept it from ever recurring.
