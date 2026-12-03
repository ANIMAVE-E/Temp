# Why are image tags like latest considered risky in production

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-why-are-image-tags-like-latest-considered-risky-in-production

#### **Interviewer:**

Why is using the latest tag considered risky in production?

#### **Himanshu:**

Because latest is just a regular mutable tag with no special meaning enforced by Docker itself.

It simply points at whatever image was most recently pushed with that tag.

A production deployment referencing latest can silently pull a completely different image than it did yesterday.

#### **Interviewer:**

Can you walk through a concrete failure scenario this causes?

#### **Himanshu:**

If your deployment config says to run image-name colon latest and someone pushes a broken image with that same tag.

Your next deploy or even a container simply restarting and repulling picks up that broken image.

There is no version pinning happening at all in that scenario.

#### **Interviewer:**

What would you use instead of latest for production deployments?

#### **Himanshu:**

- An explicit semantic version tag that represents one specific unchanging piece of content
- A git commit SHA tag tying the image unambiguously back to the exact code that produced it
- A digest reference for the absolute strongest guarantee of exact content

Any of these give you an explicit deliberate choice about exactly what is running.

#### **Interviewer:**

Is latest ever fine to use or should it always be avoided entirely?

#### **Himanshu:**

For quick local development or testing where you want the newest build it is a reasonable convenience.

For anything deployed to a real environment where reproducibility and control matter an explicit pinned version tag is worth the small extra discipline it requires.

#### **Interviewer:**

Have you seen a real incident caused specifically by relying on latest in production?

#### **Himanshu:**

Yes. A production deployment config referenced latest.

A routine CI build for an unrelated feature branch accidentally pushed with that same tag due to a misconfigured pipeline step.

The next time production containers restarted they pulled that unintended half finished feature branch build instead of the actual stable release.

After that incident every production deployment config was required to reference an explicit immutable version tag.
