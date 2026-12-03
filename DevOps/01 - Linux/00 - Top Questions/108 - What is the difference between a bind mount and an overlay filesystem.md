# What is the difference between a bind mount and an overlay filesystem

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-a-bind-mount-and-an-overlay-filesystem

#### **Interviewer:**

What is the difference between a bind mount and an overlay filesystem?

#### **Himanshu:**

A bind mount takes an existing directory or file and makes it accessible at another path. It is the same underlying storage in two places.

An overlay filesystem instead stacks multiple layers together merging them into a single unified view.

#### **Interviewer:**

Where would you use a bind mount?

#### **Himanshu:**

A very common case is mounting a host directory into a container.

A config file or a data directory on the host becomes directly accessible inside the container.

Changes made from either side show up immediately on the other since it is the same storage not a copy.

#### **Interviewer:**

And where does overlayfs come in specifically?

#### **Himanshu:**

It is how a container image's layers get combined into the filesystem a running container sees.

- A lower read only layer holds the base image content
- An upper writable layer captures any changes the running container makes
- The merged view presents both together as a single filesystem to the container

When a container writes to a file that exists only in the lower layer the file gets copied up into the upper writable layer first then modified there.

#### **Interviewer:**

Why does that copy up behavior matter in practice?

#### **Himanshu:**

It explains why writing to a large file for the first time inside a container can be slower than expected.

The whole file has to be copied up into the writable layer before the write can happen.

It also explains why deleting the container throws away all those writable layer changes since only the upper layer was ever written to.

#### **Interviewer:**

Have you run into an issue caused by mixing these two up?

#### **Himanshu:**

Yes a teammate expected a bind mounted volume to behave like the container's own overlay layer and get cleaned up automatically when the container was removed.

Bind mounts persist independently of the container's lifecycle since they are just a view into existing host storage.

Clarifying that distinction avoided an accidental data loss when they later tried to clean things up expecting the mount to already be gone.
