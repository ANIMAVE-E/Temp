# What is Docker Content Trust

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-docker-content-trust

#### **Interviewer:**

What is Docker Content Trust?

#### **Himanshu:**

A signing mechanism built on Notary letting you cryptographically sign images and verify that signature before pulling or running them.

It ensures the image you pull is exactly what a trusted publisher signed.

#### **Interviewer:**

What specific problem does that signature verification protect against?

#### **Himanshu:**

A compromised registry or a man in the middle position could otherwise serve a malicious image under a legitimate looking name and tag.

With Content Trust enabled a tampered or unsigned image simply fails verification and refuses to pull.

#### **Interviewer:**

How would you enable this and what happens when it is turned on?

#### **Himanshu:**

- Setting the DOCKER_CONTENT_TRUST environment variable to 1 enables it for the Docker client
- Docker push automatically signs the image at that point using keys associated with the account
- Docker pull then verifies that signature before completing the pull

#### **Interviewer:**

Is Content Trust widely used across the industry or has the ecosystem moved toward different approaches?

#### **Himanshu:**

Content Trust specifically has seen relatively limited adoption in practice.

The broader ecosystem has largely moved toward Sigstore and Cosign for image signing instead.

The underlying goal is the same regardless of which specific tool implements it.

#### **Interviewer:**

Have you set up image signing for a real pipeline and which approach did you end up using?

#### **Himanshu:**

Yes. We set up Cosign specifically rather than Docker Content Trust.

It integrated more cleanly with our existing CI pipeline and had noticeably better community support at the time.

Every image we build now gets signed automatically and our deployment tooling verifies that signature before deploying anything.
