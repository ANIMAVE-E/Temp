# What is zero trust architecture

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-zero-trust-architecture

#### **Interviewer:**

What is zero trust architecture?

#### **Himanshu:**

It assumes no user device or network location is inherently trustworthy and verifies every request explicitly.

Every access decision gets evaluated on its own merits rather than trusting something just because it is inside the network.

#### **Interviewer:**

Why does removing implicit trust from network location specifically matter for modern security?

#### **Himanshu:**

- Traditional perimeter security assumes anything inside the network is safe by default
- Once an attacker gets past that perimeter they can move freely with little further resistance
- Zero trust removes that free movement by verifying every single request regardless of origin

#### **Interviewer:**

What would implementing zero trust concretely require beyond just a policy statement?

#### **Himanshu:**

Strong identity verification for every request combined with fine grained access policies enforced consistently.

Without those concrete mechanisms in place zero trust stays an aspiration rather than an actual architecture.

#### **Interviewer:**

Would you migrate an existing system to zero trust all at once or incrementally?

#### **Himanshu:**

Incrementally almost always since a full rewrite carries real risk and disruption to ongoing operations.

Starting with the most sensitive systems first lets a team build experience before tackling the rest.

#### **Interviewer:**

Have you migrated a real system toward zero trust principles and what changed as a result?

#### **Himanshu:**

Yes we moved a critical internal system away from implicit network trust toward explicit per request verification.

A compromised network position alone was no longer enough to reach that system without also passing identity checks.

That change closed a real gap the old perimeter based model had left wide open for years.
