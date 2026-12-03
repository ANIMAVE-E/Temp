# How do cgroups and namespaces together make a container possible

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-cgroups-and-namespaces-together-make-a-container-possible

#### **Interviewer:**

How do cgroups and namespaces work together to make a container possible?

#### **Himanshu:**

They solve two different problems that together add up to what we call a container.

Namespaces control what a process can see. Cgroups control what a process can use.

#### **Interviewer:**

Can you break that down further?

#### **Himanshu:**

Namespaces isolate the process's view of the world. Its own PID tree. Its own network interfaces. Its own mounted filesystem.

Cgroups then limit how much CPU memory and IO that isolated process is allowed to consume.

Without namespaces a container would be able to see and interfere with everything on the host.

Without cgroups it could consume unlimited resources and starve everything else running on the host.

#### **Interviewer:**

Is there anything else besides these two that containers rely on?

#### **Himanshu:**

Union filesystems overlayfs typically which let a container have its own writable layer stacked on top of a shared read only image layer.

Also Linux capabilities which fine tune exactly which root level privileges the container process has rather than granting it full root.

But cgroups and namespaces are really the two foundational kernel features. Everything else is built around them.

#### **Interviewer:**

So does that mean a container is not really a distinct kernel level object at all?

#### **Himanshu:**

Correct. There is no such thing as a container from the kernel's point of view.

It is just a regular process running with a specific set of namespaces and placed inside a specific cgroup.

Tools like Docker and containerd are what assemble those kernel primitives together and present the result to us as a container.

#### **Interviewer:**

Why does understanding that distinction matter for someone operating containers in production?

#### **Himanshu:**

Because when something goes wrong the actual cause is almost always one of these underlying kernel mechanisms not some mysterious container specific behavior.

A container being OOM killed is a cgroup memory limit being hit.

A container not being able to reach another container is a network namespace or bridge issue.

Thinking at that level makes debugging container issues much faster than treating the container as an opaque black box.
