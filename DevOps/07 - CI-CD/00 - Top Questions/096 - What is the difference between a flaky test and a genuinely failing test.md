# What is the difference between a flaky test and a genuinely failing test

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-a-flaky-test-and-a-genuinely-failing-test

#### **Interviewer:**

What is the actual difference between a flaky test and a failing test?

#### **Himanshu:**

A flaky test passes and fails inconsistently without any actual code change. A failing test reliably fails because something real is broken.

Distinguishing between these two matters since a failure needs an actual code fix while a flaky test needs its underlying test reliability issue investigated instead.

#### **Interviewer:**

How would you determine whether a specific failing test is flaky or represents a real problem?

#### **Himanshu:**

- Rerunning it against the exact same unchanged code to see if the result differs
- Checking whether that same test has failed inconsistently in past unrelated runs
- Investigating whether the failure correlates with an actual real code change

#### **Interviewer:**

Why would it be dangerous to assume every failing test is flaky without doing that investigation first?

#### **Himanshu:**

Because you could dismiss and ignore an actual real bug. Assuming it was just flakiness when it represented a real problem worth fixing.

That assumption without verification is exactly how real bugs slip through a pipeline that should have caught them.

#### **Interviewer:**

Would you recommend tracking flaky test occurrences over time rather than just handling each one individually as it comes up?

#### **Himanshu:**

Yes valuable. Tracking flaky test patterns over time helps identify systemic issues like a shared test fixture causing multiple different tests to flake in similar ways.

Without that aggregated tracking each individual flaky occurrence might look isolated when in reality they all trace back to one common underlying root cause.

#### **Interviewer:**

Have you caught a real bug that was initially mistaken for flakiness before someone properly investigated it?

#### **Himanshu:**

Yes a test initially dismissed as probably flaky kept failing intermittently and closer investigation revealed a real race condition in the actual application code itself. Not just the test.

That real bug had been quietly present for a while since everyone kept assuming the test failure was flakiness rather than a real problem worth investigating properly.

It reinforced why verifying rather than just assuming flakiness matters. Especially for a test that keeps failing repeatedly rather than just once in isolation.
