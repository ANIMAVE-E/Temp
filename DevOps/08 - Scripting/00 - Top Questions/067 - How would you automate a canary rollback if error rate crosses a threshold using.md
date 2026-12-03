# How would you automate a canary rollback if error rate crosses a threshold using a script

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-automate-a-canary-rollback-if-error-rate-crosses-a-threshold-using-a-script

#### **Interviewer:**

How would you automate a canary rollback if error rate crosses a threshold using a script?

#### **Himanshu:**

Polling error rate metrics for the canary regularly and comparing them against a defined threshold value.

If that threshold is crossed the script automatically triggers a rollback rather than waiting for a human to notice.

#### **Interviewer:**

Why would you want this rollback fully automated rather than alerting a human to decide manually?

#### **Himanshu:**

- A automated response reacts far faster than waiting for a human to notice and act
- Canary error thresholds are well defined making the decision safe to automate
- Fast automated rollback limits how many real users experience the bad canary

#### **Interviewer:**

What would you do to avoid the script triggering a rollback on a brief harmless error spike?

#### **Himanshu:**

Requiring the threshold to be crossed consistently over a short window rather than reacting to one single noisy data point.

That smoothing avoids a false positive rollback triggered by a momentary blip rather than an actual sustained problem.

#### **Interviewer:**

Would you still notify the team even though the rollback itself happens automatically?

#### **Himanshu:**

Yes always notifying the team even on an automated rollback keeps everyone aware something needed intervention.

That notification also prompts an investigation into why the canary triggered the rollback in the first place.

#### **Interviewer:**

Have you built and used this kind of automated canary rollback script for a real deployment pipeline?

#### **Himanshu:**

Yes a script polled canary error rates every minute and triggered an automatic rollback if the threshold was sustained.

It once caught a bad canary within minutes and rolled it back before it ever reached full production traffic.

That speed of response would have been impossible relying on a human noticing the same issue manually.
