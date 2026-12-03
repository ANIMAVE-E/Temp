# What is an artifact repository used for

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-an-artifact-repository-used-for

#### **Interviewer:**

What is an artifact repository used for?

#### **Himanshu:**

Storing and versioning build artifacts so they can be retrieved and deployed later. Rather than needing to rebuild them every time.

It serves as the actual source of truth for exactly which artifacts exist and their specific versions.

#### **Interviewer:**

What kinds of artifacts would a real team typically store in this kind of repository?

#### **Himanshu:**

- Container images ready to be pulled and run
- Compiled application binaries or packages
- Library dependencies published for reuse across projects

#### **Interviewer:**

Why would a team need a dedicated artifact repository rather than just storing build outputs somewhere generic like a shared file server?

#### **Himanshu:**

Because a dedicated repository provides proper versioning access control and integration with the rest of your build and deployment tooling.

A generic file server would lack that structured versioning and access control. Making it harder to reliably track and retrieve exactly the right version of an artifact later.

#### **Interviewer:**

Does an artifact repository enforce anything about how versions are named or structured?

#### **Himanshu:**

Most support and encourage some kind of versioning convention though the specific enforcement varies by the actual repository tool being used.

Following a consistent convention like semantic versioning makes it far easier for anyone to understand exactly what changed between two specific artifact versions.

#### **Interviewer:**

Have you adopted a dedicated artifact repository for a real project and what problem did it solve compared to your previous approach?

#### **Himanshu:**

Yes we previously stored build outputs in a shared file server with no real versioning structure which made finding the exact right build difficult.

Adopting a proper artifact repository gave us clean versioned storage that integrated directly with our deployment pipeline. Pulling exactly the right version automatically rather than requiring anyone to manually locate a file.

That single change removed a recurring source of confusion about exactly which build was running in each of our environments.
