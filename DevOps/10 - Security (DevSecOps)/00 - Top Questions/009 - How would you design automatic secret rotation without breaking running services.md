# How would you design automatic secret rotation without breaking running services

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-design-automatic-secret-rotation-without-breaking-running-services

#### **Interviewer:**

How would you design automatic secret rotation without breaking running services?

#### **Himanshu:**

Creating the new secret first then updating consumers before revoking the old one rather than replacing it in place.

That ordering guarantees a valid credential always exists somewhere during the transition.

#### **Interviewer:**

Why would replacing a secret in place immediately risk breaking running services?

#### **Himanshu:**

- A service still holding the old value would suddenly find it invalid with no warning
- Any service that had not yet picked up the new value would fail its next request
- In place replacement leaves no safe window for every consumer to transition cleanly

#### **Interviewer:**

How would consumers pick up the new secret without requiring a full manual restart?

#### **Himanshu:**

Polling for the current secret value periodically or subscribing to a change notification from the secrets manager.

Either approach lets a running service pick up a rotated value without needing a coordinated restart.

#### **Interviewer:**

What would you do if a consumer failed to pick up the new secret before the old one was revoked?

#### **Himanshu:**

Delaying revocation until every known consumer has confirmed using the new value successfully.

That confirmation step is what prevents a premature revocation from breaking a lagging consumer.

#### **Interviewer:**

Have you designed this kind of safe rotation for a real credential shared across multiple services?

#### **Himanshu:**

Yes a shared database credential used by several services needed rotation without any service experiencing downtime.

The create update revoke sequence with confirmation checks let every service transition smoothly before the old value expired.

That design became the standard pattern for rotating any credential shared across more than one consumer.
