# What is Binary Authorization and what supply chain risk does it mitigate

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-binary-authorization-and-what-supply-chain-risk-does-it-mitigate

#### **Interviewer:**

What is Binary Authorization and what supply chain risk does it mitigate?

#### **Himanshu:**

Binary Authorization enforces that only container images signed by trusted attestors can deploy to a GKE or Cloud Run environment.

It mitigates the risk of an unverified or tampered image being deployed without ever passing through the required build and security checks.

#### **Interviewer:**

Why does requiring a signed attestation matter more than simply trusting that an image came from the correct build pipeline?

#### **Himanshu:**

- A build pipeline alone offers no cryptographic guarantee that the deployed image matches what the pipeline produced
- Binary Authorization requires a verifiable signed attestation confirming the image passed the required checks
- That verification closes a gap where a compromised or bypassed pipeline could otherwise slip an unverified image through

#### **Interviewer:**

What risk would remain even with a well designed CI CD pipeline if Binary Authorization were not enforcing signed attestations at deploy time?

#### **Himanshu:**

Someone could deploy an image directly bypassing the pipeline entirely with no technical control stopping that unverified deployment.

Binary Authorization closes that gap by requiring the signed attestation at deploy time regardless of how the image was built.

#### **Interviewer:**

Would you enforce Binary Authorization on every environment including early development environments with frequent rapid iteration?

#### **Himanshu:**

Production and staging benefit most from strict enforcement while early development environments might need a lighter policy for iteration speed.

Matching enforcement strictness to each environment's real risk avoids slowing down early experimentation unnecessarily.

#### **Interviewer:**

Have you enforced Binary Authorization on a real production environment and seen it block an unverified deployment attempt?

#### **Himanshu:**

Yes a deployment attempt using an image that had bypassed the standard build pipeline was blocked by Binary Authorization's attestation check.

That block prevented an unverified image from reaching production and confirmed the policy was working as intended.

It reinforced why relying purely on process discipline is not enough without a technical control enforcing it directly.
