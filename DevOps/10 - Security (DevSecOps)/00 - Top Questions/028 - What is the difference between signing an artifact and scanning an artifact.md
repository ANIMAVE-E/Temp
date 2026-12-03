# What is the difference between signing an artifact and scanning an artifact

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-signing-an-artifact-and-scanning-an-artifact

#### **Interviewer:**

What is the difference between signing an artifact and scanning an artifact?

#### **Himanshu:**

Signing proves who produced an artifact and that it has not been altered since.

Scanning checks the artifact's actual content for known vulnerabilities or malicious patterns.

#### **Interviewer:**

Why would you need both rather than treating either one as sufficient on its own?

#### **Himanshu:**

- A signed artifact could still contain a real vulnerability the signature says nothing about
- A scanned clean artifact could still be replaced by a tampered one without signing to catch it
- Each check answers a completely different question about the same artifact

#### **Interviewer:**

Would signing an artifact after scanning it still leave any real security gap?

#### **Himanshu:**

Only if something could tamper with the artifact after that scan but before the signature gets applied.

Keeping scanning and signing close together in the pipeline minimizes that narrow window of exposure.

#### **Interviewer:**

What order would you run these two checks in for a real pipeline?

#### **Himanshu:**

Scanning first to catch a known issue then signing the artifact only once it has passed that check cleanly.

Signing something before it has been verified would defeat the purpose of scanning it at all.

#### **Interviewer:**

Have you combined signing and scanning in a real pipeline and did the ordering ever matter?

#### **Himanshu:**

Yes our pipeline scanned every artifact first and only signed it after a clean scan result came back.

That ordering once prevented a vulnerable artifact from ever receiving a valid signature in the first place.

Reversing that order would have let a vulnerable artifact carry a signature implying it had already been verified safe.
