# How would you prioritize reliability work against feature work on a roadmap

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-prioritize-reliability-work-against-feature-work-on-a-roadmap

#### **Interviewer:**

How would you prioritize reliability work against feature work on a roadmap?

#### **Himanshu:**

Use error budget status as the objective signal deciding how much room exists for feature work versus reliability work.

A healthy budget leaves room for features while an exhausted one signals reliability should take clear priority instead.

#### **Interviewer:**

Why is an objective signal like the error budget better than a subjective debate every time this prioritization comes up?

#### **Himanshu:**

- Subjective debates tend to favor whoever argues most persuasively rather than what the data shows
- An objective signal removes recurring friction between product and engineering teams over the same argument
- Everyone can agree on the rule in advance rather than relitigating it every single planning cycle

#### **Interviewer:**

How would you handle a situation where leadership wants to prioritize a major feature despite a depleted budget?

#### **Himanshu:**

Present the tradeoff clearly with data and let leadership make an informed decision rather than silently deciding for them.

Sometimes there is a legitimate business reason to accept the risk but that should be a visible informed choice.

#### **Interviewer:**

Would you say reliability work should always take strict priority over every feature regardless of the budget status?

#### **Himanshu:**

No the whole point of the budget model is allowing feature work when reliability is healthy enough to support it.

Rigid prioritization in either direction defeats the purpose of having an objective flexible signal in the first place.

#### **Interviewer:**

Have you used error budget status to successfully win a prioritization argument against pure feature pressure?

#### **Himanshu:**

Yes showing an exhausted budget alongside recent incident history convinced leadership to pause a feature launch for two weeks.

That pause let the team stabilize the service and the eventual launch went out far smoother as a result.

It proved the budget framing works better than any argument based purely on engineering opinion alone.
