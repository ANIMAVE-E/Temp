# How would you estimate the reliability cost of skipping proper testing before a release

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-estimate-the-reliability-cost-of-skipping-proper-testing-before-a-release

#### **Interviewer:**

How would you estimate the reliability cost of skipping proper testing before a release?

#### **Himanshu:**

Look at historical data on how often untested or lightly tested releases have caused incidents compared to well tested ones.

Multiply that increased incident probability by the typical cost of an incident to estimate the real expected cost of skipping testing.

#### **Interviewer:**

Why is this kind of probability based cost estimate more persuasive than simply asserting that skipping testing is risky?

#### **Himanshu:**

- A concrete number gives decision makers something specific to weigh against the time saved by skipping testing
- Vague risk statements are easy to dismiss under deadline pressure while numbers are harder to ignore
- The estimate reframes the decision as an explicit tradeoff rather than an invisible hidden risk

#### **Interviewer:**

What data would you need to build this kind of cost estimate for a specific team or service?

#### **Himanshu:**

Historical release data tagging which releases skipped testing and whether they later correlated with an incident.

Without that historical connection the estimate becomes a guess rather than something grounded in real evidence.

#### **Interviewer:**

Would you use this estimate to argue testing should never be skipped under any circumstances?

#### **Himanshu:**

No sometimes the estimated cost is low enough that skipping testing for a minor change is a reasonable tradeoff.

The value of the estimate is enabling an informed decision rather than mandating one fixed answer every single time.

#### **Interviewer:**

Have you built this kind of cost estimate and used it to change how a team approached testing before releases?

#### **Himanshu:**

Yes showing that skipped tests correlated with three times the incident rate convinced a team to stop shortcutting testing under deadline pressure.

That data driven argument succeeded where simply asking the team to be more careful had failed for months beforehand.

It reinforced how much more effective a concrete number is compared to a general appeal to caution.
