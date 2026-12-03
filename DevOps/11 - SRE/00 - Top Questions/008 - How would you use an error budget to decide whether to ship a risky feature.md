# How would you use an error budget to decide whether to ship a risky feature

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-use-an-error-budget-to-decide-whether-to-ship-a-risky-feature

#### **Interviewer:**

How would you use an error budget to decide whether to ship a risky feature?

#### **Himanshu:**

Check the remaining budget for the current period before approving anything with meaningful reliability risk.

If there is healthy budget left the team can proceed while a depleted budget means pausing risky work instead.

#### **Interviewer:**

Why should a purely technical shipping decision be tied to a reliability metric like this at all?

#### **Himanshu:**

- It removes the endless debate between reliability and feature velocity by giving both sides a shared number
- Product and engineering can agree on the rule in advance rather than arguing case by case under pressure
- It keeps the decision objective instead of depending on whoever argues loudest in the room

#### **Interviewer:**

What would you do if product leadership wanted to ship anyway with the budget already exhausted?

#### **Himanshu:**

Escalate with the data and let leadership make an informed call rather than silently overriding the agreed policy.

Sometimes there is a valid business reason to spend beyond the budget but that should be a visible decision not a quiet one.

#### **Interviewer:**

Would you apply this same rule uniformly across every team regardless of the feature's importance?

#### **Himanshu:**

The rule itself stays consistent but the negotiation around exceptions should account for real business priority.

Consistency in process matters more than rigidly blocking every exception without any judgment at all.

#### **Interviewer:**

Have you seen an error budget stop a risky launch that would otherwise have gone ahead anyway?

#### **Himanshu:**

Yes we froze a risky rollout because the budget was already spent and pushed the launch two weeks to rebuild margin.

The delay frustrated some stakeholders at first but the eventual launch went out far smoother with budget back in reserve.

It proved the policy was not just a slide in a deck but a rule the team followed under real pressure.
