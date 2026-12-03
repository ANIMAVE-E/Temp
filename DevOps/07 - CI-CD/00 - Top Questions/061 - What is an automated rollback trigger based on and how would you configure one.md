# What is an automated rollback trigger based on and how would you configure one

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-an-automated-rollback-trigger-based-on-and-how-would-you-configure-one

#### **Interviewer:**

What is an automated rollback trigger based on and how would you configure one?

#### **Himanshu:**

Typically based on a measurable signal like an elevated error rate a failing health check or a latency spike beyond an acceptable threshold.

You configure it by defining that specific threshold and wiring your deployment system to automatically trigger a rollback whenever monitoring reports it has been crossed.

#### **Interviewer:**

Why would a team use multiple different signals together rather than relying on just one single metric?

#### **Himanshu:**

- A single metric could miss a real problem that shows up differently elsewhere
- Combining error rate latency and health checks together catches a broader range of failure modes
- Relying on just one signal risks a narrow blind spot in your rollback coverage

#### **Interviewer:**

What would happen if your rollback trigger thresholds were set too sensitively?

#### **Himanshu:**

You could trigger unnecessary rollbacks for normal fluctuations that were never real problems. Undermining confidence in the automation itself.

Finding a appropriate threshold based on your service's actual normal baseline behavior avoids that kind of false positive noise.

#### **Interviewer:**

How would you determine what a appropriate threshold looks like for your specific service?

#### **Himanshu:**

Studying your service's actual historical baseline metrics during normal healthy operation and setting thresholds with reasonable margin beyond that normal range.

That data driven approach beats guessing at an arbitrary threshold without understanding what your service's own normal behavior looks like.

#### **Interviewer:**

Have you tuned a real rollback trigger threshold after initially setting it too sensitively and seeing false positives?

#### **Himanshu:**

Yes an early error rate threshold was too tight and triggered a rollback for what turned out to be normal transient noise rather than a real problem.

Studying our actual historical baseline and setting a more appropriate threshold with reasonable margin eliminated those false positives while still reliably catching real issues afterward.

That tuning process took some real iteration but the resulting threshold earned the team's trust in the automation once it stopped triggering unnecessarily.
