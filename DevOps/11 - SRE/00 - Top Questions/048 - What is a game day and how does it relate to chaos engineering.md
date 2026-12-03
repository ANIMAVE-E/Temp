# What is a game day and how does it relate to chaos engineering

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-game-day-and-how-does-it-relate-to-chaos-engineering

#### **Interviewer:**

What is a game day and how does it relate to chaos engineering?

#### **Himanshu:**

A game day is a scheduled team exercise simulating a major incident to practice response under realistic pressure.

It often uses chaos engineering techniques to inject the failure that drives the simulated incident.

#### **Interviewer:**

Why practice incident response through a scheduled exercise instead of just learning from real incidents as they happen?

#### **Himanshu:**

- Real incidents are unpredictable and do not guarantee every team member gets meaningful practice
- A scheduled exercise lets a team rehearse process in a low stakes controlled setting
- Practicing regularly builds muscle memory that pays off during an actual high pressure incident

#### **Interviewer:**

What would a well run game day typically include beyond just the technical failure injection?

#### **Himanshu:**

Realistic incident communication a defined scenario and a debrief afterward covering what worked and what did not.

The debrief is often where the most valuable process improvements get identified.

#### **Interviewer:**

How often would you recommend a team run game days to keep the practice valuable?

#### **Himanshu:**

Quarterly is a reasonable cadence for most teams balancing preparation value against the time investment required.

Newer teams or ones with high turnover might benefit from running them more frequently than that.

#### **Interviewer:**

Have you run a game day that exposed a gap in the team's incident response process?

#### **Himanshu:**

Yes a simulated database outage revealed that nobody on the newer half of the team knew the escalation contact list.

Fixing that gap before a real incident happened was exactly the value the exercise was designed to deliver.

It reinforced why practicing process matters just as much as practicing the technical recovery steps themselves.
