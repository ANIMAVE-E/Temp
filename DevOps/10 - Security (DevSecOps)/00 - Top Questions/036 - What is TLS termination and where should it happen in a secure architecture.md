# What is TLS termination and where should it happen in a secure architecture

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-tls-termination-and-where-should-it-happen-in-a-secure-architecture

#### **Interviewer:**

What is TLS termination and where should it happen in a secure architecture?

#### **Himanshu:**

TLS termination is the point where encrypted traffic gets decrypted back to plain traffic.

Where it happens depends on how much of the internal path needs to stay encrypted for a given system's threat model.

#### **Interviewer:**

Why would terminating TLS at the very edge of a system sometimes not be sufficient?

#### **Himanshu:**

- Traffic between internal services after termination would travel as plain text
- Anyone with access to that internal network segment could read it freely
- A more sensitive system needs encryption to continue further inward rather than stopping at the edge

#### **Interviewer:**

What would you do differently for a system handling truly sensitive data compared to a low risk internal tool?

#### **Himanshu:**

Extending encryption all the way to each service rather than terminating once at a shared edge point.

A low risk internal tool might reasonably accept plain internal traffic where a sensitive system should not.

#### **Interviewer:**

Would you consider terminating TLS at a load balancer a security risk by default?

#### **Himanshu:**

Not inherently. It depends entirely on whether the network segment behind that load balancer is truly trusted.

A well isolated trusted internal network makes that termination point a reasonable tradeoff for many systems.

#### **Interviewer:**

Have you reconsidered where TLS termination happens for a real system based on its actual sensitivity?

#### **Himanshu:**

Yes a system originally terminated TLS at the edge but a later compliance review required encryption further inward.

We extended TLS all the way to each backend service rather than relying on the internal network alone.

That change added real operational complexity but was necessary given what that specific system handled.
