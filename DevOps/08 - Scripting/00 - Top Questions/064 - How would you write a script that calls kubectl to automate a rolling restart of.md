# How would you write a script that calls kubectl to automate a rolling restart of a Deployment

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-that-calls-kubectl-to-automate-a-rolling-restart-of-a-deployment

#### **Interviewer:**

How would you write a script that calls kubectl to automate a rolling restart of a Deployment?

#### **Himanshu:**

Using kubectl's built in rollout restart command against the target Deployment rather than manually deleting Pods.

Following that restart call with a rollout status check to confirm the restart completed successfully.

#### **Interviewer:**

Why would you use the built in rollout restart command rather than manually deleting Pods to force a restart?

#### **Himanshu:**

- The built in command respects the Deployment's actual rolling update strategy automatically
- Manually deleting Pods risks taking down too many replicas at once if done carelessly
- The built in approach is safer and already handles the rolling behavior correctly

#### **Interviewer:**

Why would you check rollout status afterward rather than assuming the restart command alone guarantees success?

#### **Himanshu:**

The restart command only triggers the rolling update. It does not wait to confirm every Pod came up healthy.

Checking rollout status afterward confirms the restart completed rather than leaving that unconfirmed.

#### **Interviewer:**

What would you do if the rollout status check reported the restart had stalled?

#### **Himanshu:**

Investigating why new Pods were not becoming ready rather than letting the script silently report success incorrectly.

A stalled rollout often points toward a real issue with the new Pods failing their readiness checks.

#### **Interviewer:**

Have you built and used this kind of automated rolling restart script for a real Deployment?

#### **Himanshu:**

Yes a script triggered a rolling restart on a Deployment after a configuration change and then checked rollout status.

It once caught a stalled rollout where new Pods were failing readiness checks due to a bad configuration value.

That status check caught the problem immediately rather than leaving the team unaware the restart had failed.
