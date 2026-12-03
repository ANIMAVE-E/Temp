# What happens when a team exhausts its error budget

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-happens-when-a-team-exhausts-its-error-budget

#### **Interviewer:**

What happens when a team exhausts its error budget?

#### **Himanshu:**

The team should shift focus from new feature work toward reliability improvements until the budget recovers.

Typically that means freezing risky deployments and prioritizing fixes for whatever caused the budget to burn down.

#### **Interviewer:**

Why should a budget overrun trigger a change in priorities rather than just a warning to be more careful?

#### **Himanshu:**

- A warning alone rarely changes behavior once teams are used to ignoring soft signals
- A concrete policy tied to the budget forces a real pause instead of a vague intention to improve
- Continuing to ship risky changes on top of an already broken budget compounds the underlying problem

#### **Interviewer:**

Who typically enforces that freeze once a team's error budget runs out?

#### **Himanshu:**

Ideally the team enforces it themselves as part of an agreed policy rather than waiting for outside pressure.

In practice a manager or an SRE lead sometimes has to step in when a team is reluctant to pause on their own.

#### **Interviewer:**

Would you say freezing all feature work is always the right response to an exhausted budget?

#### **Himanshu:**

Not always small low risk changes can often continue while only the truly risky work gets paused.

The point is targeted caution rather than a blanket freeze that stops all forward progress unnecessarily.

#### **Interviewer:**

Have you been part of a team that had to freeze feature work after burning through their error budget?

#### **Himanshu:**

Yes a mobile backend team spent their whole quarterly budget in six weeks after a string of bad deployments.

We paused new feature rollouts for two weeks and focused entirely on stabilizing the service until the budget recovered.

That reset rebuilt both the budget and the team's confidence in their own deployment process.
