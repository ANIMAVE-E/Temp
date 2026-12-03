# What is the difference between an image and a container

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-an-image-and-a-container

#### **Interviewer:**

What is the difference between an image and a container?

#### **Himanshu:**

An image is the static read only template.

A container is a running instance of that image with its own writable layer and its own runtime state. Process ID. Network configuration. And so on.

#### **Interviewer:**

Can you use an analogy to make that distinction clearer?

#### **Himanshu:**

A class and an object in programming is a common comparison.

An image is like a class definition. A container is like an instantiated object created from it.

You can create many containers from the same single image just like you can create many objects from the same class.

Each one stays independent of the others even though they all started from the same template.

#### **Interviewer:**

If two containers come from the same image and one of them writes a file does that change appear in the other container too?

#### **Himanshu:**

No. Each container gets its own separate writable layer on top of the shared read only image layers.

A write in one container only modifies that container's own writable layer. The other container and the underlying image itself stay completely unaffected.

#### **Interviewer:**

What happens to a container's writable layer when the container is removed?

#### **Himanshu:**

It is deleted along with the container. Any data written there is gone unless it was explicitly stored somewhere outside that layer through a volume or a bind mount.

This is exactly why containers are described as ephemeral. They are meant to be disposable. Replaceable at any time by a fresh container from the same image without losing anything that matters.

#### **Interviewer:**

How does that ephemeral nature shape how you design applications meant to run in containers?

#### **Himanshu:**

It pushes you toward keeping the container itself stateless.

Any data that needs to survive beyond a single container's lifetime has to live somewhere external. A database. A volume. Object storage.

A well designed containerized application should be killable and replaceable at any moment without real data loss.

If losing a container causes a problem beyond a brief interruption that usually points at some state that should not have been living only inside that container.
