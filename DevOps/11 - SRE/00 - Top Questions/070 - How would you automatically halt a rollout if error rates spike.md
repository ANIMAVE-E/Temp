# How would you automatically halt a rollout if error rates spike

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-automatically-halt-a-rollout-if-error-rates-spike

#### **Interviewer:**

How would you automatically halt a rollout if error rates spike?

#### **Himanshu:**

Set a defined error rate threshold tied to the deployment pipeline that triggers an automatic pause or rollback.

The pipeline should compare the new version's error rate directly against the stable baseline rather than an absolute number.

#### **Interviewer:**

Why compare against the stable baseline rather than relying on a fixed absolute error rate threshold?

#### **Himanshu:**

- Baseline error rates naturally vary across services and even across times of day
- A fixed threshold might be too strict for a noisy service or too loose for a normally quiet one
- Comparing against the live baseline adapts automatically to each service's normal behavior

#### **Interviewer:**

What would you do to avoid a single noisy metric spike triggering an unnecessary automatic rollback?

#### **Himanshu:**

Require the elevated error rate to persist across a short window rather than reacting to one single data point.

That small delay filters out momentary noise while still reacting quickly to a real sustained problem.

#### **Interviewer:**

Would you trust a fully automated rollback system without any human confirmation step involved?

#### **Himanshu:**

For well tested pipelines yes since human confirmation often adds delay exactly when speed matters most.

Newer or less proven pipelines might warrant a human check until the automation has built a track record.

#### **Interviewer:**

Have you built or relied on an automated rollback system that caught a bad deployment quickly?

#### **Himanshu:**

Yes an automated system halted a rollout within ninety seconds of a spike caused by a broken database query.

Manual detection for that same issue previously took closer to twenty minutes before anyone noticed the problem.

That speed difference alone justified building the automation across every service we deployed after that.
