# What is a container escape and how do namespaces and capabilities limit it

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-container-escape-and-how-do-namespaces-and-capabilities-limit-it

#### **Interviewer:**

What is a container escape and how do namespaces and capabilities work together to limit it?

#### **Himanshu:**

A container escape is when a process running inside a container manages to break out and gain access to the host system.

Namespaces limit what a process can see. Capabilities limit what it can do even with whatever it can see.

#### **Interviewer:**

Can you walk through a concrete example of how these two layers together would block a real escape attempt?

#### **Himanshu:**

A compromised process attempting to access a host level device file directly has its mount namespace already limiting what paths it can even see.

Even if it somehow saw a sensitive path its capability set would separately limit what operations it could perform against it.

#### **Interviewer:**

What are some real historically actual container escape vulnerabilities that have been discovered?

#### **Himanshu:**

- RunC vulnerabilities that allowed a malicious container to overwrite the runC binary on the host
- Kernel vulnerabilities exploitable from within a container's own restricted namespace
- Misconfigurations like a container mistakenly running privileged that effectively hand away isolation

#### **Interviewer:**

Given that even namespaces and capabilities together are not a perfect guarantee what additional layers would you add for higher security workloads?

#### **Himanshu:**

Seccomp profiles restricting exactly which syscalls a container can make further narrow the attack surface.

For the highest security workloads gVisor or Kata Containers or even a full virtual machine provides real defense in depth.

#### **Interviewer:**

Have you had to think seriously about container escape risk for a real sensitive workload?

#### **Himanshu:**

Yes. For a workload processing data from a less trusted external source we deliberately layered several defenses together.

A non root user. A restrictive seccomp profile. Dropped capabilities. A read only root filesystem. And gVisor for that one particularly sensitive case.
