# How would you ensure a build is reproducible across different CI runs

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-ensure-a-build-is-reproducible-across-different-ci-runs

#### **Interviewer:**

How would you ensure a build is reproducible across different CI runs?

#### **Himanshu:**

Pinning dependencies through a committed lock file. Using a consistent build environment like a fixed container image. And avoiding any nondeterministic step in the build process itself.

Each of these addresses a different potential source of inconsistency between separate runs of the exact same build.

#### **Interviewer:**

What are some concrete examples of a nondeterministic step that could break build reproducibility?

#### **Himanshu:**

- Including a current timestamp directly in the build output
- Relying on file ordering that could differ between separate runs
- Pulling a latest tagged dependency rather than a specific pinned version

#### **Interviewer:**

Why would a current timestamp embedded in build output break reproducibility in a way that might not be immediately obvious?

#### **Himanshu:**

Because two builds from the exact same source code would produce byte for byte different output purely due to that embedded timestamp differing between runs.

That kind of subtle nondeterminism can undermine your ability to verify two builds are identical even when the underlying source code truly never changed.

#### **Interviewer:**

Why would a team care about achieving this level of strict byte for byte reproducibility rather than just functional consistency?

#### **Himanshu:**

Strict reproducibility lets you verify a build artifact was produced from exactly the source code it claims to be. A real meaningful security and trust guarantee.

For most teams functional consistency is sufficient. Strict byte for byte reproducibility matters most for security critical software where that verification guarantee carries real value.

#### **Interviewer:**

Have you pursued strict build reproducibility for a real project and what nondeterministic source did you have to eliminate?

#### **Himanshu:**

Yes for a security sensitive component we pursued strict reproducibility and found our build was embedding a current timestamp we had never intended to include in the output.

Removing that timestamp and pinning every dependency precisely let us achieve verifiable byte for byte identical builds from the exact same source across separate independent runs.

That level of rigor was more than most of our other projects needed but was specifically justified given how security sensitive that particular component was.
