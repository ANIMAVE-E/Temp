# What is the difference between configuration drift and artifact immutability

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-configuration-drift-and-artifact-immutability

#### **Interviewer:**

What is the actual difference between configuration drift and artifact immutability?

#### **Himanshu:**

Configuration drift describes running infrastructure gradually diverging from its intended defined state.

Artifact immutability is the practice preventing that drift by never modifying an artifact after it is created. Replacing rather than patching.

#### **Interviewer:**

How does artifact immutability prevent configuration drift from happening in the first place?

#### **Himanshu:**

- There is nothing to manually patch since instances are always replaced rather than modified
- Every instance always starts from the exact same known artifact
- Any change requires producing a new artifact rather than editing an existing running one

#### **Interviewer:**

Could configuration drift still happen even within a immutable infrastructure model?

#### **Himanshu:**

Yes still possible if something outside the artifact itself changes. Like an external configuration value or a database schema not captured within the artifact.

Immutability addresses drift within the artifact itself. It does not automatically protect against drift in external dependencies the artifact relies on.

#### **Interviewer:**

Would a team need additional practices beyond just artifact immutability to fully address configuration drift?

#### **Himanshu:**

Yes. Treating external configuration as code the same way you treat the artifact itself. Version controlling and deploying it through the same disciplined process.

Immutability alone addresses part of the drift problem. A comprehensive solution needs that same discipline applied consistently across everything. Not just the artifact.

#### **Interviewer:**

Have you experienced drift that immutable infrastructure alone did not fully prevent and had to address it through additional practice?

#### **Himanshu:**

Yes even with immutable application artifacts our external configuration values stored separately still drifted since they were being manually edited outside of our normal deployment process.

Bringing that configuration under the exact same version controlled deployment discipline as our actual artifacts finally closed that remaining gap completely.

It reinforced that immutability alone solves part of the drift problem. The broader discipline needs to extend to everything a deployment depends on.
