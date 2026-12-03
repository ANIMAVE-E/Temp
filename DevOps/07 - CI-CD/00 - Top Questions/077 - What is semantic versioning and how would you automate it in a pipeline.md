# What is semantic versioning and how would you automate it in a pipeline

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-semantic-versioning-and-how-would-you-automate-it-in-a-pipeline

#### **Interviewer:**

What is semantic versioning and how would you automate it in a pipeline?

#### **Himanshu:**

A versioning convention using major minor and patch numbers where each position signals a specific kind of change.

Automating it typically means analyzing commit messages or pull request labels to determine which specific number should increment for a given release.

#### **Interviewer:**

What does each of those three numbers signal under this convention?

#### **Himanshu:**

- Major signals a breaking change incompatible with previous versions
- Minor signals new functionality added in a backward compatible way
- Patch signals a backward compatible bug fix

#### **Interviewer:**

How would automation determine which of these three categories a given change falls into?

#### **Himanshu:**

Commonly through a structured commit message convention. Where the commit message itself explicitly indicates whether it is a breaking change new feature or fix.

A tool then reads through those structured commit messages since the last release and computes the correct next version automatically based on the highest severity change found.

#### **Interviewer:**

Why would a team want this automated rather than a human manually deciding the next version number each time?

#### **Himanshu:**

Because manual decisions are prone to human error or inconsistency. Someone might forget to bump the major version for a breaking change.

Automation applies the exact same consistent logic every single time based on what happened. Removing that human judgment inconsistency entirely.

#### **Interviewer:**

Have you adopted automated semantic versioning for a real project and did it catch a version bump a human might have missed?

#### **Himanshu:**

Yes we adopted a structured commit convention with automated version computation and it correctly identified a breaking change that the author had forgotten to flag as such in their own commit message initially.

Our automated tooling flagged the inconsistency between the actual code change and the commit message's own claimed severity. Prompting the author to correct it before the release went out with an incorrect version number.

That catch reinforced why automating this process delivers more than just convenience. It actively catches human inconsistency before it causes real downstream confusion for consumers of that versioned artifact.
