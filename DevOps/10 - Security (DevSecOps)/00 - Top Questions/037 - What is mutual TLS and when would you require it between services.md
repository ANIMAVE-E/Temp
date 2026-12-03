# What is mutual TLS and when would you require it between services

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-mutual-tls-and-when-would-you-require-it-between-services

#### **Interviewer:**

What is mutual TLS and when would you require it between services?

#### **Himanshu:**

Mutual TLS has both sides of a connection present a certificate rather than only the server proving its identity.

You would require it when a service needs strong confidence about exactly which other service is calling it.

#### **Interviewer:**

Why would knowing the caller's identity matter beyond just having encrypted traffic between services?

#### **Himanshu:**

- Regular TLS proves you are talking to the right server but says nothing about who the client is
- Any client on the network could still connect to that server without mutual TLS in place
- Mutual TLS closes that gap by requiring the client to prove its identity too

#### **Interviewer:**

What operational overhead comes with requiring mutual TLS across many internal services?

#### **Himanshu:**

Managing certificates for every service including issuance rotation and revocation at scale.

That overhead is exactly why many teams adopt a service mesh to automate certificate management rather than doing it manually.

#### **Interviewer:**

Would you require mutual TLS for every internal connection or only certain ones?

#### **Himanshu:**

For a truly zero trust internal network every connection benefits from it despite the added overhead.

A smaller system might reasonably reserve mutual TLS for its most sensitive service to service connections only.

#### **Interviewer:**

Have you deployed mutual TLS for a real internal system and did it meaningfully improve security posture?

#### **Himanshu:**

Yes we required mutual TLS between every internal service through a service mesh handling certificate management automatically.

That setup meant a compromised network position alone was no longer enough to impersonate a trusted internal service.

It closed a real gap that plain TLS combined with network trust alone had left open before.
