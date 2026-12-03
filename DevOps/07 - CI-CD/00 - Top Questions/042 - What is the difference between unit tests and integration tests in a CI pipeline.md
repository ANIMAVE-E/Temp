# What is the difference between unit tests and integration tests in a CI pipeline

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-unit-tests-and-integration-tests-in-a-ci-pipeline

#### **Interviewer:**

What is the actual difference between unit tests and integration tests in a CI pipeline?

#### **Himanshu:**

Unit tests verify a single small piece of code in isolation. Integration tests verify that multiple pieces work correctly together.

They catch different classes of problems and typically run at different points in a pipeline given their different speed and resource needs.

#### **Interviewer:**

Why do unit and integration tests tend to run at different points in a typical pipeline?

#### **Himanshu:**

- Unit tests are fast and cheap so they run early for quick feedback
- Integration tests are slower and often need real dependencies like a database
- Running unit tests first catches obvious problems before investing time in the slower integration suite

#### **Interviewer:**

What would go wrong if a pipeline only ran unit tests and skipped integration tests entirely?

#### **Himanshu:**

Problems in how different pieces interact together would go completely undetected. A unit test in isolation cannot catch a real integration failure between two components.

This is exactly why both matter together. Neither one alone gives complete confidence in the overall system's actual correctness.

#### **Interviewer:**

Would you recommend running the full integration suite on every single commit or only at certain points given its higher cost?

#### **Himanshu:**

Depends on the actual cost and your team's specific tolerance for that cost. Many teams run integration tests on every pull request despite the added time given how important that coverage is.

For very expensive integration suites some teams run them less frequently. Perhaps only before merge to main rather than on every single commit within a branch.

#### **Interviewer:**

Have you had to make this tradeoff decision for a real project's integration test frequency?

#### **Himanshu:**

Yes our integration suite took long enough that running it on every single commit within a branch would have meaningfully slowed down active development.

We settled on running it once per pull request before merge rather than on every individual commit. Balancing coverage against reasonable iteration speed during active development.

That specific balance worked well for our team though I would expect a different team's tolerance and actual test suite cost to justify a different choice.
