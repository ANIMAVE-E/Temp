# What are Linux namespaces and how do they isolate processes

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-are-linux-namespaces-and-how-do-they-isolate-processes

#### **Interviewer:**

What are Linux namespaces?

#### **Himanshu:**

Namespaces give a process its own isolated view of a particular kind of system resource.

A process inside a namespace sees only what that namespace exposes not the full host state.

#### **Interviewer:**

What kinds of namespaces exist?

#### **Himanshu:**

- PID namespace isolates the process ID tree so a container can have its own process with PID 1
- Network namespace isolates network interfaces routing tables and ports
- Mount namespace isolates the filesystem mount tree
- UTS namespace isolates hostname and domain name
- IPC namespace isolates inter process communication resources like message queues
- User namespace isolates user and group ID mappings

A container typically uses several of these together not just one.

#### **Interviewer:**

Can you give a concrete example of what PID namespace isolation looks like?

#### **Himanshu:**

Inside a container the first process it runs shows up as PID 1 even though on the host that same process has a completely different much higher PID.

Processes inside that PID namespace cannot see or signal processes outside it.

From the container's point of view it looks like it is the only thing running on the machine.

#### **Interviewer:**

Why does the network namespace matter for container networking?

#### **Himanshu:**

Each container in its own network namespace can bind to the same port like 8080 without any conflict.

Bridge networks and virtual ethernet pairs then connect that isolated namespace back to the host or to other containers.

That is how Docker's default bridge networking works underneath.

#### **Interviewer:**

Have namespaces ever caused you a confusing debugging session?

#### **Himanshu:**

Yes a container could not resolve DNS at all and I initially assumed it was a firewall issue.

It turned out the container's network namespace had a stale resolv.conf mounted in from an earlier container run since the mount namespace kept that file frozen at container start.

Restarting the container with a fresh network setup fixed it.

The lesson was to check what is inside the container's own namespace before assuming the problem is external.
