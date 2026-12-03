# What is image immutability and why is it a core container principle

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-image-immutability-and-why-is-it-a-core-container-principle

#### **Interviewer:**

What is image immutability and why is it considered such a core foundational container principle?

#### **Himanshu:**

Once a specific image is built and tagged with a specific version it should never change.

That is what makes containers so reliably reproducible.

#### **Interviewer:**

What would go wrong without this specific principle being consistently upheld?

#### **Himanshu:**

If a specific version tag could be silently overwritten with different content you would lose any real ability to reliably reproduce a past deployment.

Debugging a production incident becomes considerably harder too.

#### **Interviewer:**

How does this specific principle connect back to avoiding a mutable tag like latest in production?

#### **Himanshu:**

- An immutable specific version tag or a content digest guarantees the exact same content forever
- This immutability is what enables safe rollback
- It also enables real accurate auditability tracing a running container back to the exact code

#### **Interviewer:**

Does image immutability also have any real meaningful security benefit beyond the reproducibility argument?

#### **Himanshu:**

Yes definitely. A signed immutable image cannot be silently swapped out for malicious content while keeping the exact same tag.

Combined with proper image signing immutability gives you a real strong verifiable guarantee.

#### **Interviewer:**

Have you seen a real problem caused by an image that was not treated as properly immutable?

#### **Himanshu:**

Yes. A team was in the habit of rebuilding and repushing the exact same specific version tag whenever they fixed a small mistake.

That meant containers running under the exact same tag could silently end up running meaningfully different content.

Once we established a firm rule that every build always gets its own entirely new tag that whole class of confusion disappeared.
