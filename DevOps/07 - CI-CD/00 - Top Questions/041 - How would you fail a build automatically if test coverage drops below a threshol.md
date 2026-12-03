# How would you fail a build automatically if test coverage drops below a threshold

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-fail-a-build-automatically-if-test-coverage-drops-below-a-threshold

#### **Interviewer:**

How would you fail a build automatically if test coverage drops below a defined threshold?

#### **Himanshu:**

Running your test suite with a coverage tool configured to enforce a minimum percentage. That tool exits with a failure code if the actual coverage falls below it.

The pipeline step running that command naturally fails when the tool itself reports a failure. Stopping the pipeline from proceeding further.

#### **Interviewer:**

What would you need to configure correctly for this enforcement to work reliably?

#### **Himanshu:**

- The coverage tool itself configured with the minimum threshold value
- Confirming the tool exits with a nonzero code on failure so the pipeline step correctly detects it
- Making sure the coverage report is generated from a complete test run

#### **Interviewer:**

Why does that second point about the tool exiting with a nonzero code matter so much for this to work correctly?

#### **Himanshu:**

Because if the tool merely prints a warning without failing the pipeline step would never notice the threshold violation at all.

The pipeline step's own failure detection depends entirely on that underlying command's exit code correctly reflecting the actual outcome.

#### **Interviewer:**

Would you recommend enforcing this coverage threshold on every single pull request or only at certain checkpoints?

#### **Himanshu:**

On every pull request is the most effective place to catch a coverage regression before it merges rather than discovering it later.

Catching it at merge time rather than pull request time means the regression has already landed. Harder to trace back to the specific change that caused it.

#### **Interviewer:**

Have you set up this kind of automated coverage enforcement for a real pipeline and did it catch a real regression?

#### **Himanshu:**

Yes our pipeline enforced a minimum coverage threshold on every pull request and it caught a change that had added new logic without any corresponding tests.

That automated block prompted the author to add the missing tests before merging rather than the coverage gap silently accumulating unnoticed over time.

It became one of the most consistently valuable automated checks we had. Catching exactly the kind of gap that manual review alone had occasionally missed.
