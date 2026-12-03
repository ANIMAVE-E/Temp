# How would you restrict a container's syscalls using seccomp

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-restrict-a-containers-syscalls-using-seccomp

#### **Interviewer:**

How would you restrict a container's available syscalls using seccomp?

#### **Himanshu:**

A seccomp profile defines an explicit allow list of which specific syscalls a container's processes are permitted to make.

Docker applies a sensible default seccomp profile automatically already.

#### **Interviewer:**

What kinds of syscalls does that default profile block and why specifically those ones?

#### **Himanshu:**

- Syscalls related to kernel module loading since a container should never need to load a kernel module
- Certain namespace and mount manipulation syscalls that could otherwise be used to escape isolation
- Various obscure syscalls that carry real known security risk but no typical workload needs at all

#### **Interviewer:**

When would you want to go further with an even more restrictive custom seccomp profile beyond the default?

#### **Himanshu:**

For a security sensitive workload where you know precisely which syscalls it needs to make.

This requires knowing your application's real syscall usage pattern which typically means tracing its actual usage under representative load.

#### **Interviewer:**

How would you go about determining exactly which syscalls an application needs to build that kind of custom profile?

#### **Himanshu:**

Strace run against the application under representative real load shows exactly which syscalls it makes in practice.

Some container security platforms can also help automate that whole process.

#### **Interviewer:**

Have you built and deployed a custom seccomp profile for a real production workload?

#### **Himanshu:**

Yes. For a sensitive workload we traced its actual real syscall usage under representative load and built a custom narrower profile.

That custom profile initially blocked one legitimate syscall only made under a rare error handling code path.

A follow up round of tracing and adjustment was needed before it was production ready.
