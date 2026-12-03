# How would you implement zero trust for service to service communication

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-implement-zero-trust-for-service-to-service-communication

#### **Interviewer:**

How would you implement zero trust for service to service communication?

#### **Himanshu:**

Requiring mutual TLS for every connection combined with fine grained authorization checked on each individual request.

Network location alone would never be treated as sufficient proof one service should trust another.

#### **Interviewer:**

Why does authorization need to happen on every individual request rather than once per established connection?

#### **Himanshu:**

- A connection could remain open for a long time while the calling service's actual permissions change
- Checking only at connection time would miss a permission revoked partway through that same session
- Per request checks keep authorization current rather than relying on a decision made once earlier

#### **Interviewer:**

What tooling would typically help implement this kind of zero trust service to service model at scale?

#### **Himanshu:**

A service mesh handling mutual TLS and policy enforcement consistently across every service without manual per service work.

Without that shared infrastructure implementing this pattern service by service would be inconsistent and error prone.

#### **Interviewer:**

Would you apply this same strict model to every internal service regardless of how sensitive it is?

#### **Himanshu:**

Ideally yes for consistency though a team might reasonably prioritize the most sensitive services first during rollout.

Partial coverage still leaves a real gap so the goal should be full coverage over time rather than stopping partway.

#### **Interviewer:**

Have you implemented zero trust for service to service communication on a real system and did it close a real gap?

#### **Himanshu:**

Yes deploying a service mesh with mutual TLS and per request authorization closed a gap where network trust alone had been sufficient.

A compromised service could no longer freely call any other internal service without passing its own explicit authorization check.

That containment meaningfully limited how far a single compromise could spread across our internal systems.
