# How does the union filesystem in Docker combine image layers

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-does-the-union-filesystem-in-docker-combine-image-layers

#### **Interviewer:**

How does Docker's union filesystem combine multiple image layers into one usable filesystem?

#### **Himanshu:**

It stacks every layer on top of each other and presents a single merged view even though the underlying data lives across several distinct layers.

A file read walks down through the layers from the topmost one downward returning the first version of that file it finds.

#### **Interviewer:**

What happens specifically when a later layer modifies or deletes a file that already existed in an earlier layer?

#### **Himanshu:**

A modification in a later layer simply takes precedence since the read returns the first version it encounters.

A deletion is handled through what is called a whiteout file. A special marker indicating that file should be treated as deleted.

#### **Interviewer:**

Does the underlying earlier version of a file get removed from disk when it is overwritten or deleted in a later layer?

#### **Himanshu:**

No and this is a common point of confusion for people new to how layers work.

The earlier layer's version still physically exists on disk taking up real storage space.

This is exactly why deleting a large file in a later Dockerfile instruction does not shrink the resulting image.

#### **Interviewer:**

Which specific union filesystem implementation does modern Docker typically use for this layering mechanism?

#### **Himanshu:**

- Overlay2 is the current standard default storage driver on most Linux systems running Docker
- It replaced older drivers like aufs and devicemapper which had real performance and reliability limitations
- Overlay2 distinguishes between the read only image layers and the container's own writable layer merging both together

#### **Interviewer:**

Has understanding this specific whiteout file and layer merging mechanism ever helped you explain unexpected image behavior to a teammate?

#### **Himanshu:**

Yes. A teammate was confused why deleting a large file in a later Dockerfile instruction did not shrink the resulting image size at all.

Explaining that the earlier layer containing that large file was still physically present on disk made it click immediately.
