# What is image digest versus image tag

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-image-digest-versus-image-tag

#### **Interviewer:**

What is the difference between an image digest and an image tag?

#### **Himanshu:**

A tag is a human readable mutable label like v1.2.0 or latest that points at a specific image.

That pointer can be reassigned to a different image later.

A digest is a cryptographic hash of the image's actual content. It uniquely and immutably identifies exactly that content.

#### **Interviewer:**

Can you explain why a tag being mutable is a meaningful concern?

#### **Himanshu:**

Because someone can push a new image using the exact same tag and that tag now silently points at completely different content than it did yesterday.

Anyone who pulls by that tag after the change gets the new content with no obvious warning that anything changed.

That can be a real problem if you needed the exact original content for reproducibility.

#### **Interviewer:**

How would you reference an image by its digest instead of a tag and why would you want to?

#### **Himanshu:**

Image-name at sha256 followed by the actual digest hash instead of image-name colon tag.

Referencing by digest guarantees you get exactly that specific content forever.

A digest is derived directly from the content itself. It cannot be reassigned the way a tag can.

#### **Interviewer:**

Where would referencing by digest specifically matter in a real deployment pipeline?

#### **Himanshu:**

- Production deployments where you want an absolute guarantee you are running exactly the image that was tested
- Security sensitive pipelines where pinning a base image by digest prevents a compromised upstream image from silently substituting in
- Audit and compliance contexts where you need to prove exactly what image content was running at a specific point in time

#### **Interviewer:**

Have you dealt with an incident caused by a mutable tag pointing at unexpected content?

#### **Himanshu:**

Yes. A base image we depended on via its latest tag was updated upstream with a breaking change.

Our next build silently picked up that new content without anyone intending to change anything on our end.

Pinning that base image by digest instead meant our builds would only ever use that exact verified content.
