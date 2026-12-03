# What is the principle of least privilege

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-principle-of-least-privilege

#### **Interviewer:**

What is the principle of least privilege?

#### **Himanshu:**

It means granting only the minimum access needed to perform a task and nothing more.

Any permission beyond that minimum is unused risk sitting around waiting for something to go wrong.

#### **Interviewer:**

Why does that unused excess permission matter if nobody is actively misusing it?

#### **Himanshu:**

- A compromised credential inherits every permission it was ever granted
- Excess permissions widen the blast radius of that single compromise
- Minimal permissions cap the damage even if the credential itself gets stolen

#### **Interviewer:**

What makes applying least privilege hard in practice even when everyone agrees with the principle?

#### **Himanshu:**

Figuring out the exact minimum a system needs takes real effort compared to just granting broad access upfront.

Broad access is the path of least resistance which is exactly why it tends to accumulate over time.

#### **Interviewer:**

Would you apply least privilege as a one time setup step or an ongoing practice?

#### **Himanshu:**

Ongoing. Access needs change as a system evolves and unused permissions should get revoked as they go stale.

A one time setup without periodic review just delays the same permission sprawl it was meant to prevent.

#### **Interviewer:**

Have you tightened permissions on a real system that had drifted away from least privilege over time?

#### **Himanshu:**

Yes a service account had accumulated broad permissions far beyond what its actual code path ever used.

Auditing its real usage and scoping the permissions down closed a gap that had existed unnoticed for a long time.

That review became a recurring practice rather than a one off cleanup after seeing how much had quietly drifted.
