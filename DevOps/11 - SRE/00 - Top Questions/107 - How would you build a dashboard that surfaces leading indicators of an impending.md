# How would you build a dashboard that surfaces leading indicators of an impending incident

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-build-a-dashboard-that-surfaces-leading-indicators-of-an-impending-incident

#### **Interviewer:**

How would you build a dashboard that surfaces leading indicators of an impending incident?

#### **Himanshu:**

Start with the validated leading indicators for that specific system and surface them prominently rather than buried among other charts.

Trend lines and thresholds visualized clearly help a viewer notice a developing pattern at a glance.

#### **Interviewer:**

Why does the visual prominence of these leading indicators matter as much as simply having the underlying data available?

#### **Himanshu:**

- A useful signal buried among dozens of other charts rarely gets the attention it deserves
- Prominent placement helps a busy on call engineer catch a developing problem quickly
- A dashboard designed for scanning under pressure needs to highlight what matters most immediately

#### **Interviewer:**

What would you avoid including on this kind of dashboard to keep it focused and truly useful?

#### **Himanshu:**

Avoid clutter from low value metrics that dilute attention away from the small set of signals that truly matter.

A dashboard trying to show everything ends up effectively showing nothing that stands out clearly.

#### **Interviewer:**

How would you validate that a new leading indicator dashboard is helping the team catch problems earlier?

#### **Himanshu:**

Track whether incidents get caught earlier after the dashboard's introduction compared to the team's prior detection times.

That before and after comparison gives concrete evidence the dashboard is delivering its intended value.

#### **Interviewer:**

Have you built a dashboard that measurably helped a team catch an impending incident before it fully developed?

#### **Himanshu:**

Yes a focused dashboard surfacing queue depth and error trend let an on call engineer catch a developing problem within minutes.

The prior scattered dashboard setup had missed that same kind of pattern on more than one earlier occasion.

That improvement is a clear example of how dashboard design itself directly affects incident detection speed.
