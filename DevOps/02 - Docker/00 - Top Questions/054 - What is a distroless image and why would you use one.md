# What is a distroless image and why would you use one

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-distroless-image-and-why-would-you-use-one

#### **Interviewer:**

What is a distroless image and why would you use one?

#### **Himanshu:**

A base image containing only an application and its direct runtime dependencies. No shell. No package manager. No general purpose OS utilities.

It is deliberately as minimal as possible stripped of anything not strictly required to run the application.

#### **Interviewer:**

What is the actual benefit of stripping out things like a shell beyond just saving some image size?

#### **Himanshu:**

Security is the bigger driver not just size.

If a distroless container is ever compromised an attacker has no shell to drop into and no package manager to pull in additional tools.

They are limited to whatever the compromised application process itself can do.

#### **Interviewer:**

What is the tradeoff? Is there a real cost to using distroless images?

#### **Himanshu:**

- Debugging becomes harder since you cannot simply docker exec into a shell to poke around
- Some applications assume certain OS utilities are available at runtime and those will simply be missing
- Troubleshooting typically requires a separate debug image variant or external tooling

It is a real tradeoff between meaningfully improved security posture and noticeably reduced debugging convenience.

#### **Interviewer:**

How would you debug a distroless container if something goes wrong in production?

#### **Himanshu:**

An ephemeral debug container is the standard approach. One that shares the target container's process and network namespaces.

Kubectl debug in a Kubernetes context supports exactly this pattern directly.

Attaching a fully featured debug container alongside the distroless one without modifying the actual running container at all.

#### **Interviewer:**

Have you deployed a distroless image in production and how did that debugging tradeoff play out?

#### **Himanshu:**

Yes. For a service handling sensitive data specifically we moved it to a distroless base deliberately for the security benefit.

The lack of a shell was a real friction point the first time we needed to debug an issue on it.

We ended up maintaining a debug variant of that same image used only during active troubleshooting never deployed to production itself.
