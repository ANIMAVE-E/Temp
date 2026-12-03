# What is a service account and why should it have narrowly scoped permissions

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-a-service-account-and-why-should-it-have-narrowly-scoped-permissions

#### **Interviewer:**

What is a service account and why should it have narrowly scoped permissions?

#### **Himanshu:**

A service account is an identity used by an application or automated process rather than a human.

It should have narrow permissions because a compromised service account inherits every permission it was granted.

#### **Interviewer:**

Why would a service account be a more attractive target than a typical human user account?

#### **Himanshu:**

- Service accounts often run continuously with no human actively watching for suspicious behavior
- Their credentials frequently live in code or configuration where they can be more easily exposed
- That combination makes them an efficient target for an attacker looking for a foothold

#### **Interviewer:**

What would a real world example of an overly broad service account look like?

#### **Himanshu:**

An application account granted full administrative access when it only ever needs to read from one specific table.

That excess access sits unused most of the time while still representing a large real exposure if compromised.

#### **Interviewer:**

Would you review service account permissions the same way you review human user permissions?

#### **Himanshu:**

Yes and arguably more rigorously since a service account rarely changes and nobody actively questions its access daily.

Human accounts naturally get noticed when someone leaves. Service accounts can persist forgotten for years.

#### **Interviewer:**

Have you found a real service account with dangerously broad permissions during a review?

#### **Himanshu:**

Yes an old service account had administrative access left over from an early stage of a project years earlier.

Nobody remembered why it needed that level of access once the project had matured well past that original need.

Scoping it down to its real current usage closed a significant gap that had existed unnoticed for a long time.
