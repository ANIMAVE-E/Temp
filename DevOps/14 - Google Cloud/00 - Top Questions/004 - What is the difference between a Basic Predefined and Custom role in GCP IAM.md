# What is the difference between a Basic Predefined and Custom role in GCP IAM

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-a-basic-predefined-and-custom-role-in-gcp-iam

#### **Interviewer:**

What is the difference between a Basic Predefined and Custom role in GCP IAM?

#### **Himanshu:**

Basic roles are broad legacy roles like Owner Editor and Viewer granting sweeping permissions across a project.

Predefined roles are narrower granular roles GCP maintains for specific services while Custom roles let you define an exact permission set yourself.

#### **Interviewer:**

Why would a team avoid Basic roles despite their simplicity in favor of the more granular Predefined or Custom options?

#### **Himanshu:**

- Basic roles grant far broader access than most identities truly need violating least privilege principles
- Predefined roles offer meaningful granularity without the maintenance burden of defining permissions from scratch
- That granularity significantly reduces the blast radius if a specific identity is ever compromised

#### **Interviewer:**

What scenario would push a team toward a Custom role rather than one of GCP's many Predefined roles?

#### **Himanshu:**

When no Predefined role precisely matches a specific narrow permission need a Custom role fills that exact gap.

That precision matters especially for identities where least privilege discipline is a real security priority.

#### **Interviewer:**

Would you recommend defaulting to Predefined roles or Custom roles for most day to day access assignment needs?

#### **Himanshu:**

Default to Predefined roles for most cases since they are simpler to manage and Custom roles should be reserved for real precision needs.

Overusing Custom roles adds unnecessary management overhead when a Predefined role would have served the purpose just as well.

#### **Interviewer:**

Have you migrated an identity from a Basic role down to a narrower Predefined or Custom role and closed a real security gap?

#### **Himanshu:**

Yes a service account had the broad Editor role when it only ever needed to interact with a couple of specific services.

Narrowing that role down to specific Predefined roles closed a significant unnecessary permission gap with zero impact on its function.

That change reflected the same least privilege discipline that matters for any identity regardless of whether it is human or automated.
