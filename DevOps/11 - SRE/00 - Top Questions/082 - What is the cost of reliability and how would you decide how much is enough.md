# What is the cost of reliability and how would you decide how much is enough

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-cost-of-reliability-and-how-would-you-decide-how-much-is-enough

#### **Interviewer:**

What is the cost of reliability and how would you decide how much is enough?

#### **Himanshu:**

The cost of reliability includes engineering time redundant infrastructure and the opportunity cost of features not built.

Deciding how much is enough means comparing that cost against the real business cost of the downtime being avoided.

#### **Interviewer:**

Why is chasing perfect reliability almost always the wrong target once this cost tradeoff is properly considered?

#### **Himanshu:**

- Each additional nine of reliability costs disproportionately more than the one before it
- Beyond a certain point users cannot even perceive the difference in actual reliability
- That spend would deliver far more value if redirected toward features or other priorities instead

#### **Interviewer:**

How would you determine the right reliability target for a specific service rather than guessing at a number?

#### **Himanshu:**

Estimate the cost of downtime for that service and compare it against the incremental cost of tightening the target further.

Where those two costs cross over is roughly where the right reliability target for that service tends to sit.

#### **Interviewer:**

Would you say this cost analysis should be revisited over time or is it a one time calculation?

#### **Himanshu:**

It should be revisited since both the cost of downtime and the cost of reliability infrastructure change as the business evolves.

A target that made sense two years ago might no longer reflect the service's current importance or infrastructure cost.

#### **Interviewer:**

Have you used this cost framing to argue against over investing in reliability for a lower priority service?

#### **Himanshu:**

Yes a team wanted five nines for an internal tool where the real cost of downtime was quite minor.

Showing the disproportionate infrastructure cost for that extra reliability redirected their effort toward higher value work instead.

That conversation reinforced why reliability targets should always be grounded in real cost rather than default ambition.
