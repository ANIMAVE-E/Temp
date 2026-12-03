# How would you identify toil in a team's daily operations

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-identify-toil-in-a-teams-daily-operations

#### **Interviewer:**

How would you identify toil in a team's daily operations?

#### **Himanshu:**

Start by asking the team to log every manual task they perform over a couple of weeks with rough time spent.

Patterns of repeated manual work with no lasting improvement are the clearest signal of toil hiding in daily routines.

#### **Interviewer:**

Why rely on the team logging their own work rather than inferring toil from existing dashboards alone?

#### **Himanshu:**

- Dashboards rarely capture manual human effort spent outside of the systems themselves
- Team members know which tasks feel repetitive and draining even before any data confirms it
- Self reported logs surface hidden toil that never shows up in any automated metric

#### **Interviewer:**

What would you do once a clear pattern of toil has been identified from that logging exercise?

#### **Himanshu:**

Rank the identified toil by total hours spent and tackle the highest cost items with automation first.

Quick wins early build momentum and buy in for continuing the harder automation work later.

#### **Interviewer:**

Would you say some level of toil is simply unavoidable for any operations team?

#### **Himanshu:**

Some baseline is realistic especially for brand new systems without mature tooling yet in place.

The goal is continuously trending that baseline down rather than expecting to reach zero toil overnight.

#### **Interviewer:**

Have you run this kind of toil identification exercise with a real team before?

#### **Himanshu:**

Yes a support facing team logged two weeks of work and discovered ticket triage was consuming most of their time.

Building a simple triage bot based on that data cut manual sorting time by more than half within a month.

That exercise showed how much toil can hide in plain sight until someone measures it directly.
