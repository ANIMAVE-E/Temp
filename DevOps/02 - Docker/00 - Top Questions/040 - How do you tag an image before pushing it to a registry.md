# How do you tag an image before pushing it to a registry

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-do-you-tag-an-image-before-pushing-it-to-a-registry

#### **Interviewer:**

How do you tag an image before pushing it to a registry?

#### **Himanshu:**

Docker tag gives the existing image a new full reference including the target registry namespace image name and version tag.

Docker push then reads that tag to know exactly where to send the image.

#### **Interviewer:**

Why is this a separate tagging step rather than just specifying the destination directly on docker push?

#### **Himanshu:**

Because an image can have multiple tags at once all pointing at the exact same underlying image content.

You might tag the same built image as both a specific version number and as latest.

Tagging gives you that flexibility before deciding exactly where and how it gets pushed.

#### **Interviewer:**

What would a typical tagging workflow look like in a CI pipeline?

#### **Himanshu:**

- Build the image once tagged locally with something meaningful like a git commit SHA
- Tag that same image again with the target registry path
- Optionally tag it again as latest or with a semantic version if that release is stable
- Push each of those tags to the registry

Using the commit SHA as a tag specifically ties the exact image content back to the exact code that produced it.

#### **Interviewer:**

Why would you specifically want a commit SHA tag in addition to something more human friendly like a version number?

#### **Himanshu:**

A version number can be ambiguous or get reused by mistake. A SHA tag cannot.

It maps to exactly one specific commit and to exactly one specific build of that commit.

If you ever need to trace a production incident back to exactly what code was running a SHA based tag gives you an unambiguous answer.

#### **Interviewer:**

Have you had a real incident where tagging strategy mattered for tracing down a problem?

#### **Himanshu:**

Yes. A production bug appeared and initially nobody could say for certain exactly which code was running.

The deployed image was only tagged as latest with no direct link back to a specific commit.

Once we started tagging every build with its git commit SHA tracing a running container back to the exact commit became trivial.
