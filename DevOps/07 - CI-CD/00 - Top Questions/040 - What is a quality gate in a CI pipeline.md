# What is a quality gate in a CI pipeline

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-quality-gate-in-a-ci-pipeline

#### **Interviewer:**

What is a quality gate in a CI pipeline?

#### **Himanshu:**

A check that must pass before a pipeline is allowed to proceed further. Things like a minimum test coverage threshold or zero critical security findings.

It acts as a enforced standard rather than just a suggestion. A failing quality gate blocks the pipeline from continuing.

#### **Interviewer:**

What are some concrete examples of the kind of standard a real quality gate might enforce?

#### **Himanshu:**

- A minimum percentage of code covered by automated tests
- Zero critical or high severity security vulnerabilities found in a scan
- A maximum number of code quality issues flagged by a static analysis tool

#### **Interviewer:**

Why would a team want these standards enforced automatically rather than relying on human reviewers to catch violations manually?

#### **Himanshu:**

Because a human reviewer can miss something. Especially under time pressure or reviewer fatigue during a large change.

An automated quality gate runs the exact same check consistently every single time regardless of how large or how late in the day a specific change happens to be reviewed.

#### **Interviewer:**

Would you recommend setting a quality gate's threshold aggressively strict from the very start or ramping it up gradually over time?

#### **Himanshu:**

Ramping up gradually is often more practical. A threshold set too strict immediately on an existing codebase could block nearly every change until the whole codebase caught up.

Starting with a achievable threshold and tightening it incrementally as the codebase improves avoids that kind of disruptive all at once blocker.

#### **Interviewer:**

Have you rolled out a real quality gate and had to navigate this gradual tightening process?

#### **Himanshu:**

Yes we introduced a test coverage quality gate starting at a threshold close to our existing coverage level rather than an aspirational target far above it.

We gradually raised that threshold every few months as our actual coverage improved. Rather than blocking every single change immediately with an unrealistic bar.

That gradual approach meant the gate drove improvement over time rather than becoming an obstacle everyone found ways to work around out of pure frustration.
