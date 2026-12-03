# Where should end to end tests run in a CI CD pipeline and why

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-where-should-end-to-end-tests-run-in-a-ci-cd-pipeline-and-why

#### **Interviewer:**

Where should end to end tests run within a CI CD pipeline and why there specifically?

#### **Himanshu:**

Typically against a deployed staging environment rather than earlier in the pipeline. Since they need a real running system to test against.

Running them there gives confidence the whole system works correctly together in an environment closely resembling production.

#### **Interviewer:**

Why can't end to end tests run earlier alongside unit and integration tests within the same build stage?

#### **Himanshu:**

- They need a real deployed running system rather than isolated code
- That system needs to be deployed somewhere before these tests can run against it at all
- This naturally places them after a deployment step rather than during the earlier build stage

#### **Interviewer:**

What are the actual real tradeoffs of end to end tests compared to unit and integration tests earlier in the pipeline?

#### **Himanshu:**

They are the slowest and most expensive kind of automated test. Requiring a full deployed environment and typically taking meaningfully longer to run.

They are also often more brittle. More prone to flaky failures unrelated to actual real bugs given their broader real world scope.

#### **Interviewer:**

Given those real tradeoffs would you recommend a team run a large end to end suite on every single pull request?

#### **Himanshu:**

Often not the full suite. Many teams run a focused subset covering critical paths on every pull request while reserving the full comprehensive suite for less frequent checkpoints.

That balance keeps critical coverage on every change without letting the overall pipeline become too slow given how expensive full end to end coverage is.

#### **Interviewer:**

Have you structured a real end to end test strategy this way and what did you include in the smaller frequent subset?

#### **Himanshu:**

Yes we ran a small focused set of end to end tests covering our most critical user flows on every pull request while our full comprehensive suite ran nightly against staging.

That balance caught critical regressions quickly while still getting comprehensive coverage on a regular cadence without slowing down every single pull request with the full expensive suite.

It was a good example of matching test thoroughness to actual risk and cost rather than either skipping end to end coverage entirely or running everything on every single change.
