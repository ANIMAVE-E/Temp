# What is dependency pinning and why does it matter for build reproducibility

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-dependency-pinning-and-why-does-it-matter-for-build-reproducibility

#### **Interviewer:**

What is dependency pinning and why does it matter for build reproducibility?

#### **Himanshu:**

Locking your dependencies to exact specific versions rather than allowing a flexible version range that could resolve differently over time.

It matters because without pinning two builds from the exact same source code could pull in different dependency versions. Undermining the whole concept of a reproducible build.

#### **Interviewer:**

What are the actual real risks of not pinning dependencies beyond just reproducibility concerns?

#### **Himanshu:**

- A dependency update could introduce a breaking change without any warning
- A compromised new version could get pulled in automatically without anyone noticing
- Debugging becomes harder when you cannot be certain which exact version ran

#### **Interviewer:**

Does pinning mean you never update your dependencies at all?

#### **Himanshu:**

No not. It means updates happen through a deliberate reviewed process rather than automatically and silently.

You still update dependencies regularly. Just through an intentional commit that someone can review rather than a version range silently resolving to something different on its own.

#### **Interviewer:**

How would a team manage the ongoing process of keeping pinned dependencies reasonably current without falling far behind?

#### **Himanshu:**

Using automated tooling that proposes dependency updates as reviewable pull requests on a regular cadence rather than manually checking for updates yourself.

That automation combines the real safety of pinning with the convenience of not needing to manually track every dependency's own release cadence yourself.

#### **Interviewer:**

Have you adopted this kind of automated dependency update tooling alongside pinning and what benefit did it deliver?

#### **Himanshu:**

Yes we combined strict pinning with an automated tool proposing dependency update pull requests weekly. Each one reviewable and testable before merging.

That combination kept our dependencies reasonably current while still preserving the full reproducibility and review benefits pinning was specifically meant to provide.

It struck a good balance between staying up to date and never letting an unreviewed dependency change slip silently into a production build.
