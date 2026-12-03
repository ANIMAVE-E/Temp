# How do you remove an image

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-do-you-remove-an-image

#### **Interviewer:**

How do you remove a Docker image?

#### **Himanshu:**

Docker rmi followed by the image name or ID removes it.

If any container running or stopped still references that image the removal will fail until that container is removed first.

#### **Interviewer:**

Why does Docker enforce that dependency refusing to remove an image that a container still references?

#### **Himanshu:**

Because a container's writable layer is built on top of its image's layers.

Removing the image out from under a container that still needs those layers would break that container entirely.

Docker protects against that by requiring you to remove the dependent container first or use -f to force it.

That is generally discouraged unless you are certain nothing still needs that image.

#### **Interviewer:**

What happens if multiple image tags point at the exact same underlying image content?

#### **Himanshu:**

Removing one tag just removes that specific tag.

The underlying image data stays as long as at least one other tag still references it.

Only once the last remaining tag pointing at that image is removed does the actual image data itself get deleted from disk.

#### **Interviewer:**

How would you clean up images that are not being used by any container at all without going through them one by one?

#### **Himanshu:**

- Docker image prune removes dangling images with no tag at all usually leftovers from rebuilding an image with the same tag
- Docker image prune -a removes all images not currently used by any container tagged or not a much more aggressive cleanup
- Docker system prune goes further still cleaning up unused containers networks and images together in one pass

The more aggressive options are great for reclaiming disk space but worth running deliberately rather than blindly.

#### **Interviewer:**

Have you had disk space issues caused by accumulated unused images and how did you deal with it?

#### **Himanshu:**

Yes. A CI runner host had accumulated hundreds of old images from past builds.

It eventually filled the disk and caused new builds to fail with no space left errors.

Adding a scheduled docker image prune -a with a filter for anything unused older than a day kept that from recurring going forward.

The filter mattered specifically.

An unqualified prune -a would have also removed images from builds still actively in progress at the moment it ran.
