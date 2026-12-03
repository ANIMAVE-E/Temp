# What is a Jenkinsfile

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-jenkinsfile

#### **Interviewer:**

What is a Jenkinsfile?

#### **Himanshu:**

A text file defining a Jenkins pipeline as code. Committed alongside your actual project source rather than configured through Jenkins own web interface.

It captures your entire pipeline definition in version control the exact same way your application code itself is tracked.

#### **Interviewer:**

Why would defining a pipeline this way through code be preferred over configuring it through Jenkins own UI?

#### **Himanshu:**

- It gets version history and code review the same way any other code change would
- It travels with the project rather than living separately inside Jenkins itself
- It can be reused consistently across multiple branches without manual reconfiguration

#### **Interviewer:**

What would be lost if a team configured their pipeline purely through the Jenkins UI instead of a Jenkinsfile?

#### **Himanshu:**

Version history and reviewability of pipeline changes. A UI configured pipeline change has no natural audit trail the way a committed Jenkinsfile change does.

It would also be harder to keep pipeline configuration consistent across multiple branches without a committed file each branch could carry its own copy of.

#### **Interviewer:**

Does a Jenkinsfile support the same kind of conditional logic and structure you might expect from a proper programming language?

#### **Himanshu:**

Yes quite expressive. Supporting conditionals loops and parameterization within its own pipeline specific syntax.

That expressiveness lets a Jenkinsfile handle complex real world pipeline logic. Not just a simple fixed linear sequence of steps.

#### **Interviewer:**

Have you migrated a real Jenkins pipeline from UI configuration to a proper committed Jenkinsfile?

#### **Himanshu:**

Yes an older pipeline had been configured entirely through Jenkins own UI with no version history of how it had evolved over time.

Migrating it to a proper Jenkinsfile committed alongside the project gave us review and version history for every subsequent pipeline change going forward.

It also meant a developer could see and understand the entire pipeline just by reading the project's own repository. Rather than needing separate access to Jenkins itself just to understand how their code got built and deployed.
