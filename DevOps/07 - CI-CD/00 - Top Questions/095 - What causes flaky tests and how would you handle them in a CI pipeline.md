# What causes flaky tests and how would you handle them in a CI pipeline

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-causes-flaky-tests-and-how-would-you-handle-them-in-a-ci-pipeline

#### **Interviewer:**

What causes flaky tests and how would you handle them in a CI pipeline?

#### **Himanshu:**

A test that passes or fails inconsistently without any actual code change. Usually caused by a timing dependency shared state between tests or an external dependency behaving unpredictably.

Handling them means investigating and fixing the real underlying cause rather than simply ignoring or retrying past the failure indefinitely.

#### **Interviewer:**

What are the actual common specific root causes behind a flaky test?

#### **Himanshu:**

- A race condition where test timing assumptions do not always hold
- Shared state between tests that leaks and affects a later test's outcome
- A external dependency like a network call behaving unpredictably

#### **Interviewer:**

Why does simply retrying a flaky test until it passes risk making the underlying problem worse over time?

#### **Himanshu:**

Because it masks the real issue rather than fixing it. The test keeps flaking. You are just hiding that fact from your pipeline's own reported results.

Over time this erodes trust in your test suite as a whole since nobody can fully trust whether a passing result means something passed correctly.

#### **Interviewer:**

Would you recommend disabling a flaky test entirely while investigating its root cause?

#### **Himanshu:**

Sometimes reasonable as a temporary measure. Though it should be tracked explicitly rather than silently disabled and forgotten about indefinitely.

A disabled test with no plan to fix and re enable it eventually becomes coverage you have quietly lost without anyone deciding that was acceptable.

#### **Interviewer:**

Have you investigated and fixed a real flaky test down to its root cause rather than just retrying past it?

#### **Himanshu:**

Yes a flaky test traced back to a race condition where two async operations were not properly awaited before the test made its assertion.

Fixing that underlying timing issue rather than adding a retry wrapper resolved the flakiness completely and restored our real confidence in that specific test's actual reliability.

It reinforced why investigating flakiness properly rather than just working around it matters for keeping your test suite trustworthy over the long term.
