# How would you tag Docker images automatically as part of a CI pipeline

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-tag-docker-images-automatically-as-part-of-a-ci-pipeline

#### **Interviewer:**

How would you tag Docker images automatically as part of a CI pipeline?

#### **Himanshu:**

Computing a tag value from something like the commit hash or a computed semantic version. Then passing that value to the build command automatically.

The pipeline handles this without any manual step. Every build automatically produces a properly tagged image based on your defined convention.

#### **Interviewer:**

Would you recommend a pipeline apply multiple tags to the exact same image build?

#### **Himanshu:**

- Yes common to tag with both a commit hash and a semantic version together
- The commit hash gives precise traceability back to exact source code
- The semantic version gives a human friendly reference for general use

#### **Interviewer:**

Why would applying both of these tags to the exact same image matter rather than just choosing one?

#### **Himanshu:**

Because each serves a different purpose. Precise technical traceability versus human friendly readability. Neither one alone covers both needs equally well.

Multiple tags on the same underlying image cost nothing extra since they simply reference the exact same actual image content.

#### **Interviewer:**

What would happen if your tagging convention was inconsistent across different pipeline runs?

#### **Himanshu:**

You would lose the ability to reliably trace or reference a specific image later. Undermining much of the real value tagging is meant to provide in the first place.

Consistency in your tagging convention is exactly what makes tags trustworthy and useful for anyone later trying to reference a specific build.

#### **Interviewer:**

Have you set up automated multi tag Docker image tagging for a real pipeline and how did that combination help your team?

#### **Himanshu:**

Yes our pipeline automatically tagged every image with both the exact commit hash and a computed semantic version derived from our structured commit convention.

Engineers could reference a specific version by its readable semantic tag in normal conversation while our deployment tooling used the precise commit hash tag for exact traceability.

That combination gave us both human usability and technical precision without needing to compromise on either one.
