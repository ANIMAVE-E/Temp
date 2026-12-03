# What is a build number or version and how would you generate one automatically

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-build-number-or-version-and-how-would-you-generate-one-automatically

#### **Interviewer:**

What is a build number or version and how would you generate one automatically?

#### **Himanshu:**

A unique identifier for a specific build. Often incorporating a sequential number a timestamp or the actual commit hash it was built from.

Automating its generation typically means having the pipeline itself compute it. Using something like the CI system's own built in incrementing build counter or the current commit hash.

#### **Interviewer:**

Why does a build need this kind of unique identifier rather than just relying on something like a file's timestamp?

#### **Himanshu:**

- It gives you a reliable way to reference exactly which build is running where
- A timestamp alone could collide or be ambiguous across different builds
- A version tied to the actual source commit lets you trace a build directly back to its exact code

#### **Interviewer:**

What are the actual practical benefits of tying a build's version directly to its source commit hash?

#### **Himanshu:**

Given any deployed version you can trace it back to the exact source code that produced it. Without needing any separate mapping or lookup.

That direct traceability is valuable during an incident. Immediately knowing exactly what code is running in a given environment.

#### **Interviewer:**

Would you recommend a purely incrementing number or something incorporating the commit hash as the primary build identifier?

#### **Himanshu:**

Depends on your actual needs. An incrementing number is simpler and more human readable. A commit hash gives more direct traceability back to the exact source.

Many teams use both together. A human friendly incrementing version alongside the actual commit hash for precise traceability when needed.

#### **Interviewer:**

Have you set up automated build versioning combining both of these approaches for a real project?

#### **Himanshu:**

Yes our pipeline generated a human readable incrementing version number for general reference while also tagging every build with its exact source commit hash for precise traceability.

That combination let anyone quickly reference a build by its simple version number in conversation while still having the exact commit hash available whenever precise investigation was needed.

It struck a good balance between human readability and technical precision without needing to sacrifice either one.
