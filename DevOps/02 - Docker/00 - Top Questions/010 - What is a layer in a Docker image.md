# What is a layer in a Docker image

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-layer-in-a-docker-image

#### **Interviewer:**

What is a layer in a Docker image?

#### **Himanshu:**

Each instruction in a Dockerfile that modifies the filesystem produces a new layer.

RUN. COPY. ADD. A layer is essentially a diff. The filesystem changes made by that specific instruction stacked on top of everything before it.

#### **Interviewer:**

How do these layers get combined into what a running container sees as its filesystem?

#### **Himanshu:**

A union filesystem merges all the layers together into a single unified view.

Reading a file walks down through the layers from top to bottom until it finds that file.

Writing a file in a running container happens in a fresh writable layer added on top of all the image's read only layers.

#### **Interviewer:**

Why does Docker cache each layer separately rather than caching the whole image build as one unit?

#### **Himanshu:**

Because most Dockerfile changes only affect a small part of the build.

Changing application source code should not require reinstalling all your system dependencies from scratch.

Per layer caching means Docker can reuse every layer up to the point where something changed and only rebuild from that point forward.

That is a massive time saver on incremental builds where usually only the last couple of instructions changed since the previous build.

#### **Interviewer:**

Does the number of layers in an image matter for anything beyond build speed?

#### **Himanshu:**

Yes. It affects final image size to some degree and pull or push time since each layer is transferred and stored somewhat independently.

- Combining several RUN commands into one with && reduces the layer count for that section
- Cleaning up temporary files within the same RUN instruction that created them not a later instruction
- Being deliberate about what gets copied in early layers versus late ones since early layers are most likely to stay cached

#### **Interviewer:**

Can you give an example of that last point? Deleting temp files in the wrong instruction not helping?

#### **Himanshu:**

Yes. If one RUN instruction downloads a large archive and installs it and a later separate RUN instruction deletes that archive the archive still exists in the earlier layer.

It is just hidden by the later layer's deletion marker.

The final merged filesystem view will not show the file but the underlying image still contains both layers so the image size is not reduced.

Combining the download install and cleanup all into a single RUN instruction is the fix. The large file never persists in any layer of the final image at all.
