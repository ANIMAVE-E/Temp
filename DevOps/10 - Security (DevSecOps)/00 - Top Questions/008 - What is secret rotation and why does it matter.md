# What is secret rotation and why does it matter

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-secret-rotation-and-why-does-it-matter

#### **Interviewer:**

What is secret rotation and why does it matter?

#### **Himanshu:**

Secret rotation replaces a credential with a new value on a regular schedule rather than letting it stay valid forever.

It matters because a credential that never rotates stays useful to an attacker indefinitely once leaked.

#### **Interviewer:**

Why would a leaked credential still cause harm months later if nobody has noticed the leak yet?

#### **Himanshu:**

- A credential without rotation stays valid until someone actively revokes it
- An attacker holding a leaked credential can use it quietly without any expiration forcing them to stop
- Regular rotation puts a natural time limit on how long any single leak can be exploited

#### **Interviewer:**

How would you decide the right rotation interval for a given credential?

#### **Himanshu:**

Balancing the operational cost of rotating against how sensitive the credential really is.

A highly privileged credential deserves a much shorter interval than a low risk read only one.

#### **Interviewer:**

Would you rotate every credential on the same fixed schedule regardless of its role?

#### **Himanshu:**

No a uniform schedule ignores real differences in risk across different kinds of credentials.

Matching rotation frequency to actual sensitivity is a better use of the operational effort involved.

#### **Interviewer:**

Have you set up secret rotation for a real system and did it ever catch an issue proactively?

#### **Himanshu:**

Yes automated rotation for a database credential once ran into a failure that revealed a stale connection reference.

Investigating that failure uncovered an old service still using a credential we thought had been fully retired.

That discovery would likely never have surfaced without rotation forcing the issue into the open.
