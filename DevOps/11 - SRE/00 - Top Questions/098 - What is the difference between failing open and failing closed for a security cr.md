# What is the difference between failing open and failing closed for a security critical check

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-failing-open-and-failing-closed-for-a-security-critical-check

#### **Interviewer:**

What is the difference between failing open and failing closed for a security critical check?

#### **Himanshu:**

Failing open lets a request through despite the check failing while failing closed blocks the request when the check fails.

For a security critical check failing closed is almost always the correct default despite the availability tradeoff.

#### **Interviewer:**

Why does the standard reasoning around availability shift so heavily toward fail closed once security is involved?

#### **Himanshu:**

- A security bypass during an outage could allow real damage that far outweighs temporary unavailability
- Availability lost during a fail closed outage is fully recoverable while a security breach often is not
- That asymmetry between the two risks is what tips the decision firmly toward fail closed

#### **Interviewer:**

Would there ever be an exception where a security related check reasonably fails open instead?

#### **Himanshu:**

Rarely and only for truly low stakes checks where a bypass carries minimal real security consequence.

Even then that exception should be a deliberate documented decision rather than an accidental default.

#### **Interviewer:**

How would you audit a system to ensure security critical checks are correctly configured to fail closed?

#### **Himanshu:**

Review each security check's failure behavior explicitly rather than assuming the default configuration is already correct.

A dedicated audit often surfaces checks that were accidentally left failing open without anyone realizing it.

#### **Interviewer:**

Have you found a security check that was misconfigured to fail open when it should have failed closed?

#### **Himanshu:**

Yes an authorization check silently failed open during a dependency timeout letting requests through without proper verification.

Fixing that misconfiguration to fail closed closed a real security gap that had existed unnoticed for months.

That discovery is why I now specifically audit fail behavior for every security relevant check during any review.
