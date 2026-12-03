# What is immutable infrastructure and how does it relate to CI CD

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-immutable-infrastructure-and-how-does-it-relate-to-ci-cd

#### **Interviewer:**

What is immutable infrastructure and how does it relate to CI CD?

#### **Himanshu:**

Infrastructure that is never modified after creation. Any change means creating a brand new instance and replacing the old one entirely.

It relates to CI CD since a pipeline deploying immutable infrastructure produces a new image or artifact for every single deployment rather than patching an existing running instance.

#### **Interviewer:**

Why does never modifying infrastructure after creation matter for deployment reliability?

#### **Himanshu:**

- It eliminates configuration drift since nothing is ever manually patched
- Every deployment starts from a known clean state
- Rolling back is simply switching back to a previous known good image

#### **Interviewer:**

What would happen under a mutable infrastructure model that immutable infrastructure specifically avoids?

#### **Himanshu:**

Servers could accumulate manual patches and configuration changes over time until no two instances were identical anymore.

That accumulated drift is exactly the kind of problem immutable infrastructure eliminates by design. Every instance always starts from the exact same known image.

#### **Interviewer:**

Does adopting immutable infrastructure require any specific tooling or is it more of a practice and discipline?

#### **Himanshu:**

It requires both. Tools like container images or machine images that support this pattern combined with a discipline of never manually patching a running instance.

Without that discipline even immutable tooling could be undermined by someone manually SSHing in and changing something directly.

#### **Interviewer:**

Have you adopted immutable infrastructure for a real fleet and what problem did it eliminate compared to your previous approach?

#### **Himanshu:**

Yes we moved from manually patched long running servers to immutable container images deployed fresh for every single release.

That change eliminated a recurring class of confusing bugs traceable to servers that had accumulated slightly different manual patches over time despite supposedly running identical code.

Every deployment afterward started from that exact same known clean image. Removing an entire category of drift related debugging we had previously spent real time on.
