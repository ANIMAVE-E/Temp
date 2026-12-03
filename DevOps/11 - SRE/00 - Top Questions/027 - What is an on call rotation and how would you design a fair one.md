# What is an on call rotation and how would you design a fair one

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-an-on-call-rotation-and-how-would-you-design-a-fair-one

#### **Interviewer:**

What is an on call rotation and how would you design a fair one?

#### **Himanshu:**

An on call rotation is a schedule assigning who responds to alerts outside normal working hours.

A fair rotation spreads the burden evenly limits consecutive shifts and gives people enough recovery time between them.

#### **Interviewer:**

Why does recovery time between shifts matter as much as the total number of shifts assigned?

#### **Himanshu:**

- Back to back stressful shifts compound fatigue faster than the same shifts spread apart
- Recovery time lets engineers reset before the next period of interrupted sleep and stress
- Without it burnout builds quietly until someone finally quits the rotation entirely

#### **Interviewer:**

What factors would you consider when deciding rotation length for a given team?

#### **Himanshu:**

Team size incident frequency and how disruptive a typical page tends to be for that particular service.

A high alert volume service usually needs shorter rotations than a stable low traffic one.

#### **Interviewer:**

How would you handle a situation where one team member always seems to get paged more than others?

#### **Himanshu:**

Check whether the schedule itself is unbalanced or whether certain shifts truly carry more alert volume.

Rebalancing the schedule or rotating who covers the noisiest windows usually resolves that kind of imbalance.

#### **Interviewer:**

Have you redesigned an on call rotation that was causing real burnout on a team?

#### **Himanshu:**

Yes a team ran week long rotations with no secondary backup and turnover on that team was noticeably high.

Switching to shorter rotations with a paired secondary engineer cut both alert stress and turnover within two quarters.

That change showed how much rotation design alone affects whether people stay on a team long term.
