# What is code signing and how does it help verify integrity

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-code-signing-and-how-does-it-help-verify-integrity

#### **Interviewer:**

What is code signing and how does it help verify integrity?

#### **Himanshu:**

Code signing attaches a cryptographic signature to an artifact proving who built it and that it has not changed since.

Anyone verifying that signature can confirm the artifact came from the expected source and was not tampered with.

#### **Interviewer:**

Why does proving the source matter as much as proving the artifact was not tampered with?

#### **Himanshu:**

- A tampered artifact from a trusted source is dangerous but so is an untampered artifact from an untrusted one
- Both properties together confirm the full chain of trust rather than just one piece of it
- Missing either check leaves a real gap an attacker could exploit

#### **Interviewer:**

What would happen if a signed artifact's signature failed to verify during deployment?

#### **Himanshu:**

The deployment should refuse to proceed rather than treating a failed verification as a minor warning.

A failed signature check is exactly the kind of signal that should block automatically rather than needing manual judgment.

#### **Interviewer:**

Would you sign every artifact in a pipeline or only certain critical ones?

#### **Himanshu:**

Every artifact that eventually reaches production deserves signing since inconsistent coverage leaves an obvious gap.

Signing everything consistently removes the need to remember which specific artifacts matter enough to protect.

#### **Interviewer:**

Have you enforced signature verification in a real deployment pipeline and did it ever catch a real problem?

#### **Himanshu:**

Yes our pipeline verified every artifact's signature before deployment and once rejected a build with a mismatched signature.

That mismatch turned out to be a build system bug rather than an actual attack but the safeguard worked exactly as intended.

It reinforced confidence that the check would catch a truly malicious tampering attempt just as reliably.
