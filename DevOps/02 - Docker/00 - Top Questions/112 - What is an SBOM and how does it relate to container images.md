# What is an SBOM and how does it relate to container images

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-an-sbom-and-how-does-it-relate-to-container-images

#### **Interviewer:**

What is an SBOM and how does it relate to container images?

#### **Himanshu:**

A software bill of materials is a complete inventory of every component that makes up an image down to the specific version.

For a container image that means every OS package in the base image plus every application level dependency.

#### **Interviewer:**

Why does having that complete inventory matter beyond simple documentation?

#### **Himanshu:**

When a new vulnerability is discovered in some widely used library having an SBOM lets you immediately check whether any of your images contain that affected version.

Without an SBOM answering that question requires rescanning every single image freshly.

#### **Interviewer:**

How would you generate an SBOM for a Docker image in practice?

#### **Himanshu:**

- Tools like Syft can generate a complete SBOM directly from a built image in a standard format
- BuildKit itself has native built in support for generating an SBOM as part of the build process
- The resulting SBOM can be attached directly to the image as an attestation

#### **Interviewer:**

Does having an SBOM eliminate the actual need for regular image vulnerability scanning?

#### **Himanshu:**

No. They are complementary rather than substitutes for one another.

An SBOM tells you exactly what is present and a scan checks that inventory against known current vulnerability databases.

#### **Interviewer:**

Have you used an SBOM to respond quickly to a real newly disclosed vulnerability?

#### **Himanshu:**

Yes. When a fairly significant vulnerability was disclosed we were able to immediately query our stored SBOMs across every production image.

That query took just minutes and told us precisely which services needed an urgent patch.
