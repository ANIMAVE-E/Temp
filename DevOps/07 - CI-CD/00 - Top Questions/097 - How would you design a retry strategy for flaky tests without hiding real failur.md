# How would you design a retry strategy for flaky tests without hiding real failures

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-design-a-retry-strategy-for-flaky-tests-without-hiding-real-failures

#### **Interviewer:**

How would you design a retry strategy for flaky tests without hiding real failures?

#### **Himanshu:**

Allowing a limited number of retries specifically for tests already flagged as known flaky. While still clearly tracking that a retry happened rather than silently hiding it.

Every retry gets logged and visible. Not swallowed silently as if the test had simply passed cleanly on its first attempt.

#### **Interviewer:**

Why does that visibility into retries matter rather than just letting a passing retry look identical to a clean pass?

#### **Himanshu:**

- It keeps flakiness visible for someone to investigate later
- A test that keeps needing retries signals it deserves real attention
- Hiding retries entirely would let flakiness quietly worsen without anyone noticing

#### **Interviewer:**

Would you apply this retry strategy to every test in your suite or only ones already flagged as flaky?

#### **Himanshu:**

Only to specifically flagged tests. Applying retries universally would risk masking a real failure in a test that was never flaky before.

That deliberate scoping keeps retries as a targeted tool for known flakiness. Not a blanket safety net that could hide a real new problem.

#### **Interviewer:**

What would you do if a test flagged as flaky started consistently failing rather than intermittently?

#### **Himanshu:**

That pattern signals something real changed. The retry strategy would exhaust its attempts and correctly report a failure rather than masking it.

This is exactly why the retry limit matters. It catches a shift from intermittent flakiness to an actual consistent real failure rather than retrying indefinitely.

#### **Interviewer:**

Have you built this kind of tracked retry strategy for a real pipeline and did it ever catch a flaky test becoming a real failure?

#### **Himanshu:**

Yes our retry strategy tracked every retry explicitly and one specific test that had been flagged as flaky started consistently failing after exhausting its retry limit.

That correctly surfaced failure led us to investigate and discover a real regression had been introduced. Not just the same old intermittent flakiness we had been tolerating.

It reinforced why tracking and limiting retries mattered rather than either retrying forever or applying retries blindly across every test in our suite.
