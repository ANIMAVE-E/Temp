# How would you sign and verify container images in a supply chain security setup

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-sign-and-verify-container-images-in-a-supply-chain-security-setup

#### **Interviewer:**

How would you go about signing and verifying container images as part of a supply chain security setup?

#### **Himanshu:**

Cosign from the Sigstore project is the most common modern tool for this specific purpose.

The core underlying goal is a real concrete guarantee that whatever image gets deployed came from your own trusted CI pipeline.

#### **Interviewer:**

Can you walk through what that actual signing and verification flow looks like end to end?

#### **Himanshu:**

- CI builds the image and pushes it to a registry
- CI signs that specific image using Cosign associating the signature with its exact content digest
- At deploy time the deployment tooling verifies that signature before proceeding
- If verification fails the deployment is blocked outright

#### **Interviewer:**

What does keyless signing mean and why has it become popular within the Sigstore ecosystem?

#### **Himanshu:**

Traditional signing requires managing a long lived private signing key which becomes a real security liability.

Keyless signing instead uses short lived certificates tied to an OIDC identity recorded in a public transparency log.

#### **Interviewer:**

Is signature verification alone sufficient for real supply chain security or does it need to be combined with other measures?

#### **Himanshu:**

Signing alone confirms the image has not been tampered with since it was built and signed.

A signed image can still contain real known vulnerabilities so combining it with scanning and an SBOM gives a more complete picture.

#### **Interviewer:**

Have you set up image signing for a real production pipeline and what motivated adopting it?

#### **Himanshu:**

Yes. A security review recommended supply chain hardening after a well publicized incident involving a compromised build pipeline elsewhere.

We adopted Cosign with keyless signing and our deployment tooling now refuses to deploy anything that cannot be properly verified.
